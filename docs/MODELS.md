# Model Repository and Download Guide

## 1. Where the models come from

Model weights are **not** in the Git repository. They are downloaded from the author's dedicated ModelScope repository:

- ModelScope repository: https://www.modelscope.cn/models/PassByYou888/tts-lf-chatterbox
- File URL template: `https://www.modelscope.cn/models/PassByYou888/tts-lf-chatterbox/resolve/master/<file path>`
- Repository total: 9 groups, 8 runtime files, about 3.0 GB
- Upstream source: https://github.com/resemble-ai/chatterbox ; license: MIT

## 2. Model groups in `config/models.json`

### Runtime groups (required)

- ``chatterbox` — 8 files, 3.0 GB, dest `models/chatterbox`, ModelScope `PassByYou888/tts-lf-chatterbox``

### Optional groups (not required by the default configuration)

- `chatterbox-original` — 8 files, 9.9 GB, prefix `(root)`
- `chatterbox-pt-br` — 4 files, 4.0 GB, prefix `chatterbox-pt-br`
- `chatterbox-es-mx-latam` — 4 files, 4.0 GB, prefix `chatterbox-es-mx-latam`
- `chatterbox-es-es` — 4 files, 4.0 GB, prefix `chatterbox-es-es`
- `chatterbox-pt-pt` — 4 files, 4.0 GB, prefix `chatterbox-pt-pt`
- `chatterbox-hi` — 4 files, 4.0 GB, prefix `chatterbox-hi`
- `chatterbox-turbo` — 11 files, 3.8 GB, prefix `chatterbox-turbo`
- `chatterbox-zh-cmn` — 6 files, 4.0 GB, prefix `chatterbox-zh-cmn`

- Optional groups are never downloaded by the default command; add `--group <name>` to fetch one. `models.json` remains the single source of truth for their titles, file lists and SHA256 values.

`chatterbox` is the runtime group. The optional groups mirror other upstream Chatterbox releases (`chatterbox-original` is the English-only original weights, about 9.9 GB; `chatterbox-turbo`, `chatterbox-zh-cmn` and the Portuguese/Spanish/Hindi variants). They are never downloaded by the default command; the worker always uses the `chatterbox` group in `models/chatterbox`.

## 3. Files in the runtime groups

### `chatterbox` — Chatterbox Multilingual（Resemble AI）

Group total: 8 files, 3.0 GB.

- `Cangjie5_TC.json` — 1920163 bytes, SHA256 `7073fd9de919443ae88e0bd2449917a65fe54898a4413ed1edcc4b67f28bce8c`
- `conds.pt` — 107374 bytes, SHA256 `6552d70568833628ba019c6b03459e77fe71ca197d5c560cef9411bee9d87f4e`
- `grapheme_mtl_merged_expanded_v1.json` — 69989 bytes, SHA256 `69632f47220a788a52ce2661d096453c5655e9bf25289d89a8d832c46ee07dbf`
- `mtl_tokenizer.json` — 68125 bytes, SHA256 `e7f9364e2c279b2de19f417a83624d9887532a56daec2ddddac470cc71693253`
- `s3gen_v3.safetensors` — 1056381804 bytes, SHA256 `4a46190f3dccc2230fbb3488a930bccc925862ee68f2662433dfcfe93ce6c2cb`
- `t3_mtl23ls_v3.safetensors` — 2143989928 bytes, SHA256 `5abca8321ede76f8e61f1cc0d19aea6c946b28871017ce8726f8a69203f05953`
- `tokenizer.json` — 25470 bytes, SHA256 `d71e3a44eabb1784df9a68e9f95b251ecbf1a7af6a9f50835856b2ca9d8c14a5`
- `ve.safetensors` — 5695784 bytes, SHA256 `f0921cab452fa278bc25cd23ffd59d36f816d7dc5181dd1bef9751a7fb61f63c`


## 4. Download and verify

```powershell
$env:TTS_LAB_ROOT = (Join-Path (Get-Location) 'data')

# Download all groups listed in config/models.json
python scripts\download_models.py --hash

# Check local completeness only (size + SHA256)
python scripts\download_models.py --check --hash

# Only the runtime groups, or one group
python scripts\download_models.py --hash --runtime-only
python scripts\download_models.py --hash --group chatterbox
```

- Files are written as `<name>.part` and renamed after the size check; interrupted downloads resume when the server supports Range.
- `--hash` verifies SHA256 and removes/re-downloads abnormal files.
- Point an existing data root: `python scripts\download_models.py --dest <data-root> --check --hash`.

## 5. How the service references the models

Engine `chatterbox` in `config/service.json`:

```json
{
  "engines": {
    "chatterbox": {
      "title": "Chatterbox Multilingual (Resemble AI, Llama backbone)",
      "upstream": "https://github.com/resemble-ai/chatterbox",
      "license": "MIT",
      "adapter": "chatterbox",
      "enabled": true,
      "python": "${TTS_LAB_ROOT}/envs/chatterbox/Scripts/python.exe",
      "model_dir": "${TTS_LAB_ROOT}/models/chatterbox",
      "required_files": [
        "t3_mtl23ls_v3.safetensors",
        "s3gen_v3.safetensors"
      ],
      "languages": [
        "zh",
        "en",
        "ja",
        "ko",
        "fr",
        "de",
        "es",
        "it",
        "pt",
        "ru",
        "ar",
        "hi",
        "tr",
        "nl",
        "pl",
        "sv",
        "da",
        "fi",
        "no",
        "el",
        "he",
        "ms",
        "vi",
        "th",
        "id"
      ],
      "notes": "Standalone deployment passed service selftest and LingoFuse integration test (2026-12-22)",
      "repo_dir": "${TTS_LAB_ROOT}/repos/chatterbox",
      "default_voice": "zh",
      "device": "cuda",
      "voices": [
        {
          "id": "zh",
          "name": "Chinese"
        },
        {
          "id": "en",
          "name": "English"
        },
        {
          "id": "ja",
          "name": "Japanese"
        },
        {
          "id": "ko",
          "name": "Korean"
        }
      ]
    }
  }
}
```

If you move the models, update `TTS_LAB_ROOT` (or those paths) and run `python -X utf8 tts_lf_service.py --engines` to confirm `model_ok=true`.

## 6. Licenses

- `engines/chatterbox/` source: MIT (`LICENSES/chatterbox-MIT.txt`); upstream resemble-ai/chatterbox.
- Weights in the `chatterbox` and optional groups: Chatterbox Multilingual, MIT, distribute/redistribute with upstream attribution.
