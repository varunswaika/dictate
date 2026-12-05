.PHONY: test check lint

# The filter and a whole dictation; needs ffmpeg.
test:
	tests/run.sh

check:
	bash -n dictate tests/run.sh
	tests/run.sh

lint:
	shellcheck dictate tests/run.sh
