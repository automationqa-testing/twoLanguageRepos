# Combinationlanguage_corpus_tool

Polyglot monorepo combining the Python (PY-146 / 3.12) and TypeScript (TS-152 / Node 22) corpus branches.

## Layout

| Path | Purpose |
|------|---------|
| `apps/python/` | Python workspace (domain, services, tests, setuptools/pip) |
| `apps/typescript/` | TypeScript workspace (domain, services, tests, Bun/npm workspaces) |
| `Tool-Triggering-Synthetic-Data/` | Shared synthetic tool-triggering runners and manifests |
| `infra/` | Cloud/Kubernetes/Terraform templates |
| `.github/workflows/` | `ci.yml` (unified Python + TypeScript + integration) |
| `dataset.json` | Combined corpus metadata (`python` + `typescript` keys) |
| `Makefile` | `make build`, `make test` |
| `docs/` | Monorepo, build/test, CI, and compliance guides ([index](docs/README.md)) |

## Python app

```bash
cd apps/python
python -m venv .venv
.venv/Scripts/python -m pip install -r requirements-runtime.txt -r requirements-dev.txt
.venv/Scripts/python -m pip install -e .
.venv/Scripts/python -m pytest -q
```

## TypeScript app

Package manager: **Bun 1.3.13** (see `apps/typescript/PACKAGE-MANAGER.md`).

```bash
cd apps/typescript
bun install --frozen-lockfile
bun test
```

## Python ↔ TypeScript service integration

Python microservices remain the **source of business logic** (`apps/python/services/*`). TypeScript deployable services under `apps/typescript/services/*` are an **HTTP integration layer** that calls Python REST adapters.

Start the Python HTTP adapters (stdlib, default ports `18080–18082`):

```bash
python apps/python/services/run_python_services.py
```

Configure TypeScript (optional env overrides):

| Variable | Default |
|----------|---------|
| `ORDERLAB_PYTHON_GATEWAY_URL` | `http://127.0.0.1:18080` |
| `ORDERLAB_PYTHON_ORDER_URL` | `http://127.0.0.1:18081` |
| `ORDERLAB_PYTHON_PRICING_URL` | `http://127.0.0.1:18082` |

REST surface (maps to existing Python functions):

| Service | Method | Path | Python handler |
|---------|--------|------|----------------|
| gateway | `POST` | `/v1/order-books` | `gateway_service.handle` |
| gateway | `GET` | `/health` | `gateway_service.health` |
| order | `POST` | `/v1/orders/price-batch` | `order_service.price_batch` |
| order | `GET` | `/health` | `order_service.health` |
| pricing | `POST` | `/v1/quotes` | `pricing_service.quote` |
| pricing | `GET` | `/health` | `pricing_service.health` |

TypeScript `@orderkit/domain` is unchanged and still tested on its own; service packages use `@orderkit/clients`.

## Root commands

```bash
make build    # Python venv + pip, Bun install, tsc emit
make test     # Python HTTP adapters + pytest + mocha (integration on by default)
```

Set `ORDERLAB_SKIP_PYTHON_INTEGRATION=1` to skip live TS→Python tests. Legacy opt-in `ORDERLAB_RUN_PYTHON_INTEGRATION=1` still forces them on when skip is set.

## Domain packages

TypeScript `@orderkit/domain` is documented in [`apps/typescript/packages/domain/README.md`](apps/typescript/packages/domain/README.md). Runtime pricing uses Python; TS domain remains the Node tool corpus.
#dummy

#dummy

#dummy
