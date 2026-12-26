# zTTS-Chatterbox — Chatterbox Multilingual（Resemble AI，Llama 骨干）单后端 TTS 服务，走 LingoFuse 协议

> **Z 系开源项目导航**：本项目属于 Z 系开源生态。项目入口 [zpascal.net/models.html](https://zpascal.net/models.html) · 能力与下载总览 [zpascal.net](https://zpascal.net/) · 桌面工作台 [Z-Studio](https://zpascal.net/zstudio.html) · 开源主页 [GitHub @PassByYou888](https://github.com/PassByYou888) · 问题反馈 [Issues](https://github.com/PassByYou888/zTTS-Chatterbox/issues)

> 中文版：[README.md](README.md) | English version: [README_en.md](README_en.md)

`zTTS-Chatterbox` 是 zTTS 系列的第 4 个项目——专为 **Chatterbox Multilingual（Resemble AI，Llama 骨干）**（MIT 许可）打造的单后端独立项目，通过与其他 zTTS 项目完全相同的 LingoFuse 契约对外提供服务：App `TTS`、端点 `ipc:tts`、协议版本 1、8 个 JSON API。

它是从多引擎的 `TTS-LF` 套件中拆分出来的，做到“一个后端 = 一个仓库”：一棵引擎源码树、一个 worker 虚拟环境、一套模型、一个下载器、一个原生客户端。原来的 `TTS-LF` 仓库保持不变；本项目是剥离出来的单后端形态。

## 一览

- **项目**：`zTTS-Chatterbox`（引擎 id `chatterbox`，适配器 `src/ttslf/workers/chatterbox.py`）
- **上游项目**：https://github.com/resemble-ai/chatterbox （许可：MIT）
- **协议**：LingoFuse App `TTS`，端点 `ipc:tts`，协议 v1
- **API**：`tts.info`、`tts.health`、`tts.list_engines`、`tts.list_voices`、`tts.synthesize`、`tts.ping`、`tts.bye`、`tts.shutdown`
- **语言**：25 种：zh、en、ja、ko、fr、de、es、it、pt、ru、ar、hi、tr、nl、pl、sv、da、fi、no、el、he、ms、vi、th、id
- **音色**：25 个语言预设（默认 `zh`，另有 `en`、`ja`、`ko` 等）；见 `tts.list_voices`
- **音频**：24000 Hz，单声道 16 位 PCM WAV
- **运行时模型组**：chatterbox（8 个文件，3.0 GB）
- **Worker 环境**：Python 3.11（`envs/chatterbox/Scripts/python.exe`），版本锁定在 `requirements/engine-chatterbox-py311.txt`
- **默认设备**：`cuda`
- **Pascal 客户端**：`clients/pascal/`（TTS.Types / TTS.Json / TTS.Protocol / TTS.Client / TTS.Service.Manager / TTS.Facade）
- **CLI 演示**：`demos/pascal/_1517_ZTTS_Chatterbox_CLI/ztTTS_Chatterbox_demo_cli.lpr`（`--auto` 运行 10 项自检）
- **服务版本**：0.1.0

## 仓库里有什么

- `tts_lf_service.py` — 服务入口：`--engines`、`--selftest --engine chatterbox`、`--endpoint ipc:tts`（常驻 LingoFuse 服务端）。
- `src/ttslf/` — 配置、引擎注册表、LingoFuse 传输、协议辅助函数，以及唯一的 worker 适配器 `workers/chatterbox.py`。
- `engines/chatterbox/` — 随仓内置、真正运行的上游引擎源码（运行时不再联网克隆）。
- `config/service.json` — 单一引擎 `chatterbox`；`config/models.json` — 运行时与可选模型组，含字节数与 SHA256。
- `requirements/engine-chatterbox-py311.txt` — 锁定的 worker 依赖包（PyTorch wheel 单独安装，见 `docs/DEPENDENCIES.md`）。
- `scripts/download_models.py`、`download_models.py` — 面向 ModelScope `PassByYou888/tts-lf-chatterbox` 的标准库模型下载/校验器。
- `clients/pascal/` — `TTS` App 的 Object Pascal 客户端库（本项目的原生 Pascal 客户端）。
- `demos/pascal/_1517_ZTTS_Chatterbox_CLI/` — Pascal CLI 演示（`_1517_ZTTS_Chatterbox_CLI.exe --auto`，10 项检查）。
- `docs/` — API 参考、构建与运行指南、依赖与 CPU/GPU 指南、模型指南、演示概览。
- `vendor/lingofuse/` — 控制进程使用的随仓 LingoFuse Python 绑定。

## 快速开始（Windows x64）

```powershell
git clone https://github.com/PassByYou888/zTTS-Chatterbox.git
cd zTTS-Chatterbox
$env:TTS_LAB_ROOT = (Join-Path (Get-Location) 'data')

# 1. 从 ModelScope PassByYou888/tts-lf-chatterbox 下载模型（8 个文件，约 3.0 GB）
python scripts\download_models.py --hash
python scripts\download_models.py --check --hash

# 2. 创建 worker 虚拟环境（Python 3.11）并安装锁定依赖
<Python311>\python.exe -m venv "%TTS_LAB_ROOT%\envs\chatterbox"
& "%TTS_LAB_ROOT%\envs/chatterbox/Scripts/python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
& "%TTS_LAB_ROOT%\envs/chatterbox/Scripts/python.exe" -m pip install -r requirements/engine-chatterbox-py311.txt

# 3. 服务自检
python -X utf8 tts_lf_service.py --engines
python -X utf8 tts_lf_service.py --selftest --engine chatterbox --text "Hello, this is the zTTS-Chatterbox service self-test synthesis."

# 4. LingoFuse 原生 DLL 与 Pascal CLI 演示（FPC 3.2.2）
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
powershell -ExecutionPolicy Bypass -File scripts\build_pascal_demo.ps1
$env:TTS_LF_PYTHON = '<Python310+>\python.exe'
.\demos\pascal\Binary\_1517_ZTTS_Chatterbox_CLI.exe --auto
```

`--auto` 会启动服务并依次执行 10 项检查（服务就绪、连接、`tts.info`、`tts.list_engines`、`tts.list_voices`、合成并校验 RIFF/WAVE、未知引擎错误、空文本错误、worker 就绪、停止），`10/10 PASS` 时以退出码 0 结束。结果写入 `demos\pascal\Binary\_1517_ZTTS_Chatterbox_CLI_result.json` 与 `_run.log`；留档证据在 `source-data/demo/`。

## 引擎在协议上的行为

- `voice` 选择一个 Chatterbox 语言预设（与 `tts.list_voices` 返回的 id 相同：`zh`、`en`、`ja`、`ko`、`fr`、`de`、`es`、`it`、`pt`、`ru`、`ar`、`hi`、`tr`、`nl`、`pl`、`sv`、`da`、`fi`、`no`、`el`、`he`、`ms`、`vi`、`th`、`id`）；`voice` 留空时使用默认的 `zh`。当 `voice` 不是受支持的 id 时，使用可选的 `language` 参数。
- `speed` 不等于 1.0 时，会在生成后用 librosa 做时间伸缩；1.0 保持模型原生语速。
- 输出为 24 kHz、单声道、16 位 PCM WAV。
- 模型文件只从本地模型目录读取；分词器资源的 HuggingFace 查询会被重定向到该目录，因此合成完全离线。

## 文档地图

- `docs/API.md` — LingoFuse API 参考与消息示例
- `docs/BUILD_AND_RUN.md` — 全新机器环境搭建、运行命令、Pascal 构建/运行
- `docs/DEPENDENCIES.md` — 三层 Python 依赖、CPU/GPU 说明、故障排查
- `docs/MODELS.md` — ModelScope 仓库、模型组、文件、SHA256、离线布局
- `docs/DEMOS.md` — 演示概览与架构
- `demos/pascal/README.md` — CLI 演示用法与构建说明
- `PLATFORM_COMPATIBILITY.md` — 已验证环境与边界
- `THIRD_PARTY_NOTICES.md` — 第三方源码、权重与运行时许可
- `llms.txt` — 面向智能体的一页速览

## 本仓库已验证

- `tts_lf_service.py --engines` 恰好列出一个引擎 `chatterbox`，且 `python_ok=true`、`model_ok=true`。
- `tts_lf_service.py --selftest --engine chatterbox` 返回 `"ok": true` 并写出 24000 Hz 单声道 WAV（GPU worker，支持 CUDA 的 Windows x64 机器）。
- FPC 3.2.2 编译 Pascal CLI 演示退出码为 0；`_1517_ZTTS_Chatterbox_CLI.exe --auto` 报告 `10/10 PASS`，退出码 0。
- 证据：`source-data/demo/`（结果 JSON、运行日志、自检 JSON、WAV）。

## 限制

- 仅验证 Windows x64；Linux、macOS、ARM 与 Delphi 未验证。
- 只有一个后端（`chatterbox`）；其他 TTS 后端在各自的 zTTS 仓库中。
- 模型权重、虚拟环境与 LingoFuse 原生 DLL 不存入 Git。

## Lazarus GUI 演示（8 个，各有独立展示主题）

除 CLI 自检外，本仓库还在 **Chatterbox Radio** 主题下提供 8 个 Lazarus + FPC（LCL）原生 Windows GUI 演示，全部使用同一个 LingoFuse `TTS` / `ipc:tts` 端点：

- `_1615_ZTTS_Chatterbox_Studio`（Radio Desk）：单句语音工作台
- `_1616_ZTTS_Chatterbox_Presets`（Show Cards）：场景预设卡组
- `_1617_ZTTS_Chatterbox_Batch`（Playlist Queue）：批量朗读队列
- `_1618_ZTTS_Chatterbox_Voices`（Host Audition）：音色试听室
- `_1619_ZTTS_Chatterbox_Diag`（Transmitter Health）：引擎健康站
- `_1649_ZTTS_Chatterbox_Duel`（Host Duel）：A/B 音色对决
- `_1650_ZTTS_Chatterbox_PhrasePad`（Radio Soundboard）：短语面板
- `_1651_ZTTS_Chatterbox_ScriptMaker`（Radio Copy Desk）：脚本构建器

每个窗体都是真实的 `.lfm` 设计文件与 `.pas` 事件/业务代码成对实现（不在代码里批量创建标准控件），正文不小于 12pt，窗口顶部写明用途与具体点击路径。每个程序支持 `--auto` 与 `--shot`。点击路径、运行/构建命令见 `demos/pascal/README.md`，编号台账见 `demos/pascal/LEDGER.md`。

## 许可

自有代码与文档：Apache-2.0（`LICENSE`）。引擎源码保留其自身许可（MIT）；见 `LICENSES/` 与 `THIRD_PARTY_NOTICES.md`。

## 相关链接

- 上游引擎：https://github.com/resemble-ai/chatterbox
- ModelScope 模型：https://www.modelscope.cn/models/PassByYou888/tts-lf-chatterbox
- 多引擎套件（保持不变）：https://github.com/PassByYou888/TTS-LF （镜像：https://gitee.com/passbyyou888/TTS-LF）
- 本仓库：https://github.com/PassByYou888/zTTS-Chatterbox （镜像：https://gitee.com/passbyyou888/zTTS-Chatterbox）

## 项目依赖关系

- 本仓库为独立项目，不声明对其他同族仓库的强制依赖；工具链、第三方组件、模型以及其他构建/运行要求见上文相应章节。

---

## 技术体系构成

按源码文件归类：

- 音频编解码与语音体系（S16）
- 跨语言 RPC 与分布式体系（S07）
- AI 体系（S17）

---

## 代码量统计

- 代码行（非空、非注释）：31,713 行
- 物理行：41,168 行
- 代码文件：128 个
- 语言构成：Python 25,968 行（81.9%）；Pascal 5,583 行（17.6%）；Shell/Bat/PS 162 行（0.5%）
- 统计口径：代码行为非空且非注释行，不统计二进制、窗体与工程描述文件。

---

## AI 重生成成本假设估算

> 说明：本仓库代码不一定是全部由 AI 生成，很多可能由人工编写；以下仅为“如果本项目全部代码由 AI 从零重新生成”的假设性估算，不代表实际发生费用。价格按 2026 年 12 月 API 标价（1 美元 ≈ 7.1 元人民币）；假设白天工作（不使用 DeepSeek 夜间空闲折扣），按统计学估算，平均每个项目会失败 3 次以上；这里按 3 次失败保守计算（1 次成功 + 3 次失败重试，共 4 次尝试），每轮尝试按源码 token 的输入 5 倍、输出 2 倍计算，不含缓存与 Batch 折扣。
>
> 所有项目都不是凭空造出来的，而是在反反复复的失败、跌倒与重试中不断尝试做出来的，这也是 AI 智能体开发项目的常态。在智能体与 AI 时代普及之前，作者经常推翻自己的设计与架构；每一次推翻都是一次进步，每一次推翻也都是从头再来。大家可以从 ZServer4D，以及从 ZNet 到 ZNetV2 等项目的演进中看到这种蛛丝马迹。

- 源码规模：约 466,081 tokens（按 3.34 字符/token 抽样换算）
- 假设 token 消耗：输入约 9,321,620 tokens、输出约 3,728,648 tokens
- DeepSeek（deepseek-v4-pro 白天价）：约 ¥185（$26.00）
- Claude（Claude Sonnet 5.5/5.6）：约 ¥397（$55.93）
- GPT（GPT-6.2 Sol）：约 ¥397（$55.93）

---

## 关于作者

**老张（QQ: 600585）** — 独立开发者（PassByYou888），长期维护 Z 系开源项目。项目与反馈：<https://github.com/PassByYou888>。

<!-- ZMODELS:START -->
## 可用大模型（ModelScope PassByYou888）

本项目的本地大模型由 [PassByYou888](https://www.modelscope.cn/organization/PassByYou888) 托管在 ModelScope，共 4 个适用模型；每个模型在本项目中的作用、原始发源地（上游）、许可与下载命令见 [MODELS.md](MODELS.md)，网站存档见 [zpascal.net/models.html](https://zpascal.net/models.html)。

适用模型：`moss-tts-nano-100m`、`vibevoice-1.5b`、`moss-ttsd-v0.5`、`step-audio-tts-3b`
<!-- ZMODELS:END -->
