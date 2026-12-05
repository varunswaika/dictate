# dictate

Hold-to-talk dictation for Linux: hold a key, speak, let go, and the text is on the clipboard. It runs whisper.cpp on your own computer, so no audio leaves it.

![Pixel art: a microphone sends sound waves past a keyboard with one key held down, and the words land on a clipboard](docs/banner.png)

## Try it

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

`dictate file clip.wav` prints the text of a recording. Settings are at the top of the script.

## Build and test

```sh
make test     # the filter and a whole dictation; needs ffmpeg
make check    # bash syntax check, then the tests (what CI runs)
make lint     # ShellCheck
```

Status: [STATUS.md](STATUS.md). MIT licence.
