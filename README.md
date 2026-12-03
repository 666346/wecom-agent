# WeCom AI 工作台（WeCom Agent Workbench）

[![Release](https://img.shields.io/badge/Release-v2.8.0-brightgreen.svg)](https://github.com/666346/wecom-agent/releases/tag/v2.8.0)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Python](https://img.shields.io/badge/Python-3.10%2B-blue.svg)](https://www.python.org/)
[![Platform](https://img.shields.io/badge/Platform-Windows-0078D6.svg)](#快速开始)

**100% 本地离线、零上传**的企业微信 AI 导出与实时同步工作台。  
面向需要用 **Codex / Antigravity / Claude / ChatGPT** 等 AI 工具跟进企业微信客户群与项目交付的团队和个人：自动把本地企微聊天、合并转发、语音转文字与附件按时间顺序整理进本地活目录，做到**客户发新消息 / 传新图 / 发文档 3 秒自动同步**，AI 直接读本地目录开工与改稿。

> 基于开源项目 [wecom-agent](https://github.com/tzwkb/wecom-agent)（MIT License）的本地解密底层深度二次开发，完整保留 MIT 许可声明。

---

## 核心能力

### 1. 一屏工作台 & 多企业管理（Tab 1）
- **企业级信息同步独立开关 + 自定义企业别名（v2.7.0）**：每家企业均可独立开启/暂停后台自动同步（顶部账号管理弹窗 + 左侧企业下拉旁快捷胶囊两处直达），并提供「**⚡ 仅同步在办企业** / 全部开启 / 全部暂停」一键节能模式；关闭的企业在 6 条后台链路（3 秒在办监控、10 秒消息轮询、后台 WAL 同步、5 分钟定时同步、启动预热、刷新全部企业）彻底跳过实现**零后台读盘与零解密**，同时保留切过去秒看历史缓存与手动点「刷新列表」按需单次拉新的自由度；支持一键自定义企业备注名（解决空表账号回退尾号辨识困难）。
- **企业筛选与多账号管理**：自动从本地 `user.db` 解析多账号真实企业名称，支持左侧「全部企业 / 单企业」一键过滤；顶部账号弹窗清晰列出各企业在线状态、在办项目数、会话数与库大小。
- **同步后自动清场 + 防串单确认（v2.3.0）**：点击「同步到反重力 / Codex」成功后自动清空左侧多选复选框、底部已选药丸与项目名输入框；同时勾选 `≥2` 个客户群或跨企业多会话时自动弹出防串单二次确认框。
- **新建群 / 群改名秒级识别（v2.2.0）**：独立原子解密同步 `session.db` 与 `user.db`（自动合并 `-wal` 未落盘事务），切换企业 1.5 秒自动拉新，单企业刷新 `<0.5s`，`/api/conversations` 采用单账号文件水印内存缓存（轮询 `<20ms`）。
- **三档相关性排序搜索 & 按序打包导出**：支持空格「同时包含」与 `/`「并集」三档相关性置顶，自动展开合并转发、SILK 转 MP3、`docx/xlsx/pdf/txt` 文档正文（带 LRU 水印缓存）与 MD5 去重。

### 2. 双根目录 AI 实时在办项目（Tab 2）
- **高情商真人话术与「客户需求穿透」引擎（v2.4.0）**：
  - 「复制开工指令」与「复制续改口令」内置 **客户潜台词穿透 3 问**（嘴上挑什么 / 心里真担心什么 / 本版最想先看到的定心丸），精准命中客户核心诉求；
  - 严格实行 **客户信息 / 老板信息分层**：页码、型号、毫米参数留在给老板看的内部复盘，发群话术只讲画面亮点、绝不报菜名；
  - 强制独立 `text` 代码块 + 相邻气泡空行输出（彻底根治 Markdown 吞换行粘连），镜像匹配客户说话节奏、全程用「您」守住专业体面不自贬、尺寸正常用阿拉伯数字（如 `1.5×1.9`），并附三组高频场景正反例锚定。
- **超低负载、零读盘风暴、企业微信零卡顿（v2.3.0 ~ v2.4.0）**：
  - 后台服务 Windows CPU 优先级设为 `BelowNormal` 礼让企业微信前台；
  - 消息索引 LRU 缓存扩容至 `64`（杜绝多项目互相踢出抖动）；
  - `>64 MB` 超大附件采用头/中/尾三段快速内容指纹（3 GB ZIP 哈希从 `15s / 3077 MB` 降至 **`<10ms / 3 MB`**）+ 活目录 `(size, mtime_ns)` 零读盘快路径；
  - 陈旧项目（`>2h` 无新消息）仅当 Cache 新增文件名精准命中其 `missing_names` 时才自动补抓，彻底杜绝无关聊天收图引发连锁空刷；
  - 全链路 100% `immutable=True` 只读解密库 + 启动自动清扫超过 2 小时的 `runtime/tmp_export` 孤儿临时目录与历史 SQLite 侧车；稳态实测 **CPU `~2%`、写盘 `0 MB/15s`、读盘 `~1 MB/15s`、内存 `~63 MB`**。
- **全链路重接口异步化 + 多期进度可视化**：
  - `/api/codex/add-scope`、`/api/codex/start`、`/api/codex/pull-dm`、`/api/codex/transfer` 异步任务池化（`<50ms` 返回 `task_id`），彻底杜绝 20 秒假超时；
  - 卡片 1 行平铺四态分期徽章（`已收货 / 制作中 / 待启动 / 已暂过`）+ `> 当前执行：` 脉冲任务条（30 分钟精准时效防滞留）+ 未发红点一键点击清零；
  - 内置 `交付安检` 弹窗与无损元数据清洗，保障 `交付给客户/` 零机器痕迹。

- **初稿防白嫖平铺水印引擎（v2.6.0）**：
  - 内置独立工具 [tools/watermark_preview.py](tools/watermark_preview.py) 与接口 `/api/codex/watermark-preview`，Tab 2 卡片 `··· 更多` 提供一键「`💧 生成初稿水印版`」；
  - 输出至物理隔离的 `交付给客户/初稿_样稿带水印/` 目录（长边压至 1600px、全画面斜向防裁剪平铺半透明水印、100% 清除 EXIF/PNG 元数据），**绝不覆盖高清干净原件**；
  - 交付安检自动扫描草稿/初稿目录，若未生成水印样稿自动给出防白嫖提醒。
- **需求版本水位与三色红绿灯（v2.6.0）**：
  - 通过项目根目录 `000_交付版本账.json`（及无账本时的 `交付给客户/` 修改时间兜底）自动比对当前成品覆盖的最后一条客户需求，与最新客户消息/图片之间的真实缺口；
  - Tab 2 每张项目卡片顶部实时渲染四态红绿灯徽章：`🟢 成品已是最新` / `🟠 成品落后（新增 N 条/含 M 张图）` / `🟡 疑似客户刚发一半（距末条 <90 秒或含「还有/等一下/发图」）` / `⚪ 待首次交付`；
  - 落后或未发完时自动展示一键「`📋 复制补齐缺口口令`」按钮，并同步写入 `000_状态看板.md` 与开工/续改口令。

### 3. 24 小时无黑窗后台常驻
- 提供 [startup_daemon.vbs](startup_daemon.vbs) 与 [launch_web.vbs](launch_web.vbs)：使用 `pythonw.exe -E -X utf8` 隔离环境静默启动，**0 个黑框控制台窗口、不受外部 `PYTHONPATH`/`sitecustomize` 干扰**；内置 Windows 命名互斥锁（`CreateMutexW`）+ `SO_EXCLUSIVEADDRUSE` 硬防双开互殴，日志按行开关容错彻底根治 `800A0046 没有权限` 弹窗；启动预热全面异步化，`/api/health` 秒级就绪。

---

## 版本更新记录

### v2.8.0（当前最新 · 局部返修精准出图水印 + 单目录 mtime 三层缓存 + HTTP 线程优先级隔离）
- **局部返修精准挑图（已过审样稿绝不重发）+ 水印可见度升级**：[tools/watermark_preview.py](tools/watermark_preview.py) 默认不透明度提至 `0.28` 并升级双边高反差暗影描边（浅灰棚拍底图与暗场均清晰可辨防白嫖）；新增 `--include "关键词1,关键词2"` 与 `--clean-out` 参数（同步透传至 `/api/codex/watermark-preview`），局部返修只给客户指定修改的 `1~3` 张必看样稿加水印输出，已满意/已过审的其余视角绝不重发；同步写入开工/续改/补齐缺口全套口令。
- **彻底解决渲染高负载下 `/api/health` 2.8~5s 卡顿**：`web_app.py` 保持进程 `BelowNormal` 礼让前台的同时，把 HTTP 监听与请求线程提至等效 `Normal`（Win32 `THREAD_PRIORITY_HIGHEST`），并将 `Server.request_queue_size` 从默认 `5` 扩至 `64`、`serve_forever(poll_interval=0.2)`、`status_refresher` 降频至 15 秒，即使 Blender 满载渲染期间 HTTP 响应仍保持毫秒级。
- **彻底消除单月来图引发的全目录重扫与 624x `realpath` 风暴**：`_cache_dirs_of()` 增加 30 秒 TTL 内存缓存；`_cache_dir_fingerprint()` 升级为三层缓存（10s 账号 TTL + 30s 整组预检 + 单目录 `(路径, mtime_ns)` 缓存），单月目录落盘新图时其余 16 个目录零 `os.scandir` 直接复用摘要；`rescan()` 尊重企业级 `sync_enabled` 开关，不再顺带重解已暂停的冷企业。

### v2.7.0（企业级信息同步开关 + 根治 20 秒超时与 70 秒看门狗停滞）
- **新增企业级信息同步独立开关与自定义别名**：新增 `POST /api/account/sync` 与 `POST /api/account/alias`，支持单企业独立开/关、`active_projects_only`（⚡ 仅同步在办企业）/ 全部开启 / 全部暂停批量模式，以及任意企业自定义备注名（彻底解决空表账号回退尾号辨识难）；顶部账号弹窗、Tab 1 左侧企业下拉旁同步胶囊、Tab 2 暂停提醒与一键恢复全面联动。
- **6 条后台链路彻底零读盘硬隔离**：关闭同步的企业在 `codex_tick`、`_trigger_bg_wal_sync`、`/api/changes`、5 分钟 `sync`、`_boot_warmup` 与「刷新全部企业」中全部强制跳过（0 读盘 / 0 解密），但仍可秒看历史缓存并通过单企业「刷新列表」按需手动拉新。
- **彻底根治 20 秒请求超时与「实时同步暂时不可用」**：`sync_live_db` 引入按账号单飞互斥锁（`_sync_acct_lock_for`）消除 5 路并发写踩踏，WAL 增量补丁去除高频同步 `os.fsync()` 并将 `PRAGMA quick_check` 改为 60 秒节流抽检；`/api/changes` 全面改为纯只读查询 + 异步单飞唤醒（实测 `12~24ms` 返回，永不超 20 秒）。
- **彻底根治 32~63 秒读消息卡顿与首次空屏**：`_message_index(allow_stale=True)` 命中内存旧快照直接 `<20ms` 毫秒直返（跳过 HTTP 线程里的同步索引与 Cache 扫描）；前端 `loadMessages()` 完整支持 `r.pending` 自动 1.2 秒无感续拉，新冒出的私聊/新群秒建秒现。
- **彻底根治 60~75 秒目录枚举看门狗停滞**：`_cache_dir_fingerprint` 新增 5 秒内存 TTL + 30 秒目录 `mtime_ns` 快速预检（二次命中 `0.01ms`），`task_refresh` 修复为仅失效指定单企业缓存，并对超过 24 小时无新消息的陈旧项目自动切换 30 秒低频省电检查。

### v2.6.0（单实例硬锁 + 防白嫖水印 + 需求版本水位红绿灯 + 秒级启动）
- **根治双开互殴与反重力严重卡顿**：`web_app.py` 引入 Windows 命名互斥锁（`Local\WeComAIWorkbench_8765_SingleInstance`）+ Windows 平台强制 `SO_EXCLUSIVEADDRUSE`（关闭 `SO_REUSEADDR` 同端口多绑），从内核层彻底杜绝两个 `web_app.py` 实例同时抢绑 `8765` 端口引发的磁盘 I/O 风暴与系统内存耗尽。
- **彻底修复 `launch_web.vbs` 23 行 `800A0046 没有权限` 弹窗**：`launch_web.vbs` 与 `startup_daemon.vbs` 改用按行即开即关 + `On Error Resume Next` 容错写日志，消除 29 秒独占锁冲突；连点 3 次并发启动 100% 静默零报错。
- **启动提速 38 倍 & 重扫防卡死**：启动清扫与 26 会话预热改为后台温和异步线程，`/api/health` 就绪时间从 `201s` 压降至 **`~5s`**；`rescan()` 智能跳过未变动冷账号且 `/api/rescan` 设 `hold_front_busy=False` + 360s 硬超时，不再僵死占用全局前台锁；新增 `discover_wxwork_roots()` 30s TTL 缓存与 `_load_names()` `user.db` 文件签名缓存。
- **新增初稿防白嫖平铺水印引擎**：新增 [tools/watermark_preview.py](tools/watermark_preview.py)、`POST /api/codex/watermark-preview`、Tab 2 一键「`💧 生成初稿水印版`」按钮与交付安检未加水印告警；输出全画面斜向半透明水印 + 1600px 预览 + 0 元数据，物理隔离保留无损原图。
- **新增需求版本水位与三色红绿灯**：新增 `evaluate_delivery_freshness()`、`POST /api/codex/mark-delivered`、`000_交付版本账.json` 水位核对、防「客户发一半」（90 秒连发窗口 + 截断口头禅识别）、Tab 2 四态红绿灯徽章 + 一键「`📋 复制补齐缺口口令`」；同步升级开工/续改口令模板（第 ⑥/⑦ 条硬纪律）与 `000_状态看板.md`。

### v2.5.0（全链路锁架构与企微防卡顿专项重构）
- **重构** `sync_live_db` 微锁架构：WAL 页解密、`_full_decrypt_message_db` 整库解密与侧车索引更新全部移出全局 `db_lock`，仅在最后 `<5ms` 原子替换时短持锁，彻底终结「整库重解锁死 70~90 秒 / 等待 25s 超时」。
- **修复** `ensure_key` 与 `_full_decrypt_message_db` 全链路改用 `FILE_SHARE_ALL`（`_read_shared_head`）共享只读企微原库，并严禁所有后台路径自动拉起 `rescan_keys`（240s 内存扫描），绝不在后台抢占企业微信进程。
- **修复** 旧版 5 分钟同步 `_sync_locked` 改用纯缓存 `locate_cached` 且关闭后台补扫，杜绝每 30 分钟强行重解超大冷账号（300 MB+）引发全局锁卡死。
- **优化** `sync_aux_dbs` 引入通用 `_wal_commit_stamp_for` WAL 真实提交戳去重 + 30s 后台单账号冷却；`/api/conversations` 后台 WAL 同步改单飞模式；`/api/changes` 非阻塞让路；前端新增 `document.hidden` 后台隐藏休眠与按标签页懒刷日志。
- **优化** Office 大文档（`>512 KB` 的 `.xlsx/.docx/.pptx`）扩展 5s 隔离子进程硬超时 + 跨路径内容指纹缓存（`v2|ext|size|hash`）+ 自动定位 `.venv` 解释器；`silk_to_mp3` 超时收紧至 15s；`build_cache_index` 改 `os.scandir` 提速 **9.7 倍**（`616ms → 64ms`）；活目录清理改懒算 MD5；`codex_worker` 自适应心跳（活跃 `3s` / 静止退避 `8s`）+ `watchdog` 实时打印调用栈 + `>3s` 慢阶段诊断日志；附带 [tools/fix_wxwork_system_lag.ps1](tools/fix_wxwork_system_lag.ps1) Windows 动态短端口扩容脚本。

### v2.4.1（`ca22e98` · 稳定性热修复）
- **修复** PDF 文本抽取移入带 4 秒硬超时的隔离子进程 + 持久化磁盘缓存（doc_text_cache.json），彻底根治 AutoCAD 矢量图纸 PDF 卡死主进程 7~11 分钟并暴吃内存的致命 Bug。
- **优化** sync_live_db 增加 wal_stamp 真实提交戳去重并在 quick_check 通过后回填健康缓存，稳态读盘再降 21 倍（15 秒仅 ~1.4 MB）；watchdog 自动区分系统睡眠唤醒日志。

### v2.4.0（9c7c219）
- **升级** 高情商真人话术与「客户潜台词穿透」引擎：两大一键口令新增潜台词穿透 3 问、老板/客户信息分层（禁背页码型号报菜名）、独立纯文本代码块 + 空行短气泡（彻底根治 Markdown 吞换行粘连）、客户语气镜像匹配、禁自贬、阿拉伯数字规范及 3 组高频场景正反例。
- **优化** 消息索引 LRU 缓存 `_MSG_INDEX_MAX` 由 `16` 扩容至 `64`，彻底消除多在办项目缓存互相踢出抖动；`>64 MB` 超大附件改用三段快速内容指纹（3 GB 附件从 15s 降至 `<10ms`）+ 活目录同尺寸同 mtime 零读盘跳过。
- **优化** `codex_tick` 新增项目级 `missing_names` 精准匹配触发，终结陈旧项目因无关群收图产生的传送带式连锁空刷；实测稳态 CPU 降至 `~2%`、读盘降至 `~1 MB/15s`、写盘 `0 MB/15s`。
- **修复** 补齐剩余 5 处只读解密库查询的 `immutable=True` 参数杜绝 `-wal/-shm` 侧车再生；启动自动清扫超时孤儿 `runtime/tmp_export` 临时目录与历史侧车；卡片「正在执行」呼吸灯时效由 2 小时精准收敛至 30 分钟。

### v2.3.0（`1259248`）
- `/api/codex/add-scope`、`start`、`pull-dm`、`transfer` 全面异步化消除 20s 假超时；同步到反重力/Codex 后自动清空左侧多选 + 多群防串单确认；Windows 后台设为 `BelowNormal` 优先级；旧版 5 分钟同步单群精准跳过并修复覆盖模式轻量包命名；文档正文 LRU 缓存 + `account_status` 全共享只读库头缓存。

### v2.2.0（`bfa003c`）
- 多期四态进度徽章与实时脉冲任务条、红点一键清零、单项目微锁与毫秒级配置锁、`session.db / user.db` 含 WAL 实时同步与群改名实时覆盖、单企业 `<0.5s` 秒刷、`/api/conversations` `<20ms` 水印缓存。

### v2.0.0（`d1668c1`）
- 首版完整公开版：内置全部 14 个 `decrypt/` 本地解密与解析模块、多企业过滤、三档相关性排序搜索、交付安检与无损元数据清洗、SQLite 侧车防热日志、缓存月目录精准指纹补抓。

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
├── web_app.py              本地 HTTP 服务、Win32 单实例互斥锁、异步任务池与后台预热（BelowNormal）
├── web_ui.html             单文件零构建前端工作台（三色版本红绿灯、防白嫖水印按钮、高情商口令模板）
├── wecom_tools.py          核心业务层（WAL 微锁同步、需求版本水位核对、水印引擎、活目录、交付安检）
├── tools/
│   ├── watermark_preview.py       初稿防白嫖斜向平铺水印与无元数据预览图生成器
│   └── fix_wxwork_system_lag.ps1  Windows 动态短端口扩容与防扫描优化脚本（管理员按需运行）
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
- **只读企微原始库**：全程通过 Windows 全共享只读（`FILE_SHARE_ALL`）与 `immutable=True` 读取，绝不修改或锁死企业微信原始数据库文件。
- **严禁提交私密数据**：`config.json`、`**/wxwork_keys.json`、`**/key.txt`、`*.db`、`decrypt/**/export/`、`watch_groups.txt`、`runtime/*` 均已加入 `.gitignore`。
- **合法合规使用**：本工具仅限用于个人备份与管理**本人设备、本人已登录账号**的本地聊天与工作资料，请遵守相关法律法规及所在企业信息安全规范。

## License

[MIT License](LICENSE) — 底层本地解密与只读查询模块源自 [tzwkb/wecom-agent](https://github.com/tzwkb/wecom-agent)。
