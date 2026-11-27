.PHONY: check lint test

check:
	bash -n dictate tests/run.sh

lint:
	shellcheck dictate tests/run.sh

test:
	tests/run.sh
