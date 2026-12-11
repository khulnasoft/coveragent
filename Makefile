# Makefile
DIFF_COVER_TEMPLATES=$(shell uv run python -c "import diff_cover, os; print(os.path.join(os.path.dirname(diff_cover.__file__), 'templates'))")
LITELLM_CONTAINERS=$(shell uv run python -c "import litellm, os; print(os.path.join(os.path.dirname(litellm.__file__), 'containers'))")
TOML_FILES=$(shell find src/coveragent/settings -name "*.toml" | sed 's/.*/-\-add-data "&:."/' | tr '\n' ' ')

DOCKER_IMAGE ?= khulnasoft/coveragent
DOCKER_TAG ?= latest

.PHONY: test build installer e2e-docker-build-push

# Run unit tests with Pytest
test:
	uv run pytest \
		-m "not e2e_docker" \
		--junitxml=testLog.xml \
		--cov=coveragent \
		--cov-config=pyproject.toml \
		--cov-report=xml:cobertura.xml \
		--cov-report=term \
		--cov-fail-under=65 \
		--log-cli-level=INFO

e2e-test:
	uv run pytest \
		-m "e2e_docker" \
		--capture=no \
		--junitxml=testLog_e2e.xml \
		--log-cli-level=INFO

# Use Python Black to format python files
format:
	black .

# Generate wheel file using UV build command
build:
	uv build

# Initial global pip packages needed for running PyInstaller
setup-installer:
	uv add --dev pyinstaller wandb tree_sitter diff-cover

# Build an executable using Pyinstaller
installer:
	uv run pyinstaller \
		--add-data "src/coveragent/version.txt:." \
		$(TOML_FILES) \
		--add-data "build_helpers/anthropic_tokenizer.json:litellm/litellm_core_utils/tokenizers" \
		--add-data "$(DIFF_COVER_TEMPLATES):diff_cover/templates" \
		--add-data "$(LITELLM_CONTAINERS):litellm/containers" \
		--hidden-import=tiktoken_ext.openai_public \
		--hidden-import=tiktoken_ext \
		--hidden-import=wandb \
		--hidden-import=tree_sitter \
		--collect-submodules litellm.rust_bridge.host \
		--onefile \
		--name coveragent \
		src/coveragent/main.py

# Build the coveragent installer Docker image (linux/amd64), run the
# installer inside it to produce dist/coveragent, and push to the registry.
# Override with: make e2e-docker-build-push DOCKER_IMAGE=org/name DOCKER_TAG=v1.0.0
e2e-docker-build-push:
	docker build --platform linux/amd64 -t $(DOCKER_IMAGE):$(DOCKER_TAG) -f Dockerfile .
	mkdir -p dist
	docker run --platform linux/amd64 --rm --volume "$(PWD)/dist:/app/dist" $(DOCKER_IMAGE):$(DOCKER_TAG)
	docker push $(DOCKER_IMAGE):$(DOCKER_TAG)

