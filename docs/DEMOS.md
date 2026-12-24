# Demos Overview (1517)

This repository ships one Pascal CLI self-test `1517`. It synthesizes speech through LingoFuse App `TTS` (endpoint `ipc:tts`), plus eight Lazarus + FPC (LCL) desktop GUI demos in the 1600 series (5 core workbenches + 3 showcase roles); all programs exercise the shipped Pascal client units end to end through LingoFuse App `TTS` (endpoint `ipc:tts`).

## Architecture

```mermaid
flowchart LR
  P["Pascal CLI 1517 (_1517_ZTTS_Chatterbox_CLI.exe)"] -->|"LingoFuse ipc:tts"| S["tts_lf_service.py (App TTS, ipc:tts)"]
  S --> W["worker chatterbox.py"]
  W --> M["engines/chatterbox/ + local models"]
  M --> O["24000 Hz mono WAV + result JSON / run log"]
```

## 1. Pascal CLI demo (1517)

- Source: `demos/pascal/_1517_ZTTS_Chatterbox_CLI/ztTTS_Chatterbox_demo_cli.lpr`
- Executable: `demos/pascal/Binary/_1517_ZTTS_Chatterbox_CLI.exe` (build first; the four LingoFuse DLLs must sit beside it)
- Purpose: verify the Pascal client units and the service with 10 checks; starts the service, synthesizes a WAV, validates the RIFF/WAVE header, and stops the service.
- Commands:

```powershell
$env:TTS_LAB_ROOT = '<data-root>'
$env:TTS_LF_PYTHON = '<Python310+>\python.exe'
.\demos\pascal\Binary\_1517_ZTTS_Chatterbox_CLI.exe --auto
.\demos\pascal\Binary\_1517_ZTTS_Chatterbox_CLI.exe --synth --engine=chatterbox --text="Hello, this is the Pascal-to-LingoFuse synthesis test for the zTTS-Chatterbox single-backend speech service."
```

- Verified: `RESULT: 10/10 PASS`, exit 0. Exact timings are recorded in `source-data/demo/_1517_ZTTS_Chatterbox_CLI_result.json` and `_run.log`.
- Detailed guide: `demos/pascal/README.md`.

## Evidence

The CLI evidence is the result JSON, run log and synthesized WAV under `source-data/demo/`. Each GUI demo also supports `--auto --shot`, which writes `_result.json`, `_run.log` into `demos/pascal/Binary/` and a real window screenshot `_screen.png` into its project folder. See `demos/pascal/README.md` for click paths and `demos/pascal/LEDGER.md` for ids.

## Lazarus + FPC native GUI demos (8, distinct showcase themes)

Besides the CLI self-test, this repository ships eight standalone Lazarus / FPC (LCL) desktop GUI demos built around the **Chatterbox Radio** theme.

- All eight share one LingoFuse `TTS` / `ipc:tts` endpoint, `TTSGui.Core.pas`, and the same `.lfm` + `.pas` development route, while each has its own palette, gradient header artwork, layout and workflow: 5 core workbenches (Studio / Presets / Batch / Voices / Diag) plus 3 showcase roles for this repository (Duel, PhrasePad, ScriptMaker).
- Every form is a complete `.lfm` design file paired with a `.pas` unit holding only event handlers and business logic; `.lfm` and `.pas` are text-edited, then compiled, run, screenshotted and refined without an IDE designer and without batch-creating standard controls at runtime.
- Body text is >= 12pt; each window states brand, purpose and click path at the top; user-visible paths show file names only.
- Sources and Lazarus projects live under `demos\pascal\_<id>_...\`; executables are built into `demos\pascal\Binary\`. Each supports `--auto` (writes `_result.json` / `_run.log`) and `--shot` (`_screen.png`).

- **`_1615_ZTTS_Chatterbox_Studio`** — Radio Desk / 电台创作台: Single-sentence voice workbench Click path: edit text -> pick voice/speed -> [Synthesize & Play] -> [Play] / [Open Folder]. Auto: --auto synthesizes the first sample and writes result/log/screenshot.
- **`_1616_ZTTS_Chatterbox_Presets`** — Show Cards / 电台栏目卡: Scene preset deck Click path: pick preset -> edit copy -> pick voice/speed -> [Generate Local Dub] -> [Play Last] / [Open Folder]. Auto: --auto loads the first scene and generates it.
- **`_1617_ZTTS_Chatterbox_Batch`** — Playlist Queue / 播单生产队列: Batch reading queue Click path: one line per item -> pick voice/speed -> [Start Batch Synthesis] -> queue/log -> [Play Last] / [Open Folder]. Auto: --auto runs the built-in queue.
- **`_1618_ZTTS_Chatterbox_Voices`** — Host Audition / 主播试音间: Voice audition room Click path: pick voice -> edit audition sample -> [Preview Selected Voice] -> [Play Last] / [Open Folder]. Auto: --auto auditions the default voice.
- **`_1619_ZTTS_Chatterbox_Diag`** — Transmitter Health / 发射塔健康台: Engine health station Click path: [Run All Checks] -> inspect PASS/FAIL and service info -> optional [Ping]. Auto: --auto runs all 8 checks and screenshots the report.
- **`_1649_ZTTS_Chatterbox_Duel`** — Host Duel / 主播对决台: A/B voice duel Click path: pick voice A and B -> edit the shared line -> [Start A/B Duel] -> [Play A] / [Play B]. Auto: --auto runs both sides A then B.
- **`_1650_ZTTS_Chatterbox_PhrasePad`** — Radio Soundboard / 电台音效板: Phrase palette Click path: click phrase tiles -> edit paragraph -> pick voice/speed -> [Synthesize Paragraph] -> play. Auto: --auto joins two phrases and synthesizes them.
- **`_1651_ZTTS_Chatterbox_ScriptMaker`** — Radio Copy Desk / 电台稿工坊: Script builder Click path: fill four fields -> [Build Script] -> review/edit preview -> [Synthesize Script] -> play. Auto: --auto fills the sample fields and synthesizes the script.
