# Demos Overview (1517)

This repository ships one Pascal CLI self-test `1517`. It synthesizes speech through LingoFuse App `TTS` (endpoint `ipc:tts`), plus five Lazarus + FPC (LCL) desktop GUI demos in the 1600 series; all programs exercise the shipped Pascal client units end to end through LingoFuse App `TTS` (endpoint `ipc:tts`).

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
