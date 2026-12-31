# Dopplu | Commerce & Product Analytics

**Decision brief** · Should a personalized collectible business roll out checkout variant B?

**Recommendation:** keep A while planning a larger test. In this simulated sample, B produced 16 additional checkout starts but only two additional buyers. Inspect the payment step before investing in a rollout. Shipping costs and failed payments are hypotheses that would require new event data.

| First-visit metric | A | B |
|---|---:|---:|
| Visitors | 500 | 500 |
| Product previews | 201 | 199 |
| Checkout starts | 67 | 83 |
| Buyers | 24 | 26 |
| Purchase conversion | 4.80% | 5.20% |

B minus A was **+0.40 percentage points**. The 95% Newcombe interval spans **−2.37 to +3.18 points** (two-sided pooled proportions test, p = 0.772). The simulation fixes outcomes before assigning variant labels. This is a demonstration of decision analysis using synthetic data.

## Dashboard preview

![Power BI executive overview of simulated Dopplu orders](powerbi/executive-overview.jpg)

<details>
<summary>Product Analytics and Experimentation</summary>

![Visitor funnel and repeat purchase cohorts](powerbi/product-analytics.jpg)

![Checkout conversion comparison and confidence interval](powerbi/experimentation.jpg)

</details>

## Sales and repeat purchases

Across 60 simulated orders, customers purchased 66 figures for $7,194, averaging $119.90 per order. Classic 10 cm contributed $4,356 and Plus 12 cm contributed $2,838. November is partial through November 12, 2026.

The funnel counts each visitor once. The sales view includes repeat orders. Of 23 first-time buyers in September, five ordered again in October (21.74%). October and November cohorts have incomplete follow-up and their month-one rates remain blank.

## Reproduce the results locally

From the repository root, with Python 3 installed:

```sh
python3 verificar.py
python3 decision.py
```

The first command loads the three bundled CSVs into an in-memory SQLite database, adapts the BigQuery date expressions and exercises the dbt model logic. The second independently reconciles revenue and computes the experiment interval from visitor records using the Python standard library. To regenerate the two synthetic event and identity files from the fixed orders input, run `python3 simular.py`.

## Run in BigQuery

Use an authenticated Google Cloud project with BigQuery enabled, permissions to create datasets and run jobs, and the bq CLI. The loader creates two new US datasets. Run once in a fresh project, from the repository root:

```sh
export DOPPLU_PROJECT="your-project-id"
bash cargar.sh
cd dbt_project
python3 -m venv .venv
. .venv/bin/activate
python3 -m pip install -r requirements.txt
dbt build --profiles-dir .
```

Enter `CREAR` at the loader prompt. The OAuth profile uses Google application-default credentials. The four views expose order history, first-visit progression, monthly repeat purchases and variant totals. Five SQL checks and five column tests cover the models. See [source and model definitions](dbt_project/models/sources.yml).

## Reporting workflow

CSV inputs → BigQuery raw tables → dbt SQL views → CSV exports and Excel workbook → Power BI semantic model. The dashboard uses an imported snapshot. [Export SQL](sql/04_exportar.sql) · [Reference DAX measures](powerbi/reference-measures.dax).

The hosted report requires Power BI access. The source data and local analysis above can be reviewed independently.

- [Executive Overview](https://app.powerbi.com/groups/me/reports/5cc7ba4a-0a7e-4828-8fd4-89ab09d04d40/98dde14568b17c809c85) — sales, order value and mix.
- [Product Analytics](https://app.powerbi.com/groups/me/reports/5cc7ba4a-0a7e-4828-8fd4-89ab09d04d40/710ebc9f8778e7352462) — visitor funnel and repeat cohorts.
- [Experimentation](https://app.powerbi.com/groups/me/reports/5cc7ba4a-0a7e-4828-8fd4-89ab09d04d40/e153dbaf5019b39297d0) — variant results and decision.

Prepared by Jeffren Merino. All records are synthetic.
