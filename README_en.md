# zTTS-Chatterbox — Chatterbox Multilingual (Resemble AI, Llama backbone) single-backend TTS service over LingoFuse

> **Z-series open-source navigation**: this project is part of the Z-series open-source ecosystem. Project entry [zpascal.net/capabilities.html?cat=voice](https://zpascal.net/capabilities.html?cat=voice) · Capability and download overview [zpascal.net](https://zpascal.net/) · Desktop workbench [Z-Studio](https://zpascal.net/zstudio.html) · GitHub [@PassByYou888](https://github.com/PassByYou888) · Feedback [Issues](https://github.com/PassByYou888/zTTS-Chatterbox/issues)

> Chinese version: [README.md](README.md) | English version: [README_en.md](README_en.md)

`zTTS-Chatterbox` is the fourth project in the zTTS series — the stand-alone, single-backend project for **Chatterbox Multilingual (Resemble AI, Llama backbone)** (MIT), exposed through the same LingoFuse contract as every other zTTS project: App `TTS`, endpoint `ipc:tts`, protocol version 1, eight JSON APIs.

It was split out of the multi-engine `TTS-LF` bundle so that one backend = one repository: one engine source tree, one worker virtual environment, one model set, one downloader, and one native client. The original `TTS-LF` repository is unchanged; this project is the stripped-out single-backend form.

## At a glance

- **Project:** `zTTS-Chatterbox` (engine id `chatterbox`, adapter `src/ttslf/workers/chatterbox.py`)
- **Upstream project:** https://github.com/resemble-ai/chatterbox (license: MIT)
- **Protocol:** LingoFuse App `TTS`, endpoint `ipc:tts`, protocol v1
- **APIs:** `tts.info`, `tts.health`, `tts.list_engines`, `tts.list_voices`, `tts.synthesize`, `tts.ping`, `tts.bye`, `tts.shutdown`
- **Languages:** 25: zh, en, ja, ko, fr, de, es, it, pt, ru, ar, hi, tr, nl, pl, sv, da, fi, no, el, he, ms, vi, th, id
- **Voices:** 25 language presets (`zh` default, `en`, `ja`, `ko`, ...); see `tts.list_voices`
- **Audio:** 24000 Hz, mono 16-bit PCM WAV
- **Runtime model groups:** chatterbox (8 files, 3.0 GB)
- **Worker environment:** Python 3.11 (`envs/chatterbox/Scripts/python.exe`), pins in `requirements/engine-chatterbox-py311.txt`
- **Default device:** `cuda`
- **Pascal client:** `clients/pascal/` (TTS.Types / TTS.Json / TTS.Protocol / TTS.Client / TTS.Service.Manager / TTS.Facade)
- **CLI demo:** `demos/pascal/_1517_ZTTS_Chatterbox_CLI/ztTTS_Chatterbox_demo_cli.lpr` (10-check `--auto` self test)
- **Service version:** 0.1.0

## What is inside

- `tts_lf_service.py` — service entry point: `--engines`, `--selftest --engine chatterbox`, `--endpoint ipc:tts` (resident LingoFuse server).
- `src/ttslf/` — configuration, engine registry, LingoFuse transport, protocol helpers, and the single worker adapter `workers/chatterbox.py`.
- `engines/chatterbox/` — vendored upstream engine source that actually runs (no network clone at runtime).
- `config/service.json` — single engine `chatterbox`; `config/models.json` — runtime and optional model groups with byte sizes and SHA256.
- `requirements/engine-chatterbox-py311.txt` — pinned worker packages (PyTorch wheels are installed separately, see `docs/DEPENDENCIES.md`).
- `scripts/download_models.py`, `download_models.py` — standard-library model downloader / verifier for ModelScope `PassByYou888/tts-lf-chatterbox`.
- `clients/pascal/` — Object Pascal client library for the `TTS` app (the native Pascal client for this project).
- `demos/pascal/_1517_ZTTS_Chatterbox_CLI/` — Pascal CLI demo (`_1517_ZTTS_Chatterbox_CLI.exe --auto`, 10 checks).
- `docs/` — API reference, build and run guide, dependency/CPU-GPU guide, model guide, demo overview.
- `vendor/lingofuse/` — vendored LingoFuse Python binding used by the control process.

## Quick start (Windows x64)

```powershell
git clone https://github.com/PassByYou888/zTTS-Chatterbox.git
cd zTTS-Chatterbox
$env:TTS_LAB_ROOT = (Join-Path (Get-Location) 'data')

# 1. Models (8 files, about 3.0 GB) from ModelScope PassByYou888/tts-lf-chatterbox
python scripts\download_models.py --hash
python scripts\download_models.py --check --hash

# 2. Worker virtual environment (Python 3.11) + pinned packages
<Python311>\python.exe -m venv "%TTS_LAB_ROOT%\envs\chatterbox"
& "%TTS_LAB_ROOT%\envs/chatterbox/Scripts/python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
& "%TTS_LAB_ROOT%\envs/chatterbox/Scripts/python.exe" -m pip install -r requirements/engine-chatterbox-py311.txt

# 3. Service self test
python -X utf8 tts_lf_service.py --engines
python -X utf8 tts_lf_service.py --selftest --engine chatterbox --text "Hello, this is the zTTS-Chatterbox service self-test synthesis."

# 4. LingoFuse native DLLs + Pascal CLI demo (FPC 3.2.2)
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
powershell -ExecutionPolicy Bypass -File scripts\build_pascal_demo.ps1
$env:TTS_LF_PYTHON = '<Python310+>\python.exe'
.\demos\pascal\Binary\_1517_ZTTS_Chatterbox_CLI.exe --auto
```

`--auto` starts the service, runs 10 checks (service ready, connect, `tts.info`, `tts.list_engines`, `tts.list_voices`, synthesis + RIFF/WAVE validation, unknown-engine error, empty-text error, worker ready, stop) and exits 0 on `10/10 PASS`. Results land in `demos\pascal\Binary\_1517_ZTTS_Chatterbox_CLI_result.json` and `_run.log`; recorded evidence lives in `source-data/demo/`.

## Engine behaviour over the protocol

- `voice` selects a Chatterbox language preset (the same ids `tts.list_voices` returns: `zh`, `en`, `ja`, `ko`, `fr`, `de`, `es`, `it`, `pt`, `ru`, `ar`, `hi`, `tr`, `nl`, `pl`, `sv`, `da`, `fi`, `no`, `el`, `he`, `ms`, `vi`, `th`, `id`); an empty `voice` uses the default `zh`. An optional `language` parameter is used when `voice` is not a supported id.
- `speed` other than 1.0 applies a librosa time-stretch after generation; 1.0 keeps the model's native pace.
- Output is a 24 kHz, mono, 16-bit PCM WAV.
- Model files are read only from the local model directory; HuggingFace lookups of the tokenizer asset are redirected to that folder, so synthesis is fully offline.

## Documentation map

- `docs/API.md` — LingoFuse API reference and message examples
- `docs/BUILD_AND_RUN.md` — fresh-machine setup, run commands, Pascal build/run
- `docs/DEPENDENCIES.md` — three Python layers, CPU/GPU notes, troubleshooting
- `docs/MODELS.md` — ModelScope repository, groups, files, SHA256, offline layout
- `docs/DEMOS.md` — demo overview and architecture
- `demos/pascal/README.md` — CLI demo usage and build notes
- `PLATFORM_COMPATIBILITY.md` — verified environments and boundaries
- `THIRD_PARTY_NOTICES.md` — third-party source, weights and runtime licenses
- `llms.txt` — one-page digest for agents

## Verified in this repository

- `tts_lf_service.py --engines` lists exactly one engine, `chatterbox`, with `python_ok=true` and `model_ok=true`.
- `tts_lf_service.py --selftest --engine chatterbox` returns `"ok": true` and writes a 24000 Hz mono WAV (GPU worker, CUDA-capable Windows x64 machine).
- FPC 3.2.2 compiles the Pascal CLI demo with exit code 0; `_1517_ZTTS_Chatterbox_CLI.exe --auto` reports `10/10 PASS`, exit 0.
- Evidence: `source-data/demo/` (result JSON, run log, selftest JSON, WAV).

## Limits

- Windows x64 only is verified; Linux, macOS, ARM and Delphi are not verified.
- One backend only (`chatterbox`); other TTS backends are separate zTTS repositories.
- Model weights, virtual environments and the LingoFuse native DLLs are not stored in Git.

## Lazarus GUI demos (8, distinct showcase themes)

Besides the CLI self-test, this repository ships eight Lazarus + FPC (LCL) native Windows GUI demos under the **Chatterbox Radio** theme, all using the same LingoFuse `TTS` / `ipc:tts` endpoint:

- `_1615_ZTTS_Chatterbox_Studio` (Radio Desk): Single-sentence voice workbench
- `_1616_ZTTS_Chatterbox_Presets` (Show Cards): Scene preset deck
- `_1617_ZTTS_Chatterbox_Batch` (Playlist Queue): Batch reading queue
- `_1618_ZTTS_Chatterbox_Voices` (Host Audition): Voice audition room
- `_1619_ZTTS_Chatterbox_Diag` (Transmitter Health): Engine health station
- `_1649_ZTTS_Chatterbox_Duel` (Host Duel): A/B voice duel
- `_1650_ZTTS_Chatterbox_PhrasePad` (Radio Soundboard): Phrase palette
- `_1651_ZTTS_Chatterbox_ScriptMaker` (Radio Copy Desk): Script builder

Every form is a real `.lfm` design file paired with `.pas` event/business code (no batch creation of standard controls in code), body text >= 12pt, and purpose plus click path are printed at the top of each window. Each program supports `--auto` and `--shot`. See `demos/pascal/README.md` for click paths, run/build commands and `demos/pascal/LEDGER.md` for the id ledger.

## License

Own code and documentation: Apache-2.0 (`LICENSE`). Engine source keeps its own license (MIT); see `LICENSES/` and `THIRD_PARTY_NOTICES.md`.

## Related

- Upstream engine: https://github.com/resemble-ai/chatterbox
- ModelScope models: https://www.modelscope.cn/models/PassByYou888/tts-lf-chatterbox
- Multi-engine bundle (unchanged): https://github.com/PassByYou888/TTS-LF (mirror: https://gitee.com/passbyyou888/TTS-LF)
- Repository: https://github.com/PassByYou888/zTTS-Chatterbox (mirror: https://gitee.com/passbyyou888/zTTS-Chatterbox)

---

## Dependencies

- This repository is a standalone project and declares no mandatory dependency on other repositories in the family; toolchains, third-party components, models and other build/runtime requirements are described in the corresponding sections above.

---

## Technology Systems

Classified by source files:

- Audio Codec & Speech (S16)
- Cross-Language RPC & Distributed Systems (S07)
- AI (S17)

---

## Code Statistics

- Code lines (non-empty, non-comment): 31,713
- Physical lines: 41,168
- Code files: 128
- Language breakdown: Python 25,968 (81.9%); Pascal 5,583 (17.6%); Shell/Bat/PS 162 (0.5%)
- Counting rules: code lines are non-empty, non-comment lines; binaries and form/project descriptor files are excluded.

---

## Hypothetical AI Regeneration Cost Estimate

> Note: This repository was not necessarily written entirely by AI; much of the code may be human-written. The figures below are only a hypothetical budget for regenerating the entire codebase with AI from scratch, not actual expenses. Based on December 2026 API list prices (1 USD ≈ 7.1 CNY), assuming daytime work (no DeepSeek off-peak discount) and, based on statistical estimates, an average of 3 or more failed attempts per project; here we conservatively assume 3 failures (1 success + 3 failed retries = 4 attempts in total), with 5x source tokens for input and 2x for output per attempt, excluding caching and Batch discounts.
>
> No project is conjured out of thin air: every project is built through repeated failures, setbacks, and retries, which is the normal way an AI agent develops software. Before agents and the AI era became mainstream, the author also frequently overturned his own designs and architectures; each overturn was a step forward, and each overturn meant starting over from scratch. Traces of this evolution can be seen in projects such as ZServer4D and in the path from ZNet to ZNetV2.

- Source size: about 466,081 tokens (estimated at 3.34 characters/token)
- Estimated token consumption: about 9,321,620 input tokens, about 3,728,648 output tokens
- DeepSeek (deepseek-v4-pro daytime): about ¥185 ($26.00)
- Claude (Claude Sonnet 5.5/5.6): about ¥397 ($55.93)
- GPT (GPT-6.2 Sol): about ¥397 ($55.93)

---

## About the author

**Lao Zhang (QQ: 600585)** — independent developer (PassByYou888), maintaining the Z-family open-source projects. Projects and feedback: <https://github.com/PassByYou888>.

<!-- ZMODELS:START -->
## Available Models (ModelScope PassByYou888)

The local models used by this project are hosted by [PassByYou888](https://www.modelscope.cn/organization/PassByYou888) on ModelScope (4 applicable models). See [MODELS.md](MODELS.md) for each model's role in this project, upstream origin, license and download command. Web archive: [zpascal.net/models.html](https://zpascal.net/models.html).

Applicable models: `moss-tts-nano-100m`, `vibevoice-1.5b`, `moss-ttsd-v0.5`, `step-audio-tts-3b`
<!-- ZMODELS:END -->
