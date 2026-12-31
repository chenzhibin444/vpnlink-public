#!/usr/bin/env bash
# VPNLink Enterprise v2.0.0 服务端一键环境准备、自动化安装与升级脚本
set -euo pipefail

INSTALL_DIR="${VPNLINK_INSTALL_DIR:-/usr/local/vpnlink-deploy}"
ADMIN_PORT="${VPNLINK_ADMIN_PORT:-8800}"
TUNNEL_PORT="${VPNLINK_TUNNEL_PORT:-}"
ADMIN_INIT_PASS="${VPNLINK_ADMIN_PASS:-}"
IPV4_CIDR="${VPNLINK_IPV4_CIDR:-10.88.0.0/24}"
IPV4_GATEWAY="${VPNLINK_IPV4_GATEWAY:-}"
IPV4_START="${VPNLINK_IPV4_START:-}"
IPV4_END="${VPNLINK_IPV4_END:-}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --cidr) IPV4_CIDR="$2"; shift 2 ;;
    --gateway) IPV4_GATEWAY="$2"; shift 2 ;;
    --pool-start) IPV4_START="$2"; shift 2 ;;
    --pool-end) IPV4_END="$2"; shift 2 ;;
    --port) TUNNEL_PORT="$2"; shift 2 ;;
    *) shift ;;
  esac
done

# 若仅指定了 /24 网段（如 10.66.8.0/24），自动推导 .1 网关与 .100~.220 动态地址池
SUBNET_PREFIX="$(echo "${IPV4_CIDR%/*}" | awk -F. '{print $1"."$2"."$3}')"
IPV4_GATEWAY="${IPV4_GATEWAY:-${SUBNET_PREFIX}.1}"
IPV4_START="${IPV4_START:-${SUBNET_PREFIX}.100}"
IPV4_END="${IPV4_END:-${SUBNET_PREFIX}.220}"

if [[ "${EUID}" -ne 0 ]]; then
  echo "[ERROR] 请使用 root 权限执行本部署脚本: sudo bash $0"
  exit 1
fi

echo "=================================================================="
echo "  VPNLink Enterprise v2.0.0 服务端自动化安装与内核环境准备向导"
echo "=================================================================="

# 1. 自动检查 iproute2 / iptables / openssl / tar，仅在缺失组件时调用包管理器补齐（兼容离线内网服务器）
NEED_PKGS=0
for req_bin in ip iptables openssl tar; do
  if ! command -v "${req_bin}" >/dev/null 2>&1; then
    NEED_PKGS=1
    break
  fi
done
if [[ "${NEED_PKGS}" -eq 1 ]]; then
  if command -v apt-get >/dev/null 2>&1; then
    (apt-get update -qq && apt-get install -y -qq iproute2 iptables ca-certificates openssl curl tar) || echo "[WARN] 包管理器在线安装失败，尝试使用系统已有组件继续..."
  elif command -v dnf >/dev/null 2>&1; then
    dnf install -y -q iproute iptables ca-certificates openssl curl tar || echo "[WARN] 包管理器在线安装失败，尝试使用系统已有组件继续..."
  elif command -v yum >/dev/null 2>&1; then
    yum install -y -q iproute iptables ca-certificates openssl curl tar || echo "[WARN] 包管理器在线安装失败，尝试使用系统已有组件继续..."
  fi
fi

# 2. 启用内核 TUN 模块与 IPv4 转发调优
modprobe tun || true
mkdir -p /dev/net
if [[ ! -c /dev/net/tun ]]; then
  mknod /dev/net/tun c 10 200 && chmod 0666 /dev/net/tun
fi

cat <<'EOF' > /etc/sysctl.d/99-vpnlink.conf
net.ipv4.ip_forward = 1
net.core.somaxconn = 8192
net.core.rmem_max = 16777216
net.core.wmem_max = 16777216
EOF
sysctl --system >/dev/null 2>&1 || echo 1 > /proc/sys/net/ipv4/ip_forward

# 3. 自动探测默认主出口网卡与端口占用（若 443 被既有 Nginx 占用则自动平滑切换至 8443）
DEFAULT_NIC="$(ip route show default 2>/dev/null | awk '/default/ {print $5; exit}')"
DEFAULT_NIC="${DEFAULT_NIC:-eth0}"

if [[ -z "${TUNNEL_PORT}" ]]; then
  if ss -tln 2>/dev/null | grep -qE ':443\s'; then
    echo "[DETECT] 检测到本机 TCP :443 已被现有服务占用，自动选用 :8443 作为 SSL/DTLS 隧道端口"
    TUNNEL_PORT="8443"
  else
    TUNNEL_PORT="443"
  fi
fi

mkdir -p "${INSTALL_DIR}/conf/files" "${INSTALL_DIR}/log"

# 自动定位同目录、安装目录或构建目录中的服务端二进制（兼容 vpnlink / vpnlink_linux_amd64 / vpnlink_linux_arm64 等命名），并避免同路径自拷贝报错
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 自动同步同仓库或同目录下的全平台客户端安装包至网关内置下载门户 (${INSTALL_DIR}/conf/files/)
for client_src in "${SCRIPT_DIR}/conf/files" "${SCRIPT_DIR}/../client" "${SCRIPT_DIR}/../client/dist"; do
  if [[ -d "${client_src}" && ! "${client_src}" -ef "${INSTALL_DIR}/conf/files" ]]; then
    shopt -s nullglob
    client_pkgs=("${client_src}"/vpnlink-* "${client_src}"/mfa-* "${client_src}"/SHA256SUMS.txt)
    shopt -u nullglob
    if [[ ${#client_pkgs[@]} -gt 0 ]]; then
      cp -f "${client_pkgs[@]}" "${INSTALL_DIR}/conf/files/" 2>/dev/null || true
    fi
  fi
done
ARCH_UNAME="$(uname -m 2>/dev/null || echo x86_64)"
GOARCH_HINT="amd64"
if [[ "${ARCH_UNAME}" == "aarch64" || "${ARCH_UNAME}" == "arm64" ]]; then
  GOARCH_HINT="arm64"
fi

CANDIDATE_BINS=(
  "${SCRIPT_DIR}/vpnlink_linux_${GOARCH_HINT}"
  "${SCRIPT_DIR}/vpnlink-linux-${GOARCH_HINT}"
  "${SCRIPT_DIR}/vpnlink"
  "${INSTALL_DIR}/vpnlink_linux_${GOARCH_HINT}"
  "${INSTALL_DIR}/vpnlink-linux-${GOARCH_HINT}"
  "${SCRIPT_DIR}/../server/vpnlink_linux_${GOARCH_HINT}"
  "${SCRIPT_DIR}/../server/vpnlink"
  "${INSTALL_DIR}/vpnlink"
)

FOUND_BIN=""
for cand in "${CANDIDATE_BINS[@]}"; do
  if [[ -f "${cand}" ]]; then
    FOUND_BIN="${cand}"
    break
  fi
done

if [[ -n "${FOUND_BIN}" ]]; then
  if [[ ! -e "${INSTALL_DIR}/vpnlink" || ! "${FOUND_BIN}" -ef "${INSTALL_DIR}/vpnlink" ]]; then
    cp -f "${FOUND_BIN}" "${INSTALL_DIR}/vpnlink"
  fi
  chmod 755 "${INSTALL_DIR}/vpnlink"
fi

if [[ ! -x "${INSTALL_DIR}/vpnlink" ]]; then
  echo "[ERROR] 未在 ${INSTALL_DIR}/vpnlink 找到服务端可执行程序，请先将 vpnlink（或 vpnlink_linux_${GOARCH_HINT}）放入 ${INSTALL_DIR}。"
  exit 1
fi

# 4. 自动签发包含本机 IP SAN 的自签名证书（仅当证书尚不存在时）
PUBLIC_IP="$(curl -s --max-time 3 https://api.ipify.org || hostname -I | awk '{print $1}')"
PUBLIC_IP="${PUBLIC_IP:-127.0.0.1}"

if [[ ! -f "${INSTALL_DIR}/conf/vpn_cert.pem" || ! -f "${INSTALL_DIR}/conf/vpn_cert.key" ]]; then
  echo "[CERT] 正在生成初始 X.509 SAN TLS 服务端证书 (${PUBLIC_IP}) ..."
  openssl req -x509 -nodes -days 3650 -newkey rsa:2048 \
    -keyout "${INSTALL_DIR}/conf/vpn_cert.key" \
    -out "${INSTALL_DIR}/conf/vpn_cert.pem" \
    -subj "/C=CN/O=VPNLink Enterprise/CN=${PUBLIC_IP}" \
    -addext "subjectAltName = IP:${PUBLIC_IP},IP:127.0.0.1" 2>/dev/null || \
  openssl req -x509 -nodes -days 3650 -newkey rsa:2048 \
    -keyout "${INSTALL_DIR}/conf/vpn_cert.key" \
    -out "${INSTALL_DIR}/conf/vpn_cert.pem" \
    -subj "/C=CN/O=VPNLink Enterprise/CN=${PUBLIC_IP}"
  chmod 600 "${INSTALL_DIR}/conf/vpn_cert.key"
fi

# 4.5 自动补齐标准 profile.xml 客户端下发模板（防止单二进制部署缺失 profile.xml 导致启动退出）
if [[ ! -f "${INSTALL_DIR}/conf/profile.xml" ]]; then
  cat <<EOF > "${INSTALL_DIR}/conf/profile.xml"
<?xml version="1.0" encoding="UTF-8"?>
<AnyConnectProfile xmlns="http://schemas.xmlsoap.org/encoding/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
                   xsi:schemaLocation="http://schemas.xmlsoap.org/encoding/ AnyConnectProfile.xsd">
    <ClientInitialization>
        <UseStartBeforeLogon>false</UseStartBeforeLogon>
        <AutoConnectOnStart>true</AutoConnectOnStart>
        <StrictCertificateTrust>false</StrictCertificateTrust>
        <RestrictPreferenceCaching>false</RestrictPreferenceCaching>
        <RestrictTunnelProtocols>IPSec</RestrictTunnelProtocols>
        <BypassDownloader>true</BypassDownloader>
        <AutoUpdate>false</AutoUpdate>
        <LocalLanAccess>true</LocalLanAccess>
        <WindowsVPNEstablishment>AllowRemoteUsers</WindowsVPNEstablishment>
        <LinuxVPNEstablishment>AllowRemoteUsers</LinuxVPNEstablishment>
        <CertEnrollmentPin>pinAllowed</CertEnrollmentPin>
        <CertificateStore>User</CertificateStore>
        <AutomaticCertSelection>true</AutomaticCertSelection>
    </ClientInitialization>
    <ServerList>
        <HostEntry>
            <HostName>VPNLink</HostName>
            <HostAddress>https://${PUBLIC_IP}:${TUNNEL_PORT}</HostAddress>
        </HostEntry>
    </ServerList>
</AnyConnectProfile>
EOF
fi

# 5. 初始化高安全度 server.toml（若尚不存在则自动生成强随机密钥）
if [[ ! -f "${INSTALL_DIR}/conf/server.toml" ]]; then
  if [[ -z "${ADMIN_INIT_PASS}" ]]; then
    RAW_RAND="$(openssl rand -base64 24 | tr -dc 'A-Za-z0-9' || true)"
    ADMIN_INIT_PASS="${RAW_RAND:0:14}"
    if [[ ${#ADMIN_INIT_PASS} -lt 10 ]]; then
      ADMIN_INIT_PASS="VpnLink$(date +%s | tail -c 7)"
    fi
  fi
  PASS_HASH="$("${INSTALL_DIR}/vpnlink" tool -p "${ADMIN_INIT_PASS}" | awk '{print $2}')"
  JWT_SEC="$("${INSTALL_DIR}/vpnlink" tool -s | awk '{print $2}')"

  cat <<EOF > "${INSTALL_DIR}/conf/server.toml"
db_type = "sqlite3"
db_source = "./conf/vpnlink.db"
cert_file = "./conf/vpn_cert.pem"
cert_key = "./conf/vpn_cert.key"
files_path = "./conf/files"
profile = "./conf/profile.xml"
profile_name = "profile"
log_path = "./log"
log_level = "info"
pprof = false

issuer = "VPNLink 企业安全接入网关"
enable_banner = true
admin_user = "admin"
admin_pass = "${PASS_HASH}"
jwt_secret = "${JWT_SEC}"

server_addr = ":${TUNNEL_PORT}"
server_dtls = true
server_dtls_addr = ":${TUNNEL_PORT}"
advertise_dtls_addr = ":${TUNNEL_PORT}"
admin_addr = ":${ADMIN_PORT}"

link_mode = "tun"
ipv4_master = "${DEFAULT_NIC}"
ipv4_cidr = "${IPV4_CIDR}"
ipv4_gateway = "${IPV4_GATEWAY}"
ipv4_start = "${IPV4_START}"
ipv4_end = "${IPV4_END}"
iptables_nat = true
mtu = 1420
max_client = 200
max_user_client = 3
default_group = "default"
cstp_keepalive = 5
cstp_dpd = 20
mobile_keepalive = 10
mobile_dpd = 60
session_timeout = 3600
auth_alone_otp = true
encryption_password = true
anti_brute_force = true
max_ban_score = 5
ban_reset_time = 600
lock_time = 300
EOF
  chmod 600 "${INSTALL_DIR}/conf/server.toml"
  echo "[CONFIG] 已自动生成安全配置文件 ${INSTALL_DIR}/conf/server.toml (主出口网卡: ${DEFAULT_NIC})"
  echo "[AUTH]   初始超级管理员账号: admin   初始密码: ${ADMIN_INIT_PASS}"
fi

# 6. 注册并启动 systemd 服务
cat <<EOF > /etc/systemd/system/vpnlink.service
[Unit]
Description=VPNLink Enterprise SSL/DTLS VPN Gateway Service
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=root
WorkingDirectory=${INSTALL_DIR}
Restart=on-failure
RestartSec=5s
LimitNOFILE=65535
ExecStart=${INSTALL_DIR}/vpnlink --conf=${INSTALL_DIR}/conf/server.toml

[Install]
WantedBy=multi-user.target
EOF

# 兼容开启 SELinux Enforcing 的 RHEL / CentOS / Rocky / AlmaLinux 系统，赋予 systemd 可执行安全上下文
if command -v restorecon >/dev/null 2>&1; then
  restorecon -Rv "${INSTALL_DIR}" >/dev/null 2>&1 || true
fi
if command -v chcon >/dev/null 2>&1; then
  chcon -t bin_t "${INSTALL_DIR}/vpnlink" >/dev/null 2>&1 || true
fi

systemctl daemon-reload
systemctl enable vpnlink >/dev/null 2>&1
systemctl restart vpnlink

# 7. 运行内置安装环境自检与自动修复
echo ""
"${INSTALL_DIR}/vpnlink" tool --doctor --fix || true
sleep 2
echo ""
echo "[STATUS] 健康探针响应: $(curl -sk "https://127.0.0.1:${TUNNEL_PORT}/status" || echo 'starting...')"
echo "=================================================================="
echo "  VPNLink Enterprise 部署完成！"
echo "  - 管理控制台: https://${PUBLIC_IP}:${ADMIN_PORT}/ui/"
echo "  - VPN 隧道与下载门户: https://${PUBLIC_IP}:${TUNNEL_PORT}/"
echo "=================================================================="
