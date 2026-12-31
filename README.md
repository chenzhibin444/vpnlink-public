# VPNLink Enterprise (`v2.0.0`) — 官方编译发行包仓库（服务端 + 全平台客户端）

本仓库存放 **VPNLink Enterprise v2.0.0** 开箱即用的正式编译成品（**Linux 网关服务端** + **Windows / macOS 11~27 / Linux 全平台双形态客户端** + **双因子验证器离线介质**），无需配置编译环境，下载或克隆即可一键部署上线。

---

## 一、目录结构与文件清单

```text
vpnlink-public/
├── SHA256SUMS.txt                                           # 全量发布文件 SHA-256 完整性校验清单
├── server/                                                  # 【Linux 网关服务端（内嵌 Web 管理控制台）】
│   ├── vpnlink-server-v2.0.0-linux-amd64.tar.gz             # Linux x86_64 服务端标准部署压缩包
│   ├── vpnlink-server-v2.0.0-linux-arm64.tar.gz             # Linux ARM64 服务端标准部署压缩包（鲲鹏/飞腾/Graviton）
│   ├── vpnlink_linux_amd64                                  # Linux x86_64 单文件纯静态服务端二进制（平滑热升级替换使用）
│   ├── vpnlink_linux_arm64                                  # Linux ARM64 单文件纯静态服务端二进制
│   ├── install_server.sh                                    # 一键全自动安装脚本（自动配置内核转发、证书、Systemd 与下载门户）
│   ├── bridge-init.sh                                       # 网桥初始化辅助脚本
│   ├── vpnlink.service                                      # Systemd 守护服务模板
│   └── conf/
│       └── server.toml                                      # 服务端标准配置模板
└── client/                                                  # 【全平台桌面客户端（标准安装版 + 免安装绿色版）& 2FA 介质】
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

## 二、Linux 服务端一键部署教程（30 秒上线）

在全新 Linux 服务器（Ubuntu / Debian / CentOS / Rocky / AlmaLinux / OpenEuler / 麒麟，`x86_64` 或 `ARM64` 均可）上以 `root` 执行：

```bash
git clone https://github.com/chenzhibin444/vpnlink-public.git
cd vpnlink-public/server
sudo bash install_server.sh
```

脚本将自动完成：
1. 自动识别服务器 CPU 架构（`x86_64` 或 `ARM64`），安装至 `/usr/local/vpnlink-deploy/`；
2. 自动将 `../client/` 下的全平台客户端安装包与双因子验证器同步至网关下载门户（`/usr/local/vpnlink-deploy/conf/files/`），员工浏览器访问网关即可直接下载各平台客户端；
3. 自动开启 Linux 内核 TUN 转发、签发 X.509 TLS 证书、生成随机高强度 `admin` 初始密码并注册 `systemd` 开机自启服务（`systemctl status vpnlink`）；
4. 终端直接打印 **Web 管理控制台地址**（默认 `https://<服务器公网IP>:8800/ui/`）与 **初始管理员账号密码**。

### 老节点平滑升级（保留原有数据库、证书与全部用户配置）

```bash
cd vpnlink-public
sudo systemctl stop vpnlink
# x86_64 服务器替换 amd64（ARM64 服务器改为 vpnlink_linux_arm64）：
sudo cp -f server/vpnlink_linux_amd64 /usr/local/vpnlink-deploy/vpnlink
sudo chmod +x /usr/local/vpnlink-deploy/vpnlink
sudo cp -f client/vpnlink-* client/mfa-* client/SHA256SUMS.txt /usr/local/vpnlink-deploy/conf/files/
sudo systemctl start vpnlink
```

---

## 三、客户端快速使用指引

1. 从本仓库 `client/` 目录（或部署好的网关 Web 下载中心）获取对应系统的 **标准安装版** 或 **免安装绿色版**。
2. 打开客户端后，先在 **「网关节点」**（或任一业务模块顶部的网关选择框）中添加企业网关公网地址（如 `vpn.company.com:443` 或 `<公网IP>:8443`）；若办公电脑需通过企业内网代理上网，点击窗口右上角 **「🌐 前置代理」** 配置 HTTP / HTTPS / SOCKS5 或跟随系统代理即可穿透连接。
3. **三大核心模块账号严格独立**：
   - **安全接入（企业安全 VPN）**：填写企业 VPN 专属员工账号与密码，一键接入企业办公内网。
   - **异地组网（虚拟专网与子网穿透）**：选择网关 -> 填写组网专属账号与密钥 -> 填写必填唯一的 **本机专网域名短名**（如 `office-pc`）-> 启动组网后即可通过永久固定域名跨网互访。
   - **远程控制（桌面协助与设备簿）**：支持通过本机 9 位识别码 + 动态验证码（右上角 `高级 ▾` 可隐藏防窥或设置一次性/一天/固定/长期有效期）接受远程协助，或登录远控专属账户（支持记住密码与自动登录）一键免码直连与离线远程开机。
