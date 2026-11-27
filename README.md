<p align="center"><img src="docs/banner.png" alt="Pixel art: a microphone sends sound waves past a keyboard with one key held down, and the words land on a clipboard" width="100%"></p>

# dictate

Hold-to-talk dictation for Linux. Hold a key, speak, let go, and the text is on the clipboard. It runs whisper.cpp on your own computer, so no audio leaves it. It never types or presses keys for you.

## How it works

Pressing the key starts `pw-record`. Letting go stops it and passes the audio to `whisper-cli`, with Silero voice detection so pauses don't turn into made-up words. A small filter then drops what Whisper hears in silence ("Thank you.", "Thanks for watching") and folds a sentence that loops back to one copy. The text goes to `wl-copy`, and a notification shows it.

A recording stops itself after five minutes. Each run's audio lives in its own folder under `$XDG_RUNTIME_DIR/dictate` and is deleted when the run ends. The log there keeps what was heard and how long it took.

## Run it

On Arch Linux:

```sh
sudo pacman -S whisper-cpp pipewire wl-clipboard libnotify ffmpeg python
mkdir -p ~/.local/share/whisper-cpp/models
# download ggml-large-v3-turbo-q5_0.bin and ggml-silero-v6.2.0.bin into that folder
install -m 755 dictate ~/.local/bin/dictate
```

Bind a key in Hyprland, start on press and stop on release:

```
bind = SUPER, D, exec, dictate start
bindr = SUPER, D, exec, dictate stop
```

`dictate file clip.wav` prints the text of a recording.

Settings, all optional:

- `WHISPER_MODEL`, `WHISPER_VAD_MODEL`: other model files.
- `WHISPER_PROMPT`: words to expect, such as names. Set `WHISPER_MAX_CONTEXT` to its token count + 1.
- `DICTATE_MAX`: the longest recording, in seconds (300).
- `DICTATE_SOURCE=clip.wav` and `DICTATE_DRY=1`: for tests, record a file instead of the microphone, and log instead of copying.

## Test

```sh
make check    # bash syntax check
make lint     # ShellCheck
make test     # needs ffmpeg
```

`make test` checks the filter on sample Whisper output, then runs a whole dictation, start to stop, with a stand-in for `whisper-cli`: the text is copied, silence copies nothing, and the recording is deleted afterwards. If the models are installed, it also has Whisper transcribe `tests/jfk.wav`, which is in the public domain (from whisper.cpp's samples). CI runs everything except that last test.

## Layout

```
dictate        the script: start, stop, the Whisper call and the silence filter
tests/run.sh   the tests; with the models installed, also transcribes jfk.wav
tests/jfk.wav  a short speech clip for that test
Makefile       check (bash -n), lint (shellcheck), test
STATUS.md      state and what is next
```

## Status

Complete, as of 27 November 2026. See [STATUS.md](STATUS.md).

## Licence

MIT, see [LICENSE](LICENSE).
