.PHONY: build serve clean

PORT ?= 8000
PYTHON ?= python3

build:
	@bash ./scripts/build-site.sh

serve: build
	@echo "Preview available at http://127.0.0.1:$(PORT) (press Ctrl+C to stop)"
	@$(PYTHON) -m http.server "$(PORT)" --bind 127.0.0.1 --directory site

clean:
	@rm -rf site
