# dictate

Hold-to-talk dictation for Linux: hold a key, speak, let go, and the text is on the clipboard. It runs whisper.cpp on your own computer, so no audio leaves it.

<img src="docs/banner.png" alt="Pixel art: a microphone sends sound waves past a keyboard with one key held down, and the words land on a clipboard" width="100%">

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
make check    # bash syntax check
make lint     # ShellCheck
make test     # the filter and a whole dictation; needs ffmpeg
```

MIT licence.
