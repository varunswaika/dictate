# Status

Status: complete, as of 27 November 2026. Public on GitHub since 27 November 2026.

- It does what it set out to do: hold a key, speak, and the text is on the clipboard, with no audio leaving the computer.
- Tested: `make test` checks the filter, runs a whole dictation with a stand-in for whisper-cli, and transcribes a real clip when the models are installed. CI runs `make check`, `make lint` and `make test`.
- Fixed on 27 November 2026: the filter folded a sentence said three times on purpose ("Yes, we can." three times) into one, because the check for unpunctuated loops also matched across full stops. The clause check now covers looped runs of up to 8 clauses (it stopped at 4), which the old check had caught by accident.

Further work is optional. A change that breaks a test is a bug.
