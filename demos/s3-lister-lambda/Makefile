watch:
	cargo lambda watch

invoke:
	cargo lambda invoke --data-ascii '{"command": "list"}'

lint:
	cargo fmt --check
	cargo clippy -- -D warnings

build:
	cargo lambda build --release --arm64

deploy:
	cargo lambda deploy
