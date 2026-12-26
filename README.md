# Toy Store analytics: from raw CSV to a verified dashboard and an automated weekly report

An end-to-end analytics project on an online toy store (three years of web sessions, orders and refunds). It goes from raw CSV files to a SQL Server model, an independently validated KPI layer, an interactive Excel dashboard, an AI-assisted Q&A agent, and an n8n workflow that sends a weekly report written by an LLM but checked by a validator.

**What makes it different:** every number was computed twice by two independent routes (SQL and Python on the raw files), and every AI output was checked against those numbers. Errors found, in the data and in the AI's answers, are documented rather than hidden.

**Author:** Samyar · [LinkedIn](https://www.linkedin.com/in/samyar-mosayebi)

![Excel dashboard](docs/excel_dashboard.webp)

## Business questions
1. **Traffic and demand:** how do sessions and orders change over time? Is there seasonality?
2. **Conversion:** what is the session-to-order conversion rate, how does it change, and where in the purchase funnel is the biggest drop?
3. **Channels:** which acquisition channels bring traffic, convert, and generate revenue?
4. **Economic value:** how do average order value (AOV) and revenue per session (RPS) evolve?
5. **Products and refunds:** how do products sell and how often are they refunded?

## Data
- Educational dataset in the style of Maven Analytics' *Fuzzy Factory* (the data dictionary carries that name), obtained from the Dadehkar Telegram channel (https://t.me/Dadehkar/92), where it is one of three datasets (Toy Store E-Commerce, Bank Customer Churn, LEGO Sets); this project uses the Toy Store one. It looks synthetic (for example, no customer ever waits more than about 107 days between two orders), so the conclusions are **illustrative, not about a real business**. No license is stated at the source, so the raw data is not included in this repository.
- 2012-03-19 to 2015-03-19. 472,871 sessions, 1,188,124 page views, 32,313 orders, 40,025 order items, 1,731 refund rows (1,723 refunded orders), 4 products.
- Totals: gross revenue $1,938,509.75, COGS $722,370.25, gross profit $1,216,139.50 (62.7%), conversion rate 6.83%, AOV $59.99, order return rate 5.33%.
- There is **no marketing cost data** and **no product category**: the project does not compute CAC or ROI.

## Architecture
```
CSV files -> SQL Server (BULK INSERT) -> Python: validation + derived columns (channel, funnel)
          -> SQL views (session facts, weekly KPIs, weekly mart)
          -> independent Python recomputation from the raw CSVs (compare every week)
          -> Excel dashboard (filters + alerts)   -> n8n weekly report (LLM writes, validator checks)
          -> nao (open-source analytics agent): tested against the verified numbers
```

| Tool | Role |
|---|---|
| SQL Server | Import, data model, KPI views, analysis queries |
| Python (pandas, SQLAlchemy, matplotlib) | Data validation, derived columns, independent validation, charts |
| Excel | Interactive dashboard (Power BI was out of scope) |
| n8n + OpenRouter LLM | Automated weekly report |
| nao | Natural-language Q&A and "Story" reports, evaluated against ground truth |

## Repository structure
```
sql/       Project2.sql
python/    Project2.py
excel/     ToyStore_Dashboard.xlsx
charts/    6 PNG charts
nao/       RULES.md, tests/ (12 ground-truth tests), nao_config_template.yaml (no secrets)
n8n/       workflow JSON (credentials removed) and screenshots
docs/      nao evaluation reports, n8n specification
```

## Methodology (decisions worth knowing)
- **Week:** Monday-start week of the *session* date. The last, partial week (starting 2015-03-16) is excluded from trends.
- **KPIs:** conversion rate = sessions with at least one order / sessions; AOV = gross revenue / orders; RPS = gross revenue / sessions; return rate = orders with at least one refund / orders; gross profit = gross revenue - COGS (before refunds and marketing cost).
- **Ratios are ratios of sums, never averages of ratios.** The average of 157 weekly conversion rates is 6.21%; the true rate is 6.83%. For the same reason the Excel mart stores only additive columns.
- **Refunds are summed per order before joining.** 8 orders have more than one refund row; a direct join would have double-counted $763.84 of revenue.
- **Channels** are derived from `UTMSource`, `UTMCampaign` and `HTTPReferer`: no campaign and no referer = direct; no campaign but a referer = organic_search; campaign nonbrand = paid_nonbrand; campaign brand = paid_brand; source socialbook = paid_social. Every session matches exactly one rule. Paid search in the brief = paid_brand + paid_nonbrand.
- **Funnel:** 16 page URLs mapped to 7 steps (landing, products, product page, cart, shipping, billing, order placed).
- **Refund maturity:** about 90% of refunds arrive within 14 days of the order, so return rates of the latest two weeks are understated. Return-rate numbers use mature weeks only.

## Data quality and cleaning
- **Import problems solved:** the import wizard created tables in `master`; the page-views file has LF line endings and quoted dates; money columns defaulted to `DECIMAL(18,0)` (49.99 would round to 50). Fixed with `BULK INSERT` and `DECIMAL(10,2)`.
- **The main cleaning finding:** missing values in the sessions file were the literal text `NULL` (83,328 times in each UTM column, 39,917 in the referer). `BULK INSERT` stored them as text, so `IS NULL` found nothing and `GROUP BY` created a fake campaign called "NULL". The Python validation caught it; the fix (`UPDATE ... NULLIF`) was applied in the database.
- **21 validation checks** (duplicate keys, orphan rows, order totals vs items, refund caps, date order, text NULLs) and **11 funnel checks** all pass.

## Independent validation
Every weekly KPI was computed by two routes: SQL views, and pandas on the raw CSVs (with the week taken from pandas' own `weekday`, not the SQL arithmetic). All 157 weeks match on every measure, and all 1,293 rows of the week x channel x device table match (37 checks including COGS and gross profit). The comparison code was tested by injecting bugs (an `INNER JOIN` instead of `LEFT JOIN`, a double-counted refund, a missing COGS) and failed where it should. Limitation: both routes share the channel rules, so this validates the aggregation, not whether the channel definitions are right.

## Key findings
*Findings are what the data shows; hypotheses are labelled as such.*

**Traffic and demand**
- Full year 2014 vs 2013: sessions x2.07, orders x2.26, revenue x2.74.
- The week of Thanksgiving and Black Friday is the largest spike every year (sessions x2.5 vs the previous week in 2012 and 2013, x1.6 in 2014). Conversion fell in that week in 2012 and 2013 (5.11% to 4.34%, 6.71% to 5.74%) and rose slightly in 2014.
- Seasonality is plausible but not measurable: sessions fell in January each year despite growth (-36%, -6%, -15%), yet there are only three holiday seasons and no spend data.
- Weekend traffic is under half of weekday traffic, with similar conversion.

**Conversion**
- Monthly conversion rose from 3.2% (March 2012) to about 8.5% (early 2015).
- **Checkout page test** (2012-09-10 to 2013-01-05, roughly 50/50 split): `/billing-2` completed 62.1% of sessions vs 45.1% for `/billing` (+17.0 points, 95% CI +13.6 to +20.3), consistently across devices and channels. After 2013-01-05 all traffic used `/billing-2`. Rough impact (an estimate, assuming the old page would have kept its rate): about 8,500 extra orders, about $514k (range 6,400 to 9,500 orders). The January 2013 step in conversion coincided with three changes (billing-2 rollout, Love Bear launch, new landing page), so the page's share of that step is unknown.
- **Landing pages** (paid nonbrand traffic, same device, same period): `/lander-5` beat `/lander-2` on desktop (10.02% vs 8.37%, CI +0.98 to +2.31 points); `/lander-4` lost (7.54% vs 8.88%) and was retired; two earlier tests (+0.81 and +0.61 points) have confidence intervals that include zero and are not claimed as findings. Raw conversion of landing pages must not be compared directly: they serve different devices and channels.
- **Funnel:** 472,871 sessions -> 261,231 (products) -> 210,214 (product page) -> 94,953 (cart) -> 64,484 (shipping) -> 52,058 (billing) -> 32,313 (order). The largest step drop is product page to cart (only 45.2% continue); 44.8% of sessions leave after one page.
- **Mobile converts about a third as well as desktop** (3.45% vs 9.57% over the last 53 full weeks) and is 31.7% of sessions.

**Channels** (last 53 full weeks)
- paid_nonbrand brings 66.8% of sessions (about 86% in 2012): a concentration risk.
- Within a device, brand, organic and direct convert better than nonbrand (desktop 10.85%, 10.41%, 10.24% vs 9.39%); paid_social is the weakest (5.11% on desktop; its mobile cell has only 493 sessions and 3 orders, so it is unreliable).
- **Break-even cost per session** = (gross revenue - COGS) / sessions: paid_social $1.93 vs $3.03 to $3.29 for the others. Without cost data this is a ceiling, not an ROI, and no cut/scale recommendation is made.

**Economic value**
- RPS rose from $3.49 (2013) to $4.61 (2014): about 68% of the growth came from AOV, 32% from conversion.
- AOV climbed in steps (Love Bear launch in January 2013, add-ons from 2013-09-25, Birthday Sugar Panda in December 2013), with the largest step in February 2014: the share of orders with two or more items went from 12.9% to 33.3% in the two weeks around the launch of the $29.99 Mini bear add-on, while one-item AOV stayed flat (about $51). Two-item orders without a Mini bear did not increase (129 to 125). The timing coincides with the launch; a cause is not proven.

**Products and refunds**
- Mr. Fuzzy is 62.5% of revenue. Item refund rates: Mr. Fuzzy 5.11%, Love Bear 2.23%, Birthday Sugar Panda 6.04% (persistently high), Mini bear 1.28%.
- Mr. Fuzzy refunds spiked for items bought in August and September 2014 (13.78% and 13.26% vs a 3.7% baseline), then normalised in October. About 200 extra refunded items, about $9,900 refunded. The cause is not in the data.

## Excel dashboard
`excel/ToyStore_Dashboard.xlsx`: KPI cards and 8 charts (weekly traffic, conversion, AOV, return rate, channel x device, break-even cost, funnel, Mr. Fuzzy refunds) driven by three drop-down filters (channel, device, week range) through `SUMIFS` over a copy of the weekly mart. Red stripes mark alert weeks:
- **Conversion drop:** more than 20% below the previous 8 weeks and more than 2 standard errors (the standard-error condition prevents false alarms in small segments).
- **Return-rate spike:** mature week, at least 150 orders, rate above 2x the median.
- **Product refund spike:** monthly item refund rate above 2x the product's median.

On the full data these flag one conversion week (2013-07-01), four return-rate weeks (from 2014-08-18) and the two Mr. Fuzzy months. The thresholds were tuned on this dataset after the fact; they show the mechanism and are not validated out of sample. The workbook has 3,051 formulas and zero errors after recalculation; KPI cards matched independent pandas results for four filter combinations. The red alert stripes are bars drawn on the same value axis as the lines (an earlier version used a hidden secondary axis, which Excel drew incorrectly).

## Automated weekly report (n8n)
![n8n workflow](n8n/workflow.png)

The workflow follows the specification in `docs/n8n_roadmap_for_gpt.md`. It is started manually (a schedule trigger can replace the manual one) and runs these stages:
1. **Input and configuration:** the report week and the thresholds (alert rules, refund maturity) live in two small nodes (`Edit Fields`, `Config`) so they are changed in one place.
2. **Data (Microsoft SQL nodes):** report week and last order date, the KPI window (report week plus the 8 weeks before), mature return-rate history, monthly refunds by product, and channel x device.
3. **`Build Facts` (Code node):** computes the KPIs, the changes versus the previous week and the trailing 8 weeks, and the three alert rules, and outputs one JSON of precomputed facts.
4. **LLM (`Basic LLM Chain` + OpenRouter model):** writes the narrative from the facts only; it never calculates.
5. **`Code Validate` + `If`:** the validator checks report dates and numbers against Facts, screens for specified prohibited wording, and checks that all alert IDs, names, statuses and caveats are present. If it passes, the LLM text is used (`Prepare LLM Report`); if not, a deterministic `Fallback Report` built from the same facts is used instead.
6. **Delivery and log:** `Build HTML Report`, a Gmail node, and a `Log Run` SQL node that records successful runs after email delivery.

Alert rules (the same as the dashboard): conversion drop (more than 20% below the previous 8 weeks and beyond 2 standard errors), return-rate spike (mature weeks, at least 150 orders, above 2x the median) and product refund spike (monthly item refund rate above 2x the product's median). Version 1 is a replay on historical data: refunds recorded after the report week are included, and each report says so.

Expected values for the replay test weeks (computed from the validated data):

| Report week | Sessions | Orders | Conversion | Expected alert state |
|---|---|---|---|---|
| 2013-07-01 | 1,916 | 104 | 5.43% | conversion drop triggered |
| 2014-08-18 | 4,436 | 307 | 6.92% | return-rate spike triggered (17.26%); Mr. Fuzzy refund spike |
| 2014-11-24 | 8,582 | 700 | 8.16% | none |
| 2015-03-09 | 5,701 | 514 | 9.02% | none (return rate immature, not evaluated) |

All four replay weeks matched the expected values, and an injected fake number was rejected by the validator (fallback report sent).

## AI use and how it was verified
- AI tools, including **Claude** and **ChatGPT (GPT)**, were used as supporting tools throughout the project for code drafting, documentation, and building the n8n workflow. All figures and results were independently recalculated and verified, and any AI-generated errors identified during the process were reviewed and corrected, for example: a first test that missed the text-`NULL` problem (pandas silently treats "NULL" as missing, so the real database was needed to reveal it), a wrong claim that landing pages had no fair comparison (side-by-side tests did exist), and a wrong claim that rule order mattered for the channels (the rules do not overlap).
- **nao** (open-source analytics agent) was connected to the database and evaluated against ground truth. On three SQL tests run with and without a project rules file, all six runs were correct; with the rules, token use fell from 200,406 to 67,441 (-66%) and tool calls from 17 to 3. Its four open-ended answers were re-checked against the raw data: about 100 figures matched, and the few wrong statements were over-generalisations (for example "every channel", or a cohort range that left out one quarter). With the rules file (the original rules plus additions) it refused to recommend cutting a channel without cost data and applied the 14-day refund rule, which an earlier run without rules had not. Remaining problems were in method and narrative (for example a cohort metric without equal follow-up windows, a mislabelled "repeat-order share" that was about double the true share of repeat orders, and an overlooked fact: every second order came through brand, organic or direct sessions).
- nao's generated dashboard ("Story") matched all 6 KPI cards and the channel, break-even and funnel numbers. Its issues: an anomaly rule that flagged the trend (early 2012) instead of real changes, averages of ratios instead of ratios of sums, and a weak hypothesis linking the Aug-Sep 2014 refund spike to a launch six months earlier. Details in `docs/`.

### nao-generated Story dashboard

The screenshots below show the generated Story dashboard, in reading order:

![nao Story dashboard — screenshot 1](docs/nao_story_01.webp)

![nao Story dashboard — screenshot 2](docs/nao_story_02.webp)

![nao Story dashboard — screenshot 3](docs/nao_story_03.webp)

![nao Story dashboard — screenshot 4](docs/nao_story_04.webp)

![nao Story dashboard — screenshot 5](docs/nao_story_05.webp)

![nao Story dashboard — screenshot 6](docs/nao_story_06.webp)


Division of labour: AI drafts quickly and shows its SQL; a human defines the rules, checks every number and decides.

## Limitations
- No marketing cost data (no CAC, ROI or spend decisions) and no product categories (4 products only).
- Attribution is last-touch at the session level; cross-device paths are not observed.
- Only three holiday seasons; observed timing is not proof of cause (billing and landing-page tests are observational, assignment is unknown).
- Refund data lags: return rates of the last two weeks are understated.
- Synthetic or educational data: conclusions are illustrative.

## Reproduce
1. Create the database, import the CSVs with `sql/toystore_bulk_load.sql` (SQL Server 2017 or later), then fix the text `NULL` values with the `UPDATE` described above.
2. `pip install pandas sqlalchemy pyodbc matplotlib`, then run the Python scripts in order (`step1`, `step2`); run the SQL views and queries (`step3`, `step5`, `step6`); run `step4` to compare every week with the raw CSVs; `step7` draws the charts.
3. Open the Excel workbook. To refresh, paste the result of `SELECT * FROM dbo.vw_WeeklyMart` over the Data sheet.
4. For n8n, import the workflow JSON and create the credentials (SQL Server, OpenRouter and e-mail); never commit them. The workflow was manually executed and tested; the schedule trigger has not been configured for production scheduling.

## Next steps
An "as of" mode for the weekly report (only refunds known at the report date); validate the alert thresholds out of sample; compare the Excel dashboard with a Power BI version.
