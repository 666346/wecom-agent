# WeCom AI 工作台（WeCom Agent Workbench）

[![Release](https://img.shields.io/badge/Release-v2.2.0-brightgreen.svg)](https://github.com/666346/wecom-agent/releases/tag/v2.2.0)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Python](https://img.shields.io/badge/Python-3.10%2B-blue.svg)](https://www.python.org/)
[![Platform](https://img.shields.io/badge/Platform-Windows-0078D6.svg)](#快速开始)

**100% 本地离线、零上传**的企业微信 AI 导出与实时同步工作台。  
面向需要用 **Codex / Antigravity / Claude / ChatGPT** 等 AI 工具跟进企业微信客户群与项目交付的团队和个人：自动把本地企微聊天、合并转发、语音转文字与附件按时间顺序整理进本地活目录，做到**客户发新消息 / 传新图 / 发文档 3 秒自动同步**，AI 直接读本地目录开工与改稿。

> 基于开源项目 [wecom-agent](https://github.com/tzwkb/wecom-agent)（MIT License）的本地解密底层深度二次开发，完整保留 MIT 许可声明。

---

## 核心能力

### 1. 一屏工作台 & 多企业管理（Tab 1）
- **企业筛选与多账号管理**：自动从本地 `user.db` 解析多账号真实企业名称，支持左侧「全部企业 / 单企业」一键过滤；顶部账号弹窗清晰列出各企业在线状态、会话数与库大小。
- **新建群 / 群改名秒级识别（v2.2.0）**：
  - 独立原子解密同步 `session.db` 与 `user.db`（自动合并 `-wal` 未落盘事务），切换企业后 1.5 秒自动补齐新建群、刚改名的群与新外部联系人，正式群名实时覆盖旧名/成员拼接名；
  - 选中单个企业后点击「刷新列表」仅刷新当前企业（`<0.5s` 完成），不再全量串行扫描所有企业；
  - `/api/conversations` 增加单账号文件水印内存缓存，8 秒静默轮询耗时从 `~1.1s` 降至 `<20ms`。
- **三档相关性排序搜索**：搜索框支持空格表示「同时包含」、`/` 表示「并集」；严格按「会话名精确/前缀命中 → 会话名包含 → 仅成员命中」分层置顶排序，仅成员命中的大群自动降权沉底并标出 `成员命中` 徽章，不再误抢选无关大群。
- **按序打包导出（完整包 + 轻量包）**：支持单会话与多会话按真实时间合并交错导出，自动递归展开多层合并转发卡片、转码 SILK 语音为 MP3、展开 `docx/xlsx/pdf/txt` 文档正文写入 `ALL_FOR_AI.md`，并按真实文件 MD5 自动去重。

### 2. 双根目录 AI 实时在办项目（Tab 2）
- **Codex / Antigravity 双目录隔离**：同一项目支持在两个 AI 工具根目录间原子整目录迁移，草稿、附件与 `交付给客户/` 零丢失。
- **多期进度可视化 + 实时执行任务条（v2.2.0）**：
  - 自动解析 `000_分期进度.md`，卡片 1 行平铺全部分期状态徽章（严格按 `已暂过 / 待启动 / 制作中 / 已收货` 四态区分颜色，不把「待启动/未开工」误判为制作中）；
  - 自动读取 `> 当前执行：` 行并以呼吸灯脉冲条显示 AI 当前正在做的具体动作，开工/续改指令模板强制要求每轮回复第 2 行汇报 `📊 进度：`；
  - 红色 `有 N 条新消息未发 AI` 徽章支持**直接点击确认清零**，即时对齐基准线，无需反复点刷新。
- **单项目微锁 + 毫秒级配置锁，零锁超时（v2.2.0）**：
  - 全局大锁彻底拆分为「按 `project_id` 细粒度项目锁 + 毫秒级 `config.json` 写锁」，单项目重导不再阻塞其它项目刷新、改备注或标已发；
  - 「刷新清单」与「立即刷新」全面异步化并防重入去重，HTTP 入口 `<50ms` 返回，彻底消除并发 `等待 25s 超时` 与 `20s 请求超时`；
  - 外部附件补扫目录增加 120 秒内存索引缓存，快捷同步与后台心跳零磁盘风暴。
- **3 秒无感增量同步 + 6 秒新附件自动补抓**：
  - 独立 WAL 原始页补丁 + 独立侧车索引库 `message_idx.db`（`journal_mode=MEMORY`，换库自动清理 `-journal/-wal/-shm` 侧车，杜绝只读库热日志报错与库损坏）；
  - 缓存目录指纹精准覆盖 `File / Image / Video / Voice` 近 2 个 `YYYY-MM` 月份子目录与 `Temp`：企微里一点开 Word/PDF/高清原图，后台 3~6 秒自动补抓进项目目录并把 210px 模糊缩略图自动升级为高清原图；
  - 前台按钮绝对优先：后台心跳遇到前台操作立刻非阻塞让路，重扫期间保留既有缓存原位原子刷新，侧边栏永不归零。
- **极简项目卡片 & 交付安检**：
  - 卡片顶部仅保留 4 个高频主按钮（`复制开工指令`、`复制续改口令`、`打开目录`、`立即刷新`），其余低频操作收进 `··· 更多` 菜单；
  - 自动在项目根目录原子维护 `000_状态看板.md`、`000_最新变化.md`，在根目录维护 `000_全部单子总览.md`，并自动识别本地意图标签（疑似定稿 / 急件 / 含新图或文档等）；
  - 内置 `交付安检` 弹窗与一键清洗/打包 ZIP 接口，自动检查禁用文件名、非成品脚本/报告混入、3D 文件（OBJ/STL/3MF）内部 AI 机器节点名，并支持无损清洗 PNG/JPG EXIF/tEXt 与 OBJ/STL/3MF 头部机器元数据。

### 3. 24 小时无黑窗后台常驻
- 提供 [startup_daemon.vbs](startup_daemon.vbs)：使用 `pythonw.exe -E -X utf8` 隔离环境静默启动，**0 个黑框控制台窗口、不弹浏览器、不受外部 `PYTHONPATH`/`sitecustomize` 干扰**，支持开机自启。

---

## 版本更新记录

### v2.2.0（当前最新）
- **新增** 多期任务进度可视化：卡片 1 行四态分期徽章（`done / active / pending / paused`）+ `> 当前执行：` 脉冲任务条 + 开工/续改模板第 2 行强制进度汇报。
- **新增** 未发 AI 红点徽章支持一键点击标已发并清零。
- **新增** `session.db / user.db` 含 `-wal` 原子实时同步与群改名实时覆盖；切换企业后 1.5s 自动拉新，点「刷新列表」优先秒刷当前企业（`<0.5s`）。
- **优化** 单项目细粒度微锁 + 毫秒级配置写锁 + 异步任务池去重 + 120s 外部目录索引缓存，彻底消除 25s 锁超时与 20s 请求超时。
- **优化** `/api/conversations` 增加单账号文件水印内存缓存，8 秒静默轮询耗时从 `~1.1s` 降至 `<20ms`；watchdog 停滞告警阈值由 30s 调优至 60s 消除整库重解误报。

### v2.0.0（`d1668c1`）
- 首版完整公开版：内置全部 14 个 `decrypt/` 本地解密与解析模块、多企业过滤、三档相关性排序搜索、交付安检与元数据无损清洗、`type102` 清洗、SQLite 侧车防热日志损坏、缓存月目录精准指纹补抓。

---

## 快速开始

### 环境要求
- Windows 10 / 11
- Python 3.10+
- 已登录并运行本地企业微信桌面端（仅读取本人设备本人账号的本地数据）

### 安装与启动

```powershell
# 1. 克隆仓库
git clone https://github.com/666346/wecom-agent.git
cd wecom-agent

# 2. 创建虚拟环境并安装依赖
python -m venv .venv
.\.venv\Scripts\pip install -r requirements.txt

# 可选：如需本地解析 Word / Excel / PDF / 图片缩略图，可安装以下常用包
.\.venv\Scripts\pip install python-docx openpyxl pypdf Pillow

# 3. 首次扫描本机企微账号密钥（需企业微信处于已登录状态）
powershell -NoProfile -ExecutionPolicy Bypass -File .\find_all_keys.ps1

# 4. 启动本地工作台（浏览器自动打开 http://127.0.0.1:8765）
.\start_web.bat
# 或无黑窗静默后台常驻（可放入 Windows 启动目录 shell:startup）
wscript.exe .\startup_daemon.vbs
```

---

## 项目结构

```text
wecom-agent/
├── web_app.py              本地 HTTP 服务、异步任务池、3 秒在办监控线程
├── web_ui.html             单文件零构建前端一屏工作台（导出 / 在办 / 日志设置）
├── wecom_tools.py          核心业务层（WAL 增量同步、session/user 实时同步、侧车索引、媒体匹配、活目录、交付安检）
├── find_all_keys.ps1       Windows 多账号企微内存密钥扫描器（仅只读内存与库头校验）
├── decrypt/                本地 wxSQLite3 解密、Protobuf 解析与只读查询底层
├── startup_daemon.vbs      24 小时静默无黑窗启动脚本（pythonw -E）
├── start_web.bat           一键启动本地 Web 工作台
├── launch_web.vbs          静默启动并打开浏览器
├── requirements.txt        核心 Python 依赖
├── LICENSE                 MIT 开源协议
└── runtime/                运行时日志/缓存目录（已 .gitignore，绝不入库）
```

---

## 隐私与安全声明

- **100% 本地离线运行**：服务仅监听 `127.0.0.1:8765`，不向任何第三方服务器上传聊天记录、附件或密钥。
- **只读企微原始库**：全程通过 Windows 共享只读与 WAL 快照读取，绝不修改企业微信原始数据库文件。
- **严禁提交私密数据**：`config.json`、`**/wxwork_keys.json`、`**/key.txt`、`*.db`、`decrypt/**/export/`、`watch_groups.txt`、`runtime/*` 均已加入 `.gitignore`。
- **合法合规使用**：本工具仅限用于个人备份与管理**本人设备、本人已登录账号**的本地聊天与工作资料，请遵守相关法律法规及所在企业信息安全规范。

## License

[MIT License](LICENSE) — 底层本地解密与只读查询模块源自 [tzwkb/wecom-agent](https://github.com/tzwkb/wecom-agent)。
