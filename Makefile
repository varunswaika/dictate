.PHONY: check lint

check:
	bash -n dictate

lint:
	shellcheck dictate
