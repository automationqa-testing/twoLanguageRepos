# GraniteMill + orderlab: one application, JavaScript calling Python

One project, not two side by side. The **Node** application (`javascript/`) prices garden-plot
rentals by calling a **Python** HTTP gateway (`python/`). There is one root build and test entry
point, one `dataset.json`, one CI workflow, and integration tests that exercise the real call.

## Architecture

```
  javascript/  (Node 20, npm)                         python/  (CPython 3.12, pip)
 ┌──────────────────────────────────┐   HTTP/JSON   ┌────────────────────────────────────────┐
 │ createApp({ pricing })           │  ───────────▶ │ serve.py → gateway_service.server      │
 │   src/pricing-client.js          │  POST /orders │   POST /orders → gateway_service.handle│
 │   src/service.js (plot records)  │  POST /quote  │   POST /quote  → pricing_service.quote │
 │   scripts/price-rentals.js (CLI) │  GET  /health │   GET  /health                         │
 └──────────────────────────────────┘               │ contracts (order book envelope v1.0)   │
                                                    │ orderlab (pricing rules, tax, orders)  │
                                                    └────────────────────────────────────────┘
```

- **Who calls whom:** JavaScript → Python only. A plot rental becomes one order (the plot is the
  SKU, the rented months are the quantity); the Python side applies tier, volume and promo
  discounts and tax and returns the total.
- **Contract:** the order book envelope, version `1.0`, defined in `python/packages/contracts`.
  The JavaScript client builds it; the Python gateway validates it and answers `422` with the
  problems if it is malformed.
- **Transport:** REST over HTTP with JSON bodies. The server uses only the Python standard
  library and the client only Node's built-in `http`, so no dependency or planted pin changed.

| Route | Calls | Purpose |
|---|---|---|
| `GET /health` | `gateway_service.health`, `pricing_service.health` | liveness and service names |
| `POST /orders` | `gateway_service.handle` | price an order book envelope |
| `POST /quote` | `pricing_service.quote` | one quote: discount, net, tax, total |

## Build and test

From the repository root:

```
make -C integration install            # npm ci in javascript/; pip install the pinned sets, then pip install -e python
make -C integration build              # vite build (javascript/) + byte-compile every Python package and service
make -C integration test               # JavaScript suite + Python suite + integration tests
make -C integration test-integration   # only the JavaScript -> Python round trip
make -C integration serve              # start the Python gateway on :8081
make -C integration check              # cross-file consistency audit for both tool-trigger folders
```

`PYTHON=python3.12 make -C integration test` selects the interpreter (the Python project pins CPython 3.12.11).
Try it by hand: `make -C integration serve` in one terminal, then `node javascript/scripts/price-rentals.js`.

### Integration tests

`integration/js-calls-python.test.js` starts `python/serve.py` as a child process on a free port
and drives it through the real JavaScript client: health, a quote priced by the Python rules, a
rental batch priced by the Python order pipeline, and the two rejection paths (a line the domain
cannot accept, a quote with missing fields). Nothing is stubbed. Contract-level tests sit beside
each language: `javascript/tests/pricing-client.test.js` and `python/tests/test_http_gateway.py`.

## Layout

```
.
├── README.md, dataset.json     the application's README and dataset
├── integration/                Makefile (build / test / serve / check) and the JavaScript -> Python integration tests
├── .github/                    ci.yml (one workflow), dependabot.yml
├── LICENSE, .gitignore, .editorconfig, renovate.json
├── javascript/                 Node project: src/, tests/, scripts/, package.json, infra/
│   └── Tool-Triggering-Synthetic-Data/    its tool triggers
└── python/                     Python project: packages/, services/, tests/, serve.py, infra/
    └── Tool-Triggering-Synthetic-Data/    its tool triggers
```

Each language keeps its own folder, manifest and tool triggers; the planted fixtures and version
pins are unchanged.

## dataset.json

- **`dataset.json` (root)** describes the whole application: both languages, the integration
  contract, the routes, and the root entry points.
- **`python/dataset.json`** and **`javascript/dataset.json`** are marked
  `"role": "sub-dataset"`. They hold each language's tool-trigger map (planted pins, expected
  tool results) and are read by that language's `full_check` and `tool_integration` scripts.

The platform's analysis does not read any of them.

## CI

`.github/workflows/ci.yml` is the only workflow. Jobs: `python` (suite and tool triggers),
`javascript` (suite and tool triggers), `integration` (`make -C integration build`, then the JavaScript →
Python tests; runs after the other two), and, on a weekly schedule only, `secret-scan` and
`dependency-audit`.

## Known limits

- The call goes one way, JavaScript → Python. The Python services do not call back.
- Adding the gateway, client and tests added files to both languages, so size-based metrics differ
  slightly from the standalone branches.
- `Tool-Triggering-Synthetic-Data` replaces the earlier folder name that contained spaces and
  parentheses.

#dummy

#dummy

#dummy

#dummy

#dummy

#dummy

<!-- dummy commit 2026-12-15 to re-run the scan -->

#dummy
