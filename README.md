# VPNLink Enterprise (`v2.0.0`) — 官方编译发行仓库（服务端二进制 + 全平台客户端）

本仓库存放 **VPNLink Enterprise v2.0.0** 开箱即用的正式编译成品（**Linux 双架构单文件纯静态网关服务端二进制** + **Windows / macOS 11~27 / Linux 全平台双形态客户端安装包与绿色版** + **双因子验证器离线介质**），无需任何编译环境，克隆或下载即可直接部署上线。

---

## 一、目录结构与文件清单

```text
vpnlink-public/
├── SHA256SUMS.txt                                           # 全量发布文件 SHA-256 完整性校验清单
├── server/                                                  # 【Linux 网关服务端（内嵌 Web 管理控制台单文件二进制）】
│   ├── vpnlink_linux_amd64                                  # ★ Linux x86_64 纯静态服务端二进制（来自 artifact-dist/server）
│   ├── vpnlink_linux_arm64                                  # ★ Linux ARM64 纯静态服务端二进制（鲲鹏/飞腾/Graviton）
│   ├── install_server.sh                                    # 一键全自动安装脚本（自动识别架构、配置内核转发、证书、Systemd 与下载门户）
│   ├── bridge-init.sh                                       # 网桥初始化辅助脚本
│   ├── vpnlink.service                                      # Systemd 守护服务模板
│   └── conf/
│       └── server.toml                                      # 服务端标准配置模板
└── client/                                                  # 【全平台客户端二进制 + 标准安装版/免安装绿色版 + 2FA 介质（共 38 个文件）】
    ├── vpnlink-gui-windows-amd64.exe / arm64.exe            # ★ Windows (x64 / ARM64) 桌面 GUI 主程序二进制
    ├── vpnlink-client-windows-amd64.exe / arm64.exe         # Windows (x64 / ARM64) 隧道核心守护进程二进制
    ├── vpnlink-remote-windows-amd64.exe / arm64.exe         # Windows (x64 / ARM64) 远程桌面控制组件二进制
    ├── vpnlink-gui-darwin-arm64 / amd64                     # ★ macOS 11 ~ 27 (Apple Silicon / Intel) 桌面 GUI 二进制
    ├── vpnlink-client-darwin-arm64 / amd64                  # macOS 11 ~ 27 (Apple Silicon / Intel) 隧道核心二进制
    ├── vpnlink-remote-darwin-arm64 / amd64                  # macOS 11 ~ 27 (Apple Silicon / Intel) 远程控制二进制
    ├── vpnlink-gui-linux-amd64 / arm64                      # ★ Linux (x86_64 / ARM64) 桌面 GUI 二进制
    ├── vpnlink-client-linux-amd64 / arm64                   # Linux (x86_64 / ARM64) 隧道核心二进制
    ├── vpnlink-remote-linux-amd64 / arm64                   # Linux (x86_64 / ARM64) 远程控制二进制
    ├── vpnlink-setup-v2.0.0-windows-amd64.exe               # ★ Windows 10/11 (x64) 标准安装程序
    ├── vpnlink-client-v2.0.0-windows-amd64.zip              # ★ Windows 10/11 (x64) 免安装绿色便携版
    ├── vpnlink-setup-v2.0.0-windows-arm64.exe               # Windows (ARM64) 标准安装程序
    ├── vpnlink-client-v2.0.0-windows-arm64.zip              # Windows (ARM64) 免安装绿色便携版
    ├── vpnlink-setup-v2.0.0-macos-arm64.zip                 # ★ macOS 11 ~ 27 (Apple Silicon M系列) 标准安装版
    ├── vpnlink-client-v2.0.0-macos-arm64.zip                # ★ macOS 11 ~ 27 (Apple Silicon M系列) 免安装绿色版
    ├── vpnlink-setup-v2.0.0-macos-amd64.zip                 # macOS 11 ~ 27 (Intel) 标准安装版
    ├── vpnlink-client-v2.0.0-macos-amd64.zip                # macOS 11 ~ 27 (Intel) 免安装绿色版
    ├── vpnlink-client-v2.0.0-linux-amd64.deb                # ★ Ubuntu / Debian / 统信 UOS (x86_64) 标准安装包
    ├── vpnlink-client-v2.0.0-linux-x86_64.rpm               # ★ RHEL / CentOS / Rocky / 银河麒麟 (x86_64) 通用安装包
    ├── vpnlink-client-v2.0.0-linux-amd64.tar.gz             # Linux (x86_64) 免安装绿色便携版
    ├── vpnlink-client-v2.0.0-linux-arm64.deb                # Ubuntu / Debian / 统信 UOS (ARM64) 标准安装包
    ├── vpnlink-client-v2.0.0-linux-aarch64.rpm              # RHEL / Rocky / 银河麒麟 (ARM64) 通用安装包
    ├── vpnlink-client-v2.0.0-linux-arm64.tar.gz             # Linux (ARM64) 免安装绿色便携版
    ├── mfa-aegis-authenticator-v3.4.3-android.apk           # Android 双因子动态口令验证器（Aegis 离线安装包）
    ├── mfa-freeotp-plus-v3.8-android.apk                    # Android 双因子动态口令验证器（FreeOTP+ 离线安装包）
    ├── mfa-freeotp-authenticator-v2.3.6-ios-source.zip      # iOS 双因子验证器引导包
    ├── mfa-vpnlink-authenticator-ios.mobileconfig           # iOS 描述文件引导
    ├── mfa-vpnlink-authenticator-offline.html               # 离线双因子动态码生成应急工具页
    └── SHA256SUMS.txt                                       # 客户端全量介质 SHA-256 校验值
```

---

## 二、Linux 服务端一键部署教程（直接使用二进制部署）

在 Linux 服务器（Ubuntu / Debian / CentOS / Rocky / AlmaLinux / OpenEuler / 麒麟，`x86_64` 或 `ARM64` 均可）上以 `root` 执行：

```bash
git clone https://github.com/chenzhibin444/vpnlink-public.git

cd vpnlink-public/server
cd vpnlink-public/* /usr/local/vpnlink-deploy
mv vpnlink_linux_amd64 /usr/local/vpnlink-deploy/vpnlink
chmod 777 /usr/local/vpnlink-deploy/vpnlink
sudo bash install_server.sh
```

脚本将自动完成：
1. 自动识别当前服务器 CPU 架构并选用 `vpnlink_linux_amd64` 或 `vpnlink_linux_arm64` 安装至 `/usr/local/vpnlink-deploy/vpnlink`；
2. 自动将 `../client/` 下的全平台客户端安装包与双因子验证器同步至网关下载门户（`/usr/local/vpnlink-deploy/conf/files/`）；
3. 自动开启 Linux 内核 TUN 转发、签发 X.509 TLS 证书、生成随机高强度 `admin` 初始密码并注册 `systemd` 开机自启服务（`systemctl status vpnlink`）；
4. 终端直接打印 **Web 管理控制台地址**（默认 `https://<服务器公网IP>:8800/ui/`）与 **初始管理员账号密码**。

### 老节点平滑升级（仅替换服务端二进制，保留原有数据库与配置）

```bash
cd vpnlink-public
sudo systemctl stop vpnlink
# x86_64 服务器替换 vpnlink_linux_amd64（ARM64 服务器改为 vpnlink_linux_arm64）：
sudo cp -f server/vpnlink_linux_amd64 /usr/local/vpnlink-deploy/vpnlink
sudo chmod +x /usr/local/vpnlink-deploy/vpnlink
sudo cp -f client/vpnlink-* client/mfa-* client/SHA256SUMS.txt /usr/local/vpnlink-deploy/conf/files/
sudo systemctl start vpnlink
```
