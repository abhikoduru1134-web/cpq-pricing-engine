# CPQ Pricing Engine (Apex Calculator)

![Salesforce DX](https://img.shields.io/badge/Salesforce%20DX-00A1E0?logo=salesforce&logoColor=white) ![Apex](https://img.shields.io/badge/Apex-0176D3) ![CPQ](https://img.shields.io/badge/CPQ-0176D3) ![Tests: 1 class, 3 methods](https://img.shields.io/badge/tests-1%20class%20%7C%203%20methods-success)

[![Deploy to Salesforce](https://raw.githubusercontent.com/afawcett/githubsfdeploy/master/deploy.png)](https://githubsfdeploy.herokuapp.com/?owner=abhikoduru1134-web&repo=cpq-pricing-engine)

Apex pricing calculator: **sites × visits × duration → quote lines**, with tests and sample data. It turns spreadsheet proposal math into configurable, testable Apex. Rates in the samples are examples — plug in your own rate card.

## Problem
Proposal pricing lived in Excel: inconsistent formulas, no audit trail, slow quote prep. The fix is a single Apex calculator with explicit inputs (site count, visits per site, duration), transparent line generation, and unit tests — so Business Development and Operations price the same way every time.

## Architecture
- **PricingCalculator** — pure, stateless math. Inputs: `siteCount`, `visitsPerSite`, `durationMonths`, plus rate card (example defaults, overridable). Outputs: `LineDTO` list (description, quantity, unit price, total) + grand total. No SOQL/DML — trivially testable.
- **QuoteLineWriter** — persists DTOs as standard `QuoteLineItem` records (deployable without the CPQ managed package). In a CPQ org, map the same DTOs to `SBQQ__QuoteLine__c` fields instead — the calculator does not change.
- **Sample data** (`samples/sample-input.json`) — example inputs/outputs for demos and test fixtures.

```
force-app/main/default/classes/
  PricingCalculator.cls        Pure pricing logic + DTOs
  QuoteLineWriter.cls          DTO -> QuoteLineItem persistence
  PricingCalculatorTest.cls    Math, edge cases, writer coverage
samples/sample-input.json      Example input/output
```

```mermaid
flowchart TD
    A[Sites, visits, duration] --> B[PricingCalculator]
    B --> C[LineDTO list and grand total]
    C --> D[QuoteLineWriter]
    D --> E[QuoteLineItem records]
    E --> F[Quote for review]
```

## Decisions
- **Pure calculator, separate writer:** pricing rules change often; persistence rarely does. Keeping math SOQL-free makes regression tests fast and safe.
- **Rate card as input, not constants buried in code:** production rates belong in Custom Metadata / CPQ price rules. Example defaults here exist only so tests/demos run standalone.
- **Standard QuoteLineItem for portability:** the pattern (calculate → line DTOs → write lines → generate proposal) transfers directly to CPQ `SBQQ__QuoteLine__c` without rewriting logic.
- **Validate inputs, fail loudly:** zero/negative sites, visits, or duration throw `PricingException` instead of silently producing $0 quotes.

## How to deploy
```bash
sf project deploy start --source-dir force-app --target-org <your-sandbox>
# Requires: Quote + Product2/PricebookEntry test data for QuoteLineWriter tests (created in test setup).
```

## Test notes
```bash
sf apex run test --target-org <your-sandbox> --code-coverage --result-format human
```
Coverage: happy-path math (hand-verified totals), zero/negative validation, large-input bulk sanity, writer line count/totals. Hand-check: setup 10 × $500 + visits 10 × 6 × $250 + site-months 10 × 12 × $1,000 = $5,000 + $15,000 + $120,000 = **$140,000** (example rates).

## Excel-to-CPQ migration notes
1. Inventory spreadsheet formulas; separate *inputs* (sites/visits/duration) from *rates* from *math*.
2. Move rates to Custom Metadata (versioned, admin-editable); move math to Apex (tested); keep Excel only as an import template if users insist.
3. Parallel-run one proposal cycle: Excel total vs Apex total must match to the cent before cutover; log variances as defects, not "rounding."
4. Train proposal managers on the Quote metrics view (see `lwc-components/quoteMetrics`) so validation happens before approval, not after.

