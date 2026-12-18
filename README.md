# Multi_Language

A **unified** Python + C++ + C monorepo: the **OrderLab** Python corpus calls cJSON through a **C++ bridge** (`integration/cpp/`) and **ctypes** (`integration/multilang_cjson/`), with sources from `cjson-ccpp-golden/`.

## Architecture

```
Multi_Language/
├── CMakeLists.txt              # Builds libcjson + libmultilang_cjson_cpp
├── integration/cpp/            # C++ wrapper with C ABI (cjson_cpp_bridge.cpp)
├── integration/multilang_cjson # ctypes bridge (parse_json_object, parse_json_text)
├── python-corpus/              # OrderLab Python corpus (unchanged layout)
│   └── packages/domain/src/orderlab/platform/cjson_native.py  # uses ctypes bridge
├── cjson-ccpp-golden/          # Upstream cJSON sources, CMake tests, fixtures
├── scripts/build_native.*      # Root native build
└── .github/workflows/ci.yml    # GitHub Actions (build + integration + corpus tests)
```

**Integration path:** Python → `multilang_cjson.bridge` → `ctypes` → **`libmultilang_cjson_cpp`** (C++) → **cJSON** (C).

See [MERGE_REPORT.md](./MERGE_REPORT.md) for merge provenance and duplicate analysis. Branch answer key: root [`dataset.json`](./dataset.json) (Python + C/C++).

## Prerequisites

- **Python** 3.12+
- **CMake** 3.16+
- **C compiler** (GCC, Clang, or MSVC)
- On Linux CI: `cmake`, `gcc`

## Build (root)

### Linux / macOS

```bash
./scripts/build_native.sh
# -> cmake-out/lib/libcjson.so and cmake-out/lib/libmultilang_cjson_cpp.so
```

### Windows (PowerShell)

```powershell
.\scripts\build_native.ps1
# -> cmake-out\lib\cjson.dll and multilang_cjson_cpp.dll (both targets built)
```

Alternatively:

```bash
cmake -S . -B cmake-out -DCMAKE_BUILD_TYPE=Release
cmake --build cmake-out --target cjson multilang_cjson_cpp
```

## Install Python packages (corpus + integration)

```bash
python -m pip install -e ".[dev]"
python -m pip install -r python-corpus/requirements-dev.txt
```

## Run tests (from repository root)

```bash
# Integration + OrderLab cJSON hook tests (requires libcjson)
python -m pytest integration/tests python-corpus/tests/test_cjson_native_integration.py

# Full Python corpus test suite
python -m pytest python-corpus/tests

# Upstream cJSON C tests (under cjson-ccpp-golden)
make test-cjson-upstream
```

Or use the Makefile:

```bash
make native      # build libcjson
make test        # build + pytest (all configured paths in pyproject.toml)
```

## Example: Python calling C

```python
from multilang_cjson.bridge import parse_json_object

data = parse_json_object('{"standard": 0.0, "gold": 0.1}')
print(data["gold"])  # 0.1  (parsed by cJSON in C)
```

OrderLab entry point:

```python
from orderlab.platform.cjson_native import load_tier_discounts

tiers = load_tier_discounts('{"standard": 0.0, "gold": 0.1}')
```

## Components

| Path | Role |
|------|------|
| `python-corpus/` | [python-corpus-testing-](https://github.com/Nandhini-Testable/python-corpus-testing-) @ `PY_V312_SETUPTOOLS_PIP_MICRO_130_METRICS` |
| `cjson-ccpp-golden/` | [cjson-ccpp-golden](https://github.com/Prathikshatestable/cjson-ccpp-golden) @ `master` |
| `integration/` | ctypes bindings and cross-language tests |

## CI/CD (GitHub Actions)

**`.github/workflows/ci.yml`** on branch **`PY_C_CPP`**: builds native libraries into `cmake-out/`, runs integration tests (including Python → C++ → C), Python corpus tests, and upstream cJSON `ctest`.

## Default branch

**`PY_C_CPP`** only (legacy `Python_C/CPP` slash branch removed for URL and clone-by-branch compatibility).
#dummy
