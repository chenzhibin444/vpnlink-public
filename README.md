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

---

## 三、内置数据库驱动矩阵与 `server.toml` 多数据库配置教程

`vpnlink` 服务端单文件纯静态二进制已**直接内嵌编译全部 5 类纯 Go 零 CGO 原生数据库驱动**，无需在 Linux 服务器上额外安装任何 `.so` 客户端库或第三方驱动依赖，修改 `server/conf/server.toml`（或在 Web 控制台一键热迁移）即可开箱连接 **11 种主流关系型、分布式 NewSQL 及国产信创数据库**，启动时自动建齐并演进全部业务数据表。

### 3.1 内置数据库驱动与支持类型总览

| 内置底层 Go 原生驱动包 | 驱动标识 (`Driver`) | 支持的 `db_type` 类型（含兼容别名） | 高可用架构与自动探主机制 |
| :--- | :---: | :--- | :--- |
| `modernc.org/sqlite`（纯 Go 零 CGO） | `sqlite` | `sqlite3`（别名：`sqlite`） | 单机本地 WAL 高并发文件模式，免外部数据库开箱即用 |
| `github.com/go-sql-driver/mysql` | `mysql` | • `mysql`（MySQL 5.7/8.0+ / 云 RDS）<br>• `mariadb`（别名：`galera`）<br>• `tidb`（TiDB 分布式集群）<br>• `oceanbase`（别名：`ob` / `polardb` / `tdsql`） | 实时探测 `@@read_only=0`、`@@super_read_only=0` 与 Galera `wsrep_ready=ON`，主备切换自动秒级追随新主库 |
| `github.com/lib/pq` | `postgres` | • `postgres`（别名：`postgresql` / `pg`）<br>• `cockroachdb`（别名：`cockroach` / `crdb`）<br>• `opengauss`（别名：`gaussdb`）<br>• `kingbase`（别名：`kingbasees` / `kes`，人大金仓 PG 模式） | 实时执行 `pg_is_in_recovery()=false` 精准区分可写主库与流复制只读备库，备机晋升后自动切流 |
| `gitee.com/chunanyong/dm`（纯 Go 原生） | `dm` | `dm`（别名：`dm8` / `dameng`，达梦 DM8） | 实时校验 `V$INSTANCE` `STATUS$='OPEN'` 且 `MODE$='PRIMARY'/'NORMAL'`，自动适配达梦数据守护集群 |
| `github.com/denisenkom/go-mssqldb` | `mssql` | `mssql`（别名：`sqlserver`，SQL Server / AlwaysOn AG） | 实时探测 `DATABASEPROPERTYEX(DB_NAME(), 'Updateability')='READ_WRITE'` 自动锁定可写主副本 |

---

### 3.2 全部 11 种数据库的 `db_type` 与 `db_source` 标准配置对照表

> **前置准备**：切换至外部数据库前，请先在目标数据库中创建一个空库（例如在 MySQL 中执行 `CREATE DATABASE IF NOT EXISTS vpnlink DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;`，或在 PostgreSQL 中执行 `CREATE DATABASE vpnlink ENCODING 'UTF8';`），全部表结构由 VPNLink 启动时自动创建。

| 数据库名称 | `db_type` 配置值 | `db_source` 数据源连接串（DSN）配置示例 |
| :--- | :--- | :--- |
| **SQLite3（默认单机）** | `"sqlite3"` | `"./conf/vpnlink.db"` |
| **MySQL / 云 RDS MySQL** | `"mysql"` | `"vpnlink:StrongPass@tcp(10.0.10.11:3306)/vpnlink?charset=utf8mb4&parseTime=True&loc=Local&timeout=5s&readTimeout=15s&writeTimeout=15s"` |
| **PostgreSQL / 云 RDS PG** | `"postgres"` | `"postgres://vpnlink:StrongPass@10.0.20.11:5432/vpnlink?sslmode=disable&connect_timeout=5"` |
| **MariaDB / Galera 集群** | `"mariadb"` | `"vpnlink:StrongPass@tcp(10.0.11.11:3306)/vpnlink?charset=utf8mb4&parseTime=True&loc=Local&timeout=5s"` |
| **TiDB 分布式集群** | `"tidb"` | `"vpnlink:StrongPass@tcp(10.0.30.11:4000)/vpnlink?charset=utf8mb4&parseTime=True&loc=Local&timeout=5s"` |
| **OceanBase / PolarDB / TDSQL** | `"oceanbase"` | `"vpnlink@tenant#cluster:StrongPass@tcp(10.0.31.11:2883)/vpnlink?charset=utf8mb4&parseTime=True&loc=Local&timeout=5s"` |
| **CockroachDB 多活集群** | `"cockroachdb"` | `"postgres://vpnlink:StrongPass@10.0.32.11:26257/vpnlink?sslmode=disable&connect_timeout=5"` |
| **达梦数据库 DM8** | `"dm"` | `"dm://SYSDBA:StrongPass@10.0.40.11:5236?autoCommit=true"` |
| **openGauss / 华为云 GaussDB** | `"opengauss"` | `"postgres://vpnlink:StrongPass@10.0.41.11:5432/vpnlink?sslmode=disable&connect_timeout=5"` |
| **人大金仓 KingbaseES** | `"kingbase"` | `"postgres://system:StrongPass@10.0.42.11:54321/vpnlink?sslmode=disable&connect_timeout=5"` |
| **SQL Server (MSSQL)** | `"mssql"` | `"sqlserver://sa:StrongPass@10.0.50.11:1433?database=vpnlink&connection+timeout=5"` |

---

### 3.3 如何在 `conf/server.toml` 中配置外部数据库（以 MySQL 为例）

`server/conf/server.toml` 配置文件顶部已预置全部 11 类数据库的注释模板，按场景选用即可：

#### 方式 1：单实例外部数据库配置（最简只需改 2 行）
打开 `/usr/local/vpnlink-deploy/conf/server.toml`，注释掉默认的 `sqlite3`，取消目标数据库的 `db_type` 与 `db_source` 注释并填入真实账号密码后，执行 `sudo systemctl restart vpnlink` 即可：

```toml
# db_type = "sqlite3"
# db_source = "./conf/vpnlink.db"

db_type = "mysql"
db_source = "vpnlink:StrongPass@tcp(10.0.10.11:3306)/vpnlink?charset=utf8mb4&parseTime=True&loc=Local&timeout=5s&readTimeout=15s&writeTimeout=15s"
```
> **注意**：MySQL / MariaDB / TiDB / OceanBase 连接串中的 `charset=utf8mb4&parseTime=True&loc=Local` 请务必保留，确保中文字符集与时间字段时区解析一致。

#### 方式 2：主备高可用集群与连接池调优配置（无 VIP 自动故障转移）
若后端部署了 MySQL MGR / InnoDB Cluster、PostgreSQL Patroni、TiDB 多计算节点或达梦数据守护集群，可按需开启高可用与连接池参数（单实例无需填写，省略时自动使用内置默认值）：

```toml
db_type = "mysql"
db_source = "vpnlink:StrongPass@tcp(10.0.10.11:3306)/vpnlink?charset=utf8mb4&parseTime=True&loc=Local&timeout=5s"

# 备选/对等集群节点连接串列表（多个节点之间用英文分号 ; 分隔，主库故障或降级只读时自动秒切至新主库）
db_standby_sources = "vpnlink:StrongPass@tcp(10.0.10.12:3306)/vpnlink?charset=utf8mb4&parseTime=True&loc=Local&timeout=5s;vpnlink:StrongPass@tcp(10.0.10.13:3306)/vpnlink?charset=utf8mb4&parseTime=True&loc=Local&timeout=5s"

# 高可用调度策略（默认 "auto_primary"）：auto_primary(自动探主) | multi_active(分布式多活) | priority_failover(主备顺序)
db_ha_mode = "auto_primary"
db_health_interval_sec = 10

# 数据库连接池调优（默认 64 / 16 / 300 秒，自动回收空闲老连接防止云 RDS 或代理网关断连）
db_max_open_conns = 64
db_max_idle_conns = 16
db_conn_max_lifetime_sec = 300
```

#### 方式 3：已运行 SQLite 的线上节点零丢数据平滑迁往外部数据库（强烈推荐）
如果服务器当前已经使用默认 `sqlite3` 录入了用户、地址池与安全策略，**无需手动改文件**：直接登录 Web 管理控制台 -> **「审计与系统运维 -> 高可用数据库集群 (`/admin/set/db-ha`)」**，选择目标数据库并填入连接串，点击 **「测试连通性」** 与 **「一键在线热迁移并切换」**，系统将自动在目标库建表并完整搬迁全部 32 张表数据、自动回写 `conf/server.toml`，随后执行 `sudo systemctl restart vpnlink` 即完成无损切换。

---

## 四、产品界面实拍预览（服务端控制台 & 全平台桌面客户端）

### 4.1 服务端 Web 管理控制台界面

#### 1）统一管理控制台安全登录门户
支持本地强密码、LDAP/AD 域同步、RADIUS、企业微信 SSO、TOTP 动态口令与双向证书准入，并提供终端用户自助密码重置入口。

![管理控制台安全登录门户](docs/images/01-server-admin-login.png)

#### 2）全栈三维动态态势感知指挥中心
实时呈现五维零信任安全基线雷达、全平台跨平面动态脉冲总览（VPN / 异地组网 / 远程桌面控制）、网关内核资源微遥测与三维业务平面粒子流拓扑。

![全栈三维动态态势感知指挥中心](docs/images/02-server-soc-overview.png)

#### 3）核心业务一：企业安全 VPN 管理（8 大子模块）
涵盖 VPN 用户管理、用户组与身份认证源、精细化访问策略、多地址池与绑定、VPN 账户安全策略、防爆破锁定解封、实时 VPN 隧道会话与安全审计中心，策略修改保存后在线客户端免重登即时热生效。

![企业安全 VPN 管理](docs/images/03-server-vpn-module.png)

#### 4）核心业务二：异地虚拟组网管理（8 大子模块）
提供独立专网与节点拓扑、组网用户与分组、组网精细化策略、子网路由与 MagicDNS 固定域名、组网地址池与绑定、组网账户安全策略、防爆破锁定解封与组网会话审计。

![异地虚拟组网管理](docs/images/04-server-mesh-module.png)

#### 5）核心业务三：远程桌面控制与 AI 智能运维安全中枢
集成远控专属用户管理、远程设备与企业设备簿、无插件 Web 远控工作台、远控安全与权限策略、远控账户安全策略、防爆破锁定解封、实时远控审计，以及内置 Agent + MCP 的 AI 智能运维与安全拦截中枢。

![远程桌面控制与 AI 智能运维中枢](docs/images/05-server-remote-module.png)

#### 6）安全底座：三模块服务器堡垒录像回放与 PKI 证书准入
统一归档并高清回放企业安全 VPN、异地虚拟组网与远程桌面控制三模块的服务器运维会话录像，支持命令时间轴毫秒级同步定位、高危会话实时强制阻断及 PKI 证书与终端准入管控。

![堡垒录像回放与 PKI 证书准入](docs/images/06-server-bastion-pki.png)

#### 7）审计与系统运维：全量容灾任务策略与高可用数据库底座
支持本地磁盘、挂载 NAS 或远端 S3 对象存储的定时容灾备份任务（备份任务与备份结果独立分页审阅，完整覆盖 32 张核心业务表 + 5 类证书与 `server.toml`）、数据库备份中心、高可用数据库集群热迁移及运行时配置在线热编辑。

![容灾任务与系统运维中心](docs/images/07-server-ops-backup.png)

---

### 4.2 全平台桌面客户端界面（Windows / macOS 11~27 / Linux 双形态一致）

#### 1）客户端 · 企业安全接入隧道（VPN）
内嵌免安装虚拟网卡驱动即点即连，支持多地域企业网关节点快捷切换、DTLS + TLS 双通道低延迟加速、网络闪断无感重连与 P12 双向证书指纹绑定。

![客户端企业安全接入隧道](docs/images/08-client-vpn-tunnel.png)

#### 2）客户端 · 异地虚拟组网专网（SD-WAN Mesh）
支持专网固定域名（`*.mesh.local`）永久访问、免改上级路由器的局域网子网穿透路由，以及无人值守开机自启与远程唤醒（WoL）。

![客户端异地虚拟组网专网](docs/images/09-client-virtual-mesh.png)

#### 3）客户端 · 企业远程桌面控制
本机 9 位识别码与连接伙伴电脑双卡片清晰区分，支持动态验证码与无人值守固定密码接入、单窗口多页签原生高清视窗、客户端本地/S3 被控自动录制及登录远控专属账号后同账号设备一键免码直连。

![客户端企业远程桌面控制](docs/images/10-client-remote-control.png)

#### 4）官方技术支持、企业授权注册码获取与产品捐助支持
添加作者微信可咨询获取企业授权注册码、反馈产品问题与技术交流，同时支持通过微信支付或支付宝自愿捐助支持产品持续研发迭代。

![联系作者与产品捐助支持](docs/images/11-client-contact-support.png)

---

## 五、技术支持、获取授权注册码与产品捐助通道（扫码直达）

添加作者微信（**落花有意，流水无情**）可获取企业授权注册码、反馈产品问题与技术交流；若本软件对您的企业办公接入、异地虚拟组网或远程桌面运维有所帮助，欢迎通过微信支付或支付宝自愿捐助，支持团队持续研发迭代：

<table>
  <tr>
    <th align="center" width="33%">联系作者 · 微信技术交流<br/><sub>（获取注册码 / 问题反馈）</sub></th>
    <th align="center" width="33%">捐助渠道一 · 微信支付<br/><sub>（收款方核验：落花有意，流水无情 **彬）</sub></th>
    <th align="center" width="33%">捐助渠道二 · 支付宝<br/><sub>（收款方核验：繁华落尽谁苍老谁... **云）</sub></th>
  </tr>
  <tr>
    <td align="center">
      <img src="docs/images/wechat_contact_qr.jpg" alt="作者微信二维码" width="260" />
    </td>
    <td align="center">
      <img src="docs/images/wechat_donate_qr.jpg" alt="微信支付捐助二维码" width="260" />
    </td>
    <td align="center">
      <img src="docs/images/alipay_donate_qr.jpg" alt="支付宝捐助二维码" width="260" />
    </td>
  </tr>
</table>
