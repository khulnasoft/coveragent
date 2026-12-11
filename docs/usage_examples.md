# Usage Examples
These working examples attempt to add more tests for the code written in this repository. In or order to properly run these examples you will need to set up your development environment by running `uv sync --dev`. See the main README (development section) for more details.

## Example 1: Running a folder, and targeting a specific file inside it
With this example, we run the `tests/test_ai_caller.py` file on the entire `coveragent` folder.
However, in post-processing we will only extract at the coverage of the `AICaller.py` file, so effectively we are targeting only that file.

1) Install coveragent on your existing project venv: `pip install git+https://github.com/khulnasoft/coveragent.git`
2) If your project doesn't have a `pyproject.toml` file, create one with:
```
[project]
name = "coveragent"
version = "0.0.0" # Placeholder
description = "CoverAgent Tool"
requires-python = ">=3.9"
```
3) Create a branch in your repo (we want to extend the tests on a dedicated branch)
4) cd to your repo root
5) Run the following command:
```shell
export AWS_ACCESS_KEY_ID=...
export AWS_SECRET_ACCESS_KEY=...
export AWS_REGION_NAME=...

coveragent-full-repo \
  --project-language="python" \
  --project-root="<path_to_your_repo>" \
  --code-coverage-report-path="<path_to_your_repo>/coverage.xml" \
  --test-command="coverage run -m pytest <relative_path_to_unittest_folder> --cov=<path_to_your_repo> --cov-report=xml --cov-report=term" \
  --model=bedrock/anthropic.claude-3-5-sonnet-20241022-v2:0
```

## Example 2: Running only on a specific module

With this example, we run the `tests/test_ai_caller.py` file only on the `AICaller` module, using a more elaborate test command:
```shell
coveragent \
--model="gpt-4o" \
--source-file-path "src/coveragent/ai_caller.py" \
--test-file-path "tests/test_ai_caller.py" \
--code-coverage-report-path "tests/coverage_prompt_builder.xml" \
--test-command "uv run pytest --cov=coveragent.ai_caller --cov-report=xml:tests/coverage_prompt_builder.xml --cov-report=term tests/test_ai_caller.py --timeout=10" \
--coverage-type "cobertura" \
--desired-coverage 90 \
--max-iterations 5 \
--suppress-log-files
```

## Example 3: Utilizing additional instructions
For complicated test files with multiple classes, it will not be clear for the AI model which class to focus on.

We can use the `--additional-instructions` flag to provide instructions to the model, so it can focus on the specific class we are interested in.

For example, the file [`tests/test_unit_test_generator.py`](../tests/test_unit_test_generator.py) has two test classes - `TestUnitTestGenerator` and `TestExtractErrorMessage`.
We can use the `--additional-instructions` flag to instruct the model to focus on the `TestUnitTestGenerator` class.

```shell
coveragent \
--model="gpt-4o" \
--source-file-path "src/coveragent/unit_test_generator.py" \
--test-file-path "tests/test_unit_test_generator.py" \
--code-coverage-report-path "coverage.xml" \
--test-command "uv run pytest tests/test_unit_test_generator.py --cov=coveragent --cov-report=xml --cov-report=term --log-cli-level=INFO --timeout=5" \
--coverage-type "cobertura" \
--desired-coverage 90 \
--max-iterations 5 \
--suppress-log-files \
--additional-instructions="add tests to the class 'TestUnitTestGenerator'"
```

## Example 4: Adding extra context files
In some cases, the AI model may require additional context to understand the code better, in addition to the source and test file.
You can utilize the `--included-files` flag to provide additional context files to the model.

```shell
coveragent \
--model="gpt-4o" \
--source-file-path "src/coveragent/main.py" \
--test-file-path "tests/test_main.py" \
--included-files "src/coveragent/coveragent.py" \
--code-coverage-report-path "coverage.xml" \
--test-command "uv run pytest tests/test_main.py --cov=coveragent --cov-report=xml --cov-report=term --log-cli-level=INFO --timeout=10" \
--coverage-type "cobertura" \
--desired-coverage 96 \
--max-iterations  8 \
--suppress-log-files
```

