# Order Platform — TypeScript + Java (TS22_JV11)

One application in two languages. The TypeScript services call the Java pricing engine over REST.

| Language | Directory | Build | Purpose |
|---|---|---|---|
| TypeScript (Node 22, esbuild, npm) | [`typescript/`](typescript/README.md) | `cd typescript && npm ci && npm run build` | Gateway, order service, pricing service |
| Java 11 (Maven, thin jar) | [`java/`](java/README.md) | `cd java && mvn -B verify` | Pricing engine, risk scoring |

## Architecture

```
client --POST /orders--> gateway-service --> order-service --> pricing-service   (TypeScript, :3000)
                                                                    |
                                                              POST /price (REST)
                                                                    v
                                          PricingEndpoint --> PricingService, DiscountPolicy, RiskScorer   (Java, :8080)
```

- **TypeScript calls Java.** [`java-pricing-client.ts`](typescript/packages/domain/src/platform/java-pricing-client.ts) calls
  [`PricingEndpoint.java`](java/src/main/java/com/pramora/testable/app/PricingEndpoint.java). Java never calls TypeScript.
- **Contract.** [`order.schema.json`](shared/schemas/order.schema.json) and
  [`pricing-response.schema.json`](shared/schemas/pricing-response.schema.json). TypeScript checks both messages at run time;
  Java validates the request, and a Java test pins the response fields to the schema.
- **Who computes what.** Java: discount, shipping, risk score. TypeScript: validation and tax by sales channel.
- **Tier mapping.** The Java engine has no bronze tier, so bronze orders are priced as STANDARD.
- **Failures.** An invalid order answers 422; an unreachable or broken Java reply answers 502.
- The older in-process `submit()` path, which prices with TypeScript rules, remains for the existing tests and tool fixtures.
  The running server does not use it.

## Build and test

Needs Node 22, JDK 11 or newer, Maven and make.

```bash
make build    # Java jar, then TypeScript
make test     # both test suites, then the TypeScript -> Java integration tests
make test-integration   # only the TypeScript -> Java integration tests (run make build first)
make lint     # ESLint, then Checkstyle, PMD and SpotBugs reports
make clean    # remove build output and reports
```

Run it (two terminals), or use `make docker`:

```bash
java -cp java/target/jv-025-1.0.0.jar com.pramora.testable.app.PricingEndpoint
cd typescript && npm start
```

```bash
curl -X POST localhost:3000/orders -d '{"id":"ORD-1","channel":"retail","tier":"gold","lines":[{"sku":"SKU-A","quantity":4,"unitPrice":25}]}'
```

## Planted test data

These files are deliberately flawed so the platform's tools have something to find. All secrets and student records are fake. Do not fix or deploy them.

| Area | Where |
|---|---|
| Performance anti-patterns | `typescript/packages/domain/src/perf/`, `java/src/main/java/com/pramora/testable/perf/` |
| Fake secrets | `security-fixtures/` (`.secrets.baseline` approves only some) |
| Insecure infrastructure | `infra/security-fixtures/` |
| Student PII and logging | `typescript/compliance-fixtures/`, `java/compliance-fixtures/` |

The expected findings are listed under `expectedFindings` in [`dataset.json`](dataset.json).

## Project layout

```
typescript/              TypeScript services and domain (npm workspaces)
java/                    Java pricing engine (Maven)
shared/schemas/          the REST contract
dataset.json             covers both languages; typescript/ and java/ hold sub-datasets
Makefile                 build and test entry point
.github/workflows/       ci.yml builds, tests and runs the tool triggers
infra/, docs/            IaC test data, documentation
security-fixtures/       planted fake secrets for the secret scanners
```

Both git histories (TypeScript from `TS_V22_ESBUILD_BUN_MICRO` and Java
from `JV_V11_MAVEN_THINJAR_MONO_2`) are preserved.

#dummy

#dummy

#dummy

#dummy

#dummy
