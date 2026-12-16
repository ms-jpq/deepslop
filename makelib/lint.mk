.PHONY: lint mypy shellcheck tsc

lint: mypy shellcheck tsc

mypy: $(BIN)
	git ls-files --deduplicate -z -- '*.py' | xargs -0 -- '$</mypy' --

shellcheck: $(BIN)
	git ls-files --deduplicate -z -- '*.*sh' | xargs -0 -- '$</shellcheck' --

tsc: node_modules/.package-lock.json
	./node_modules/.bin/tsc --noEmit
