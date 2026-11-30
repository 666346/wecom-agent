# WeCom AI 工作台（WeCom Agent Workbench）

[![Release](https://img.shields.io/badge/Release-v2.3.0-brightgreen.svg)](https://github.com/666346/wecom-agent/releases/tag/v2.3.0)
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
- **同步后自动清场 + 防串单确认（v2.3.0）**：
  - 点击「同步到反重力 / Codex」成功后自动清空左侧多选复选框、底部已选药丸与项目名输入框，彻底避免上一单残留误并进下一单；
  - 同时勾选 `≥2` 个客户群或跨企业多会话时自动弹出防串单二次确认框，列出全部合并会话明细。
- **新建群 / 群改名秒级识别（v2.2.0）**：
  - 独立原子解密同步 `session.db` 与 `user.db`（自动合并 `-wal` 未落盘事务），切换企业后 1.5 秒自动补齐新建群、刚改名的群与新外部联系人，正式群名实时覆盖旧名/成员拼接名；
  - 选中单个企业后点击「刷新列表」仅刷新当前企业（`<0.5s` 完成），`/api/conversations` 采用单账号文件水印内存缓存，8 秒静默轮询耗时 `<20ms`。
- **三档相关性排序搜索**：搜索框支持空格表示「同时包含」、`/` 表示「并集」；严格按「会话名精确/前缀命中 → 会话名包含 → 仅成员命中」分层置顶排序，仅成员命中的大群自动降权沉底并标出 `成员命中` 徽章，不再误抢选无关大群。
- **按序打包导出（完整包 + 轻量包）**：支持单会话与多会话按真实时间合并交错导出，自动递归展开多层合并转发卡片、转码 SILK 语音为 MP3、展开 `docx/xlsx/pdf/txt` 文档正文写入 `ALL_FOR_AI.md`（带文件水印 LRU 缓存），并按真实文件 MD5 自动去重。

### 2. 双根目录 AI 实时在办项目（Tab 2）
- **Codex / Antigravity 双目录隔离**：同一项目支持在两个 AI 工具根目录间原子整目录迁移，草稿、附件与 `交付给客户/` 零丢失。
- **全链路重接口异步化，零 20 秒假超时（v2.3.0）**：
  - `/api/codex/add-scope`、`/api/codex/start`、`/api/codex/pull-dm`、`/api/codex/transfer` 全面接入异步任务池并按项目去重，HTTP 入口 `<50ms` 返回 `task_id`，彻底杜绝「前端报 20 秒超时但后端其实已成功」的状态撕裂；
  - 追加会话仅局部失效对应账号缓存并复用 120s 补扫索引，1~4 秒极速完成。
- **极致低负载、企业微信零卡顿（v2.3.0）**：
  - Windows 后台服务启动即设为 `BelowNormal` CPU 优先级，永远礼让前台企业微信（`WXWork.exe`）与桌面操作；
  - `account_status()` 全程采用文件水印缓存 + Win32 全共享只读库头（`FILE_SHARE_ALL`），稳态零打开企微原始数据库、无句柄冲突；
  - `codex_tick` 为模糊缩略图增加 6 小时活跃窗口、陈旧缺件退避至 10 分钟冷却且每轮限 1 个，搭配文档正文 LRU 缓存，彻底杜绝无关聊天收图引发连锁重导风暴；
  - 旧版 5 分钟定时打 ZIP 自动跳过已纳入 AI 活目录的会话、按单群真实消息指纹过滤并修复覆盖模式轻量包无限递增命名，磁盘写入降低 >99%，稳态内存 `<80 MB`。
- **多期进度可视化 + 实时执行任务条（v2.2.0）**：
  - 自动解析 `000_分期进度.md`，卡片 1 行平铺全部分期状态徽章（严格按 `已暂过 / 待启动 / 制作中 / 已收货` 四态区分颜色）；
  - 自动读取 `> 当前执行：` 行并以呼吸灯脉冲条显示 AI 当前正在做的具体动作，开工/续改指令模板强制要求每轮回复第 2 行汇报 `📊 进度：`；
  - 红色 `有 N 条新消息未发 AI` 徽章支持**直接点击确认清零**，即时对齐基准线。
- **单项目微锁 + 毫秒级配置锁 + 3 秒无感增量同步**：
  - 独立 WAL 原始页补丁 + 独立侧车索引库 `message_idx.db`（`journal_mode=MEMORY`，换库自动清理 `-journal/-wal/-shm` 侧车）；
  - 缓存目录指纹精准覆盖 `File / Image / Video / Voice` 近 2 个 `YYYY-MM` 月份子目录与 `Temp`，企微点开文档或高清原图自动补抓与高清升级；
  - 极简项目卡片（仅留 4 个高频主按钮）+ 内置 `交付安检` 弹窗与无损元数据清洗。

### 3. 24 小时无黑窗后台常驻
- 提供 [startup_daemon.vbs](startup_daemon.vbs)：使用 `pythonw.exe -E -X utf8` 隔离环境静默启动，**0 个黑框控制台窗口、不弹浏览器、不受外部 `PYTHONPATH`/`sitecustomize` 干扰**，支持开机自启。

---

## 版本更新记录

### v2.3.0（当前最新）
- **修复** 追加会话（`/api/codex/add-scope`）以及开启在办、补拉私聊、跨软件转移等重接口全面接入异步任务池（`<50ms` 返回 `task_id`），彻底消除前端 20 秒假超时；局部缓存失效不打穿其它账号热缓存。
- **新增** 点击「同步到反重力 / Codex」成功后自动清空左侧多选勾选、底部绿色药丸与项目名输入框，并对多客户群/跨企业合并增加防串单二次确认弹窗。
- **优化（根治企业微信卡顿）** 后台服务 Windows CPU 优先级自动设为 `BelowNormal`；旧版 5 分钟定时 ZIP 同步改为单群消息指纹精准跳过、自动避让已在 Tab 2 运行的活目录并修复覆盖模式轻量包无限递增命名；`codex_tick` 增加 6 小时模糊图活跃窗与陈旧缺件 10 分钟退避；`extract_document_text` 增加 1000 条 LRU 文件水印缓存；`account_status` 全面改用全共享只读库头 + 水印缓存且巡检周期调优至 5s；`TASKS` 任务池自动淘汰历史条目防止长跑内存上涨。实测后台磁盘写入降低 >99%、CPU 降至 `<5%`、内存降至 `~65 MB`。

### v2.2.0（`bfa003c`）
- 新增多期四态进度徽章与 `> 当前执行：` 脉冲任务条、红点一键清零、单项目细粒度微锁与毫秒级配置锁、`session.db / user.db` 含 `-wal` 原子实时同步与群改名实时覆盖、单企业 `<0.5s` 秒刷、`/api/conversations` `<20ms` 文件水印内存缓存。

### v2.0.0（`d1668c1`）
- 首版完整公开版：内置全部 14 个 `decrypt/` 本地解密与解析模块、多企业过滤、三档相关性排序搜索、交付安检与无损元数据清洗、SQLite 侧车防热日志损坏、缓存月目录精准指纹补抓。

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
├── web_app.py              本地 HTTP 服务、异步任务池、3 秒在办监控线程（BelowNormal 优先级）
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
- **只读企微原始库**：全程通过 Windows 全共享只读（`FILE_SHARE_ALL`）与 WAL 快照读取，绝不修改或锁死企业微信原始数据库文件。
- **严禁提交私密数据**：`config.json`、`**/wxwork_keys.json`、`**/key.txt`、`*.db`、`decrypt/**/export/`、`watch_groups.txt`、`runtime/*` 均已加入 `.gitignore`。
- **合法合规使用**：本工具仅限用于个人备份与管理**本人设备、本人已登录账号**的本地聊天与工作资料，请遵守相关法律法规及所在企业信息安全规范。

## License

[MIT License](LICENSE) — 底层本地解密与只读查询模块源自 [tzwkb/wecom-agent](https://github.com/tzwkb/wecom-agent)。
