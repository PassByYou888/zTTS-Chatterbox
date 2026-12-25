# Third-Party Notices

Original code and documentation in zTTS-Chatterbox (`tts_lf_service.py`, `src/ttslf/`, `clients/pascal/TTS.*.pas`, `demos/pascal/`, `scripts/`, `docs/`) are released under Apache-2.0; see `LICENSE`. The repository was derived from the single-backend (chatterbox) runtime portion of TTS-LF 0.1.0; the Pascal demo pattern comes from the author's `TTSPascal_Demo` and was adapted to a single backend.

## 1. Third-party source included in the repository

- **Chatterbox Multilingual (Resemble AI, Llama backbone) upstream source `engines/chatterbox/` (66 files):** from https://github.com/resemble-ai/chatterbox , license: MIT. Vendored as shipped in TTS-LF for this engine; the worker imports it from this local tree only (the tokenizer asset lookup is redirected to the local model directory). License text: `LICENSES/chatterbox-MIT.txt`.
- **LingoFuse Python binding `vendor/lingofuse/`:** MIT license, Copyright (c) 2026 Lao Zhang. Unmodified Python sources so the service can call the LingoFuse native DLLs. License text: `LICENSES/lingofuse-MIT.txt`.
- **LingoFuse Pascal bindings `clients/pascal/lingofuse_import.pas`, `clients/pascal/lingofuse_helper.pas`:** same MIT license and origin.
- **Pascal client units `clients/pascal/TTS.*.pas` and demo `demos/pascal/_1517_ZTTS_Chatterbox_CLI/ztTTS_Chatterbox_demo_cli.lpr`:** from TTS-LF / TTSPascal_Demo (Apache-2.0, author), adapted to the single-backend chatterbox project (the multi-engine assertions were replaced by 10 single-backend checks; demo number 1517).

## 2. Binaries and models not distributed in the repository

- **LingoFuse native runtime:** `LingoFuse64.dll`, `z_ipc_64.dll`, `mimalloc64.dll`, `mimalloc-redirect.dll`; copy them with `scripts/fetch_runtime.ps1`; never committed. LingoFuse is MIT; mimalloc is MIT (https://github.com/microsoft/mimalloc).
- **Model weights:** `chatterbox` group (8 files, 3.0 GB) from https://github.com/resemble-ai/chatterbox (MIT), mirrored in ModelScope `PassByYou888/tts-lf-chatterbox`. Optional groups mirrored in the same repository: `chatterbox-original`, `chatterbox-pt-br`, `chatterbox-es-mx-latam`, `chatterbox-es-es`, `chatterbox-pt-pt`, `chatterbox-hi`, `chatterbox-turbo`, `chatterbox-zh-cmn`.
- **Default download source:** dedicated ModelScope repository `PassByYou888/tts-lf-chatterbox` (https://www.modelscope.cn/models/PassByYou888/tts-lf-chatterbox ), a collected mirror; no new copyright is claimed over third-party weights. Redistributions must keep the upstream licenses and attribution.
- **Model downloader:** `download_models.py` / `scripts/download_models.py` use only the Python standard library; `config/models.json` records byte size and SHA256 of every file.


## 3. Third-party runtime dependencies (not distributed)

- PyTorch 2.6.0 / torchaudio 2.6.0 (BSD-3-Clause, https://github.com/pytorch/pytorch ) and the packages pinned in `requirements/engine-chatterbox-py311.txt`; each stays under its own license.
- Python, Lazarus/FPC and the Z core library follow their respective upstream licenses; the complete Z core source copy is bundled in demos\pascal\zcore; this repository does not distribute the FPC compiler.

## 4. Notes

- Review the upstream chatterbox license and the model card before commercial use, redistribution, or deployment: Chatterbox upstream code and weights are MIT; the mirrored weights keep the resemble-ai attribution. The model card terms apply to any redistribution.
