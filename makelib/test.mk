.PHONY: test test.node

test: test.node

test.node: node_modules/.package-lock.json
	npm run test
