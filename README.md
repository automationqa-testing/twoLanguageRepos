# OrderKit: TypeScript client + C# (ASP.NET Core 8) pricing API
#for dummy commit
One project, two languages. The TypeScript side calls the C# API over REST in real code
(`typescript/services/gateway-service/src/pricing-client.ts`), not only in tests.

```
 TypeScript (Node 22)                         C# (.NET 8, ASP.NET Core)
 typescript/services/gateway-service   HTTP   csharp/src/Api/Program.cs
   PricingClient  ----------------------JSON-->  GET  /health
                                                 POST /quote        -> PricingService.PriceCents
                                                 POST /quote/batch
```

## Who calls whom
Direction is TypeScript -> C# only. Transport is HTTP/JSON. `400` = body is not JSON;
`422` = valid JSON, invalid content, body `{ error, problems: [...] }`.

## Commands (root `GNUmakefile`)
| Command | What it does |
|---|---|
| `make install` | `bun install --frozen-lockfile` (typescript) + `dotnet restore` (csharp) |
| `make build` | builds the C# solution and type-checks/emits the TypeScript |
| `make test` | TypeScript suite + C# suite + the TS -> C# integration tests |
| `make test-integration` | starts the real API as a child process and drives it with the real client |
| `make serve` | runs the API on `PORT` (default 8081) |
| `make check` | verifies the TypeScript tool wiring (`tool_integration.ts --verify`) |

## Tests
- `integration/ts-to-csharp.test.ts`: no stubs. Health, a computed quote, a batch, a domain rejection (422), missing fields (422), non-JSON (400).
- `typescript/tests/pricing-client.spec.ts`: client contract against an in-process stub.
- `csharp/tests/OrderKit.Tests`: the C# suite (243 tests).

## Layout
```
GNUmakefile  README.md  dataset.json  integration/  .github/workflows/ci.yml
typescript/   package.json, services/, packages/, Tool-Triggering-Synthetic-Data/
csharp/       OrderKit.sln, src/ (Api/, Domain/, Services/ ...), tests/, Tool-Triggering-Synthetic-Data/
```

## Datasets
`dataset.json` (root) describes the whole app. `typescript/dataset.json` and `csharp/dataset.json`
are sub-datasets read by the tool scripts. The platform's analysis does not read `dataset.json`.

## CI
One workflow, `.github/workflows/ci.yml`: `integration`, `typescript`, `csharp`, plus weekly `secret-scan` and `dependency-audit`.

## Known limits
- `full_check.ts` is not run: it expects the standalone layout (CI file and `.git` inside `typescript/`).
- One-way calls (TypeScript -> C#).
- `csharp/src/OrderKit.csproj` became an executable (`OutputType Exe` + ASP.NET Core framework reference) to host the API; the API code is new files in `csharp/src/Api/`. Existing code, pins and fixtures are unchanged.
- `TS22` is read as Node 22 (TypeScript branch `TS_V22_ESBUILD_BUN_MICRO`); C# is `CS_VNET8_SDKMSBUILD_CPM_MICRO_130_METRICS`.
- All data is fake.
