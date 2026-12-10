# One entry point for the whole app: C# OrderKit (csharp/) calls the Python pricing-service (python/).
PYTHON ?= python3
VENV   := python/.venv
ifeq ($(OS),Windows_NT)
  VPY := $(VENV)/Scripts/python
  PYTHON := python
else
  VPY := $(VENV)/bin/python
endif

.PHONY: build build-python build-csharp test test-python test-csharp serve-pricing clean

build: build-python build-csharp

build-python:
	$(PYTHON) -m venv $(VENV)
	$(VPY) -m pip install -r python/requirements-runtime.txt -r python/requirements-dev.txt
	cd python && ../$(VPY) -m pip install -e .

build-csharp:
	cd csharp && dotnet restore OrderKit.sln && dotnet build OrderKit.sln -c Release --no-restore

# test-csharp includes the C# -> Python integration tests; they start the Python service from the venv.
test: test-python test-csharp

test-python:
	cd python && ../$(VPY) -m pytest

test-csharp:
	cd csharp && PYTHON=$(CURDIR)/$(VPY) REQUIRE_PYTHON=1 dotnet test OrderKit.sln -c Release --no-build

serve-pricing:
	$(VPY) python/serve_pricing.py 8081

clean:
	rm -rf $(VENV) csharp/**/bin csharp/**/obj
