#!/usr/bin/env bash
# Tests for dictate.
# 1. The filter that cleans Whisper's output.
# 2. A whole dictation, start to stop, with a stand-in for whisper-cli: a tone plays in place of the microphone and
#    DICTATE_DRY=1 writes the text to a file instead of the clipboard.
# 3. With the real models installed, Whisper transcribes tests/jfk.wav. Without them this test is skipped.
set -u
cd "$(dirname "$0")/.." || exit 1
fails=0
pass() { printf 'ok    %s\n' "$1"; }
fail() { printf 'FAIL  %s\n' "$1"; fails=$((fails + 1)); }
skip() { printf 'skip  %s\n' "$1"; }

# clean <name> <whisper output> <want>
clean() {
  local got
  got=$(printf '%b' "$2" | ./dictate clean 2>/dev/null)
  if [ "$got" = "$3" ]; then pass "filter: $1"; else fail "filter: $1: got '$got', want '$3'"; fi
}
seg() { printf '[00:00:%s --> 00:00:%s]  %s\\n' "$1" "$2" "$3"; }

clean "keeps plain speech" "$(seg 00.000 02.000 'Hello there.')" "Hello there."
clean "drops a lone thank you, heard in silence" "$(seg 00.000 01.000 'Thank you.')" ""
clean "drops tags like [BLANK_AUDIO]" "$(seg 00.000 01.000 '[BLANK_AUDIO]')" ""
clean "keeps a real thank you at the end" \
  "$(seg 00.000 02.000 'Send the report today.')$(seg 02.000 03.000 'Thank you.')" "Send the report today. Thank you."
clean "drops a thank you shorter than any word" \
  "$(seg 00.000 02.000 'Send the report today.')$(seg 02.000 02.100 'Thank you.')" "Send the report today."
clean "drops subtitle credits" "$(seg 00.000 03.000 'Hello. Thanks for watching!')" "Hello."
clean "keeps a looped clause once" "$(seg 00.000 03.000 'Go on. Go on. Go on. Go on.')" "Go on."
clean "keeps a sentence said three times on purpose" \
  "$(seg 00.000 03.000 'Yes, we can. Yes, we can. Yes, we can.')" "Yes, we can. Yes, we can. Yes, we can."
clean "keeps a looped run of five clauses once" \
  "$(seg 00.000 03.000 'One, two, three, four, five. One, two, three, four, five. One, two, three, four, five. One, two, three, four, five.')" \
  "One, two, three, four, five."
clean "keeps an unpunctuated loop once" "$(seg 00.000 03.000 'and then and then and then we left')" "and then we left"

# A whole dictation with a stand-in for whisper-cli, which prints $STUB_SAYS.
command -v ffmpeg >/dev/null || { echo "ffmpeg is needed for the dictation tests" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home/.local/share/whisper-cpp" "$tmp/run"
cat > "$tmp/bin/whisper-cli" <<'SH'
#!/bin/sh
echo "total duration of speech segments: 1.5" >&2
printf '%b' "$STUB_SAYS"
SH
chmod +x "$tmp/bin/whisper-cli"
ffmpeg -nostdin -v error -f lavfi -i "sine=frequency=440:duration=3" -ar 16000 -ac 1 -y "$tmp/tone.wav"
d="$tmp/run/dictate"

# dictation <stand-in's output>: holds the key for 1.5 s
dictation() {
  local e=(env PATH="$tmp/bin:$PATH" HOME="$tmp/home" XDG_RUNTIME_DIR="$tmp/run" DICTATE_SOURCE="$tmp/tone.wav"
    DICTATE_DRY=1 STUB_SAYS="$1")
  "${e[@]}" ./dictate start >/dev/null 2>&1
  sleep 1.5
  "${e[@]}" ./dictate stop >/dev/null 2>&1
}

dictation "$(seg 00.000 01.500 'Hello there.')"
if [ "$(cat "$d/dry.out" 2>/dev/null)" = "Hello there." ]; then pass "dictation: the text is copied"
else fail "dictation: the text is copied: got '$(cat "$d/dry.out" 2>/dev/null)'"; fi
if grep -q 'notify: Copied | Hello there.' "$d/log"; then pass "dictation: the notice shows the text"
else fail "dictation: the notice shows the text"; fi
if compgen -G "$d/run.*" >/dev/null; then fail "dictation: the recording is deleted"
else pass "dictation: the recording is deleted"; fi
if [ -e "$d/state" ]; then fail "dictation: nothing is left recording"; else pass "dictation: nothing is left recording"; fi

dictation "$(seg 00.000 01.000 'Thank you.')"
if [ "$(wc -l < "$d/dry.out")" -eq 1 ] && grep -q 'heard nothing' "$d/log"; then
  pass "dictation: silence copies nothing"
else fail "dictation: silence copies nothing"; fi

# Real Whisper on a real voice
share="$HOME/.local/share/whisper-cpp/models"
if [ -s "$share/ggml-large-v3-turbo-q5_0.bin" ] && [ -s "$share/ggml-silero-v6.2.0.bin" ] && command -v whisper-cli >/dev/null; then
  got=$(XDG_RUNTIME_DIR="$tmp/run" nice -n 19 ./dictate file tests/jfk.wav 2>/dev/null)
  if printf '%s' "$got" | grep -qi "ask not what your country can do for you"; then pass "whisper: transcribes tests/jfk.wav"
  else fail "whisper: transcribes tests/jfk.wav: got '$got'"; fi
else
  skip "whisper: the models are not installed"
fi

if [ "$fails" -ne 0 ]; then echo "$fails failed"; exit 1; fi
echo "all passed"
