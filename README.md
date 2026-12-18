# Order application: Java order service + Python pricing service

One application in two languages, kept as a white-box tool-evaluation fixture (tool
triggering, synthetic data). The Java service checks orders out; the Python service
decides discount and tax.

## Architecture

```
Java 11 order service                       Python 3.12 pricing service
app.Main
  -> service.CheckoutService
       -> remote.PricingClient  --HTTP-->   pricing_service.server  (POST /quote)
                                              -> pricing_service.quote()
                                                   -> orderlab PricingRules, TaxTable
       -> service.PricingService.shippingCents
```

- Java calls Python over REST. The contract is [`contracts/pricing-quote.json`](contracts/pricing-quote.json).
- Python returns discount, net, tax and total. Java adds shipping to get the payable amount.
- The pricing service has no platinum tier, so Java quotes platinum customers as gold.
- If the service is down or rejects a request, Java reports it and still prints the local order summary.
- The service URL comes from `PRICING_SERVICE_URL` (default `http://127.0.0.1:8765`).

| Language | Build | Role | Folder | Tool folders |
|---|---|---|---|---|
| Java 11 | Maven, thin JAR | Order service (caller) | [`java/`](java/) | `Tool-Triggering-Synthetic-Data/java/` (19) |
| Python 3.12.11 | setuptools, pip | Pricing service (callee) | [`python/`](python/) | `Tool-Triggering-Synthetic-Data/python/` (29) |

Branch: `PY_V312_JV11` (Python 3.12, Java 11).

## Layout

```
Makefile                            one build and test entry point
dataset.json                        dataset for the whole application
contracts/                          REST contract between Java and Python
integration/                        tests that run Java against the live Python service
java/                               pom.xml, src/
python/                             pyproject.toml, requirements, packages/, services/, tests/, perf/
infra/                              Terraform, CloudFormation and Kubernetes fixtures
Tool-Triggering-Synthetic-Data/     java/<tool>/ and python/<tool>/
.github/workflows/ci.yml            builds and tests the whole application
```

## Build and test

Needs GNU make, JDK 11, Maven and CPython 3.12.11. Run from the repository root.

```
make build              # both languages
make test               # Java tests, Python tests, integration tests
make run-service        # terminal 1: Python pricing service
make run                # terminal 2: Java order checkout
```

Use `make PYTHON=/path/to/python3.12 build` if the interpreter has another name.

## Run tools

```
cd python && python "../Tool-Triggering-Synthetic-Data/python/tool_integration.py" --run
cd java   && bash "../Tool-Triggering-Synthetic-Data/java/pmd/run.sh"
```

## Details

- [`dataset.json`](dataset.json): the dataset for the whole application.
- Sub-datasets with per-language detail: [`java/dataset.json`](java/dataset.json), [`python/dataset.json`](python/dataset.json).
- Notes: [Java](java/README.md), [Python](python/README.md).

The dependency pins that look old are planted vulnerabilities. Do not upgrade them.

## Origin

Merged with history from `Benny-Testable/Java_Corpus_Tool_Triggering`
(`JV_V11_MAVEN_THINJAR_MONO`) and `Benny-Testable/python-corpus-testing-`
(`PY_V312_SETUPTOOLS_PIP_MICRO_130_METRICS`).

#dummy

#dummy

#dummy

#dummy

#dummy

#dummy

#dummy
