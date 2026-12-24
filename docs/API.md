# zTTS-Chatterbox API Reference

The service identity on LingoFuse is fixed: App name `TTS`, default endpoint `ipc:tts`, protocol version 1. All APIs use LingoFuse Call with JSON object requests and responses. The Pascal side corresponds to `clients/pascal/TTS.Client.pas` and `TTS.Protocol.pas`.

## Common envelope

- Success: `{"ok":true,"data":{...}}`
- Failure: `{"ok":false,"error":{"code":"...","message":"..."}}`
- Common error codes: `UNKNOWN_ENGINE`, `TEXT_EMPTY`, `BAD_REQUEST`, `ENGINE_DISABLED`, `WORKER_FAILED`.

## tts.info

- Request: `data:{}`
- Response: `service` (`zTTS-Chatterbox`), `version`, `protocol`, `app` (`TTS`), `default_engine` (`chatterbox`), `engines_total` (1), `engines_ready`, `uptime_s`, `synth_count`, `fail_count`, `out_dir`, `python`.

## tts.health

- Request: `data:{}`
- Response: all `tts.info` fields plus an `engines` detail list.

## tts.list_engines

- Response: `{"default":"chatterbox","engines":[{"id":"chatterbox","title":"Chatterbox Multilingual (Resemble AI, Llama backbone)","upstream":"https://github.com/resemble-ai/chatterbox","license":"MIT","languages":[...],"device":"cuda","enabled":true,"python_ok":true,"model_ok":true,"running":false,"status":"stopped|ready|...","default_voice":"zh","voice_count":4,"notes":"..."}]}`.

## tts.list_voices

- Request: `data:{"engine":"chatterbox"}` (omitting `engine` selects the default engine).
- Response: `{"engine":"chatterbox","default":"zh","count":4,"voices":[{"id":"zh","name":"..."}, {"id":"en","name":"..."}, {"id":"ja","name":"..."}, {"id":"ko","name":"..."}]}`

## tts.synthesize

- Request: `data:{"text":"...","engine":"chatterbox","voice":"","speed":1.0,"out":"optional absolute WAV path"}`
- `text` must be non-empty (max 2000 chars per call by default); `engine` defaults to `chatterbox`.
- `voice` is a Chatterbox language preset id (`zh` default, 25 ids in total); `speed` (default 1.0) is applied by librosa time-stretch; optional `language` is honoured when `voice` is not a preset id.
- Response: `{"ok":true,"engine":"chatterbox","voice":"...","audio_path":"...wav","sample_rate":24000,"duration_s":...,"channels":1,"synth_s":...,"rtf":...,"file_bytes":...,"text_chars":...,"wall_ms":...}`
- Audio format: mono 16-bit PCM WAV at 24000 Hz (native sample rate).

## tts.ping / tts.bye / tts.shutdown

- `tts.ping`: liveness check.
- `tts.bye`: caller leave registration; does not stop the service.
- `tts.shutdown`: asks the service process to exit (the Pascal `--auto` demo calls it at the end).

## LingoFuse message examples

```json
{"v":1,"seq":7,"data":{"text":"Hello, this is the Pascal-to-LingoFuse synthesis test for the zTTS-Chatterbox single-backend speech service.","engine":"chatterbox","voice":"","speed":1.0}}
```

```json
{"ok":true,"data":{"audio_path":"<data-root>/out/pascal_chatterbox_demo.wav","engine":"chatterbox","voice":"zh","sample_rate":24000,"duration_s":4.2,"channels":1,"synth_s":3.1,"rtf":0.7,"file_bytes":134000,"text_chars":36,"wall_ms":3100.0}}
```

## Engine configuration (`config/service.json`)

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

`voices` are the 25 language presets reported by `ChatterboxMultilingualTTS.get_supported_languages()`; the default voice is `zh`.
