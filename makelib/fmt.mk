.PHONY: fmt shfmt black prettier

fmt: shfmt black prettier

shfmt: $(BIN)
	git ls-files --deduplicate -z -- '*.*sh' | xargs -r -0 -- '$</shfmt' --write --simplify --binary-next-line --space-redirects --indent 2 --

black: $(BIN)
	'$</isort' --profile=black --gitignore -- .
	'$</black' --extend-exclude template -- .

prettier: node_modules/.package-lock.json
	./node_modules/.bin/prettier --cache --write -- .
