# 🧠 GenAI Operations Analytics Dashboard

An end-to-end **Excel → SQL Server → Power BI** portfolio project for analyzing LLM workload volume, token consumption, assumed cost, end-to-end latency, and reliability using the public **BurstGPT** workload trace.

> ℹ️ **Portfolio disclosure:** This is a self-directed portfolio project. **NovaServe AI Solutions** is a fictional case-study organization and did not generate the underlying records. Calendar dates, pricing rates, and SLA targets used in the analysis are fictional assumptions created for demonstration purposes. The dashboard does not represent employer or client work.

---

## 📌 Project Overview

The project simulates how an analytics team could monitor a Generative AI service across **API** and **conversation** workloads. It combines executive-level KPIs with deeper usage, cost, latency, reliability, and drill-through analysis so a user can move from **monitoring → diagnosis → investigation**.

The portfolio is intentionally broader than dashboard design alone. It demonstrates a complete analytical workflow: source verification, Excel profiling, SQL staging and cleaning, data-quality controls, dimensional modeling, DAX measures, dashboard development, and cross-tool reconciliation.

### 🔎 At a Glance

| Area | Implementation |
|---|---|
| Data source | Public BurstGPT v2.0 workload trace (`BurstGPT_3.csv`) |
| Dashboard scope | GenAI operations, usage, assumed cost, latency, reliability |
| Current dashboard volume | **4.997M** analyzed requests |
| Main tools | Excel, Power Query, SQL Server, SSMS, Power BI Desktop, DAX |
| Data model | Power BI star schema |
| Validation | Excel → SQL reconciliation and SQL → Power BI reconciliation |
| Analysis grain | One included, first-occurrence LLM request per fact row |

---

<a id="dashboard-preview"></a>
## 📊 Dashboard Preview

The final Power BI report contains **four pages**, moving from executive monitoring to detailed drill-through investigation.

### 1️⃣ Executive Overview
<p align="center">
  <img src="./06_Dashboard_Images/Page_1_Executive_Overview.png" alt="Executive Overview dashboard" width="100%">
</p>

### 2️⃣ Usage & Assumed Cost
<p align="center">
  <img src="./06_Dashboard_Images/Page_2_Usage_and_Assumed_Cost.png" alt="Usage and Assumed Cost dashboard" width="100%">
</p>

### 3️⃣ Latency & Reliability
<p align="center">
  <img src="./06_Dashboard_Images/Page_3_Latency_and_Reliability.png" alt="Latency and Reliability dashboard" width="100%">
</p>

### 4️⃣ Drill-Through: Model & Log Type Details
<p align="center">
  <img src="./06_Dashboard_Images/Page_4_Drill_Through_Model_%26_Log_Type_Details.png" alt="Drill-through Model and Log Type Details dashboard" width="100%">
</p>

> 💡 **Report flow:** Executive Overview → Usage & Assumed Cost / Latency & Reliability → Drill-through investigation by Model + Log Type.

---

## 🎯 Business Scenario

**NovaServe AI Solutions** is used only as a fictional business context. In the scenario, operations, service-delivery, FinOps, and product stakeholders need a consolidated view of LLM workload behavior across model and log-type combinations.

The dashboard is designed to answer questions such as:

- How much GenAI traffic is being processed, and how does it change over the trace period?
- Which models and log types drive request and token volume?
- How much fictional assumed cost is associated with the workload?
- Which workloads are more token-intensive or cost-intensive?
- What are the average, median, and P95 end-to-end elapsed times?
- Where are fictional SLA breaches concentrated?
- What percentage of requests meet the project's supported failure definition?
- Which model/log-type combinations require deeper investigation?

---

## 🗂️ Dataset Source & Attribution

The underlying records come from the public **BurstGPT** dataset rather than from the fictional organization used in the case study.

| Item | Detail |
|---|---|
| Dataset | BurstGPT |
| File | `BurstGPT_3.csv` |
| Release | v2.0 |
| Documented size | Approximately 220 MB |
| Documented line count | Approximately 5.34 million lines |
| Trace duration | 110 consecutive trace days |
| License | CC BY 4.0 |
| Models documented in the source | `ChatGPT`, `GPT-4` |
| Log types documented in the source | `API log`, `Conversation log` |

**Official source links**

- [BurstGPT GitHub repository](https://github.com/HPMLL/BurstGPT)
- [BurstGPT v2.0 release](https://github.com/HPMLL/BurstGPT/releases/tag/v2.0)
- [License](https://github.com/HPMLL/BurstGPT/blob/main/LICENSE)
- [Citation file](https://github.com/HPMLL/BurstGPT/blob/main/CITATION.cff)
- [Research paper](https://arxiv.org/abs/2401.17644)

> ⚠️ **Dataset note:** The documented line count above is approximate and should not be interpreted as the exact number of rows included in dashboard KPIs. The dashboard applies validated inclusion rules after staging and data-quality checks.

### 🧾 Source Schema

| Source column | Meaning in this project |
|---|---|
| `Timestamp` | Relative request-submission time in seconds from the beginning of the trace |
| `Session ID` | Conversation identifier; blank API session IDs are not automatically treated as errors |
| `Elapsed time` | End-to-end duration from request submission to complete response |
| `Model` | Model associated with the request |
| `Request tokens` | Input-token quantity |
| `Response tokens` | Output-token quantity |
| `Total tokens` | Source-provided total-token quantity |
| `Log Type` | API or conversation calling mode |

---

## 🔄 End-to-End Data Workflow

```text
BurstGPT v2.0 source
        |
        v
Preserved raw CSV
        |
        v
Excel / Power Query
10,000-row CSV sample -> 9,995-row profiling and validation set
        |
        v
SQL Server: stg schema
Import table -> auditable raw staging table
        |
        v
SQL Server: clean schema
Typed clean table + data-quality flags
+ pricing and SLA assumption tables
        |
        v
SQL Server: rpt schema
Dimensions + Power BI-ready reporting view
        |
        v
Power BI
Star schema -> DAX measures -> dashboard pages
        |
        v
Excel <-> SQL <-> Power BI reconciliation
```

A key design choice was to keep the stages separated: the raw copy remains auditable, cleaning rules are implemented centrally in SQL, and Power BI consumes a validated reporting layer instead of repeating transformation logic in the report.

---

## 📗 Excel Profiling & Reconciliation

A **10,000-row CSV sample** was initially created for profiling. However, the final Excel profiling and Excel-to-SQL validation used **9,995 records** rather than the full 10,000-row target. The source data did not provide a primary key that could be used to guarantee a consistent sorting order between Excel and SQL.

To make the comparison reproducible, the Excel and SQL validation sets were aligned using the minimum and maximum **Elapsed Seconds** values, ranging from **19,440,110 to 19,492,981**. This produced the same 9,995-record set in both sources for reconciliation. **The reason for this adjustment is documented in the `Source Note` sheet of `BurstGPT_Excel_Profiling_9995_Rows.xlsx`.**

The profiling stage included:

- text standardization checks for model and log type;
- numeric conversion checks for elapsed time and token columns;
- recalculation of total tokens;
- token-mismatch flags;
- the supported failure flag (`Response tokens = 0`);
- missing conversation-session checks;
- exact duplicate identification using a row key;
- high-token and high-latency review; and
- PivotTables for request counts, token totals, and average elapsed time.

The 9,995-record set is used only for **profiling and reconciliation**. It is not presented as a statistically representative sample of the complete workload. The original 10,000-row CSV sample is retained in the repository for traceability.

---

## 🛠️ SQL Server ETL & Data-Quality Design

SQL Server is used as the controlled transformation and reporting layer. The database is organized into three schemas:

| Schema | Role |
|---|---|
| `stg` | Direct CSV import and immutable/auditable raw staging copy |
| `clean` | Typed request data, quality flags, and assumption tables |
| `rpt` | Reporting dimensions and Power BI-ready analytical view |

### 🧹 Cleaning Approach

The direct import first lands as text so data-type issues can be identified before conversion. The cleaned request layer then applies `TRY_CONVERT`, standardized model/log-type mappings, recalculated token totals, and explicit quality flags.

Rather than silently deleting questionable records, the project preserves the audit trail and uses flags to control analytical inclusion.

| Condition | Treatment |
|---|---|
| Numeric conversion problem | Flagged and excluded from KPI analysis |
| Negative numeric value | Flagged and excluded from KPI analysis |
| Exact duplicate | Preserved in the clean table; later occurrences excluded from KPI analysis |
| Unknown model or log type | Mapped to `Unknown` and excluded from KPI analysis |
| Source total-token mismatch | Flagged for review; analysis uses recalculated request + response tokens |
| Missing session on conversation record | Flagged for review |
| Zero response tokens | Retained and counted under the documented failure proxy |

This logic produces an `IncludeInKPIFlag`, allowing the clean table to retain source lineage while the analytical layer uses only records that satisfy the defined inclusion criteria.

### 🧱 SQL Reporting Layer

Power BI loads from `rpt.vw_LLMRequestAnalysis`, which combines cleaned request-level data with:

- model and log-type keys;
- recalculated total tokens;
- quality and inclusion flags;
- fictional model pricing;
- calculated assumed request cost;
- fictional model/log-type SLA thresholds; and
- SLA-breach flags.

This keeps business logic centralized and makes the Power BI model simpler to understand and validate.

---

## 💰 Fictional Pricing & SLA Assumptions

The BurstGPT dataset does **not** provide actual provider billing rates or contractual SLA targets. To demonstrate FinOps and service-level analysis, the project stores transparent fictional assumptions in SQL tables.

### 💵 Cost Assumptions

The final dashboard applies **model-specific fictional input and output token rates** stored in the SQL assumption layer (`clean.ModelPricingAssumption`). The resulting request-level value is exposed to Power BI as `AssumedCostUSD`.

```text
Assumed Cost =
(Request Tokens / 1,000,000 x Input Rate)
+
(Response Tokens / 1,000,000 x Output Rate)
```

In the final unfiltered dashboard view, this logic produces approximately **$1.64M total assumed/estimated cost** and **$0.33 per request**. API workloads account for about **$1.47M (~90%)** of that total. These values are analytical portfolio outputs, not actual provider billing.

### ⏱️ SLA Assumptions

| Model | Log type | Maximum elapsed time |
|---|---|---:|
| ChatGPT | Conversation log | 15 sec |
| ChatGPT | API log | 60 sec |
| GPT-4 | Conversation log | 30 sec |
| GPT-4 | API log | 90 sec |

These figures are **portfolio assumptions only**. They are not current provider prices, contractual SLAs, or recommendations for production systems.

---

## 🧩 Power BI Data Model

Power BI loads the validated SQL reporting view in **Import mode** and models it as a simple star schema.

```text
             DimDate
                |
                |
DimModel ---- FactLLMRequest ---- DimLogType
```

### 🔗 Model Design

- **FactLLMRequest** — request-level analytical fact table filtered to included records.
- **DimModel** — model dimension.
- **DimLogType** — API/conversation log-type dimension.
- **DimDate** — synthetic timeline dimension used to preserve trace sequence for trend analysis.

Relationships are **one-to-many, active, and single-direction**, with dimensions filtering the fact table.

Because the source timestamp is relative rather than a real calendar date, the SQL layer uses a fictional base datetime of **2025-01-01** to construct a chronological analysis field. With the trace offsets used in the final report, the dashboard's default visible date range is **14 Aug 2025 to 1 Dec 2025**, covering the 110-day trace. These labels exist only to support chronological visuals; analysis should be interpreted using **Trace Day** and **Trace Week**, not real weekdays, months, holidays, or year-over-year behavior.

---

## 📐 Core DAX Measures

The dashboard uses reusable measures so calculations respond consistently to date, model, and log-type filter context.

| Measure | Purpose |
|---|---|
| Total Requests | Included workload volume |
| Total Request Tokens | Input-token consumption |
| Total Response Tokens | Output-token consumption |
| Total Tokens | Recalculated overall token consumption |
| Average Tokens per Request | Workload/token intensity |
| Total Assumed Cost | Fictional estimated cost based on SQL assumption rates |
| Assumed Cost per Request | Normalized cost measure |
| Average End-to-End Elapsed Time | Mean request duration |
| Median / P50 End-to-End Elapsed Time | Typical request duration |
| P95 End-to-End Elapsed Time | Long-tail latency |
| SLA Breach Requests / Rate | Requests exceeding fictional SLA thresholds |
| Failed Requests / Failure Rate | Requests with zero response tokens |

Percentile measures are used alongside averages because a healthy average can hide a materially slower tail of requests.

---

## 📊 Dashboard Pages

### 1️⃣ Executive Overview

Provides a consolidated view of the most important operational KPIs.

**Headline metrics**

- **4.997M** total requests
- **2.92B** total tokens
- **$1.64M** estimated/assumed cost
- **~10K** SLA breaches

**Analysis included**

- Weekly request volume
- Request/log-type mix by model
- Model performance summary
- SLA breach and failure-rate comparison
- Dynamic filtering by date, model, and log type
- Key operational insights

_See the full-page screenshot in the [Dashboard Preview](#dashboard-preview) above._

---

### 2️⃣ Usage & Assumed Cost

Focuses on workload consumption and the fictional estimated financial impact of GenAI usage.

**Headline metrics**

- **2.507B** request/input tokens
- **414M** response/output tokens
- **584.63** average tokens per request
- **$0.33** estimated cost per request

**Analysis included**

- Weekly request and response token trends
- Token usage by model
- Estimated cost by model
- Detailed usage breakdown by model and log type

Key observations from the final view:

- Request tokens account for roughly **86% of total token consumption**.
- **GPT-4 represents about 15% of requests, ~34% of total tokens, and ~39% of assumed cost**.
- **API workloads generate about 90% of total assumed/estimated cost**.

_See the full-page screenshot in the [Dashboard Preview](#dashboard-preview) above._

---

### 3️⃣ Latency & Reliability

Evaluates responsiveness, long-tail latency, supported failures, and fictional SLA performance.

**Headline metrics**

- **2.70 sec** average elapsed time
- **15.00 sec** P95 elapsed time
- **9.75 sec** elapsed-time standard deviation
- **3.83%** request failure rate

**Analysis included**

- Weekly average and P95 elapsed-time trends
- Distribution of requests across elapsed-time bands
- SLA status and latency-health analysis
- Request-level performance investigation

The dashboard highlights the difference between typical and long-tail performance: most requests complete within **0–2 seconds**, while slower requests push overall **P95 elapsed time to 15 seconds**. The final view also identifies **GPT-4 Conversation** as the main latency/SLA-risk combination and **API ChatGPT** as the highest-failure-rate combination.

_See the full-page screenshot in the [Dashboard Preview](#dashboard-preview) above._

---

### 4️⃣ Detailed Analysis — Model & Log Type Detail

A drill-through page for investigating a selected **Model + Log Type** combination without losing the filter context that triggered the investigation.

For example, the final screenshot shows the **GPT-4 / Conversation Log** selection with approximately:

- **75.50K** requests
- **0.13B** total tokens
- **14.53 sec** average elapsed time
- **40.00 sec** P95 elapsed time
- **7.64%** SLA breach rate

**Analysis included**

- Weekly request volume
- Weekly average and P95 latency
- Usage and estimated cost trend
- SLA status distribution
- Request-level detail table

_See the full-page screenshot in the [Dashboard Preview](#dashboard-preview) above._

---

## 🔍 Key Findings

- **ChatGPT handles the majority of request volume**, accounting for roughly **85% of total requests**.
- **API workloads are the primary cost driver**, contributing approximately **90% of estimated cost** under the fictional pricing assumptions.
- **GPT-4 consumes a disproportionately large share of tokens and cost relative to its request volume**.
- **GPT-4 Conversation traffic shows the highest SLA risk**, with an SLA breach rate of approximately **7.64%** in the selected reporting period; the detailed view also shows **14.53 sec average elapsed time** and **40 sec P95 elapsed time** for this combination.
- Most requests complete within the **0–2 second** elapsed-time band, but **long-tail requests push overall P95 elapsed time to 15 seconds**.
- **API ChatGPT has the highest failure rate at about 4.29%** in the executive breakdown, despite having a very low fictional SLA-breach rate.
- Reliability differs by workload type: a high-volume category can have a comparatively low breach rate while still contributing materially to the absolute number of problem requests.

### 🎯 Analytical Recommendations

Based on these portfolio findings, the dashboard supports four practical monitoring priorities:

1. Monitor **model mix together with token volume and assumed cost**, rather than request count alone.
2. Track **P95 latency alongside average latency** so long-tail degradation is not hidden by a stable mean.
3. Prioritize review of **GPT-4 Conversation** traffic when investigating fictional SLA risk in the selected reporting period.
4. Review both **rates and absolute request counts** when assessing reliability so high-volume workloads are not overlooked.

These are analytical recommendations within the fictional case study, not production recommendations for a real provider or client.

---

## ✅ Validation & Reconciliation

A major goal of the project was to make the dashboard traceable rather than treating Power BI as a standalone visualization layer.

Validation was designed at multiple points:

- **Excel → SQL:** **9,995 aligned records** are reconciled across both tools. Because the source did not provide a primary key for stable cross-tool ordering, the validation set was aligned using the minimum and maximum **Elapsed Seconds** values (**19,440,110 to 19,492,981**) so the same records could be compared in Excel and SQL. This adjustment is documented in the workbook's **`Source Note`** sheet.
- **Import → Raw staging:** row counts are checked to confirm that the auditable staging copy matches the direct import.
- **Raw staging → Clean:** row counts are preserved; questionable rows are flagged instead of silently deleted.
- **Clean inclusion:** included + excluded rows must equal the clean-table row count.
- **Mappings:** recognized included records are checked for missing pricing, SLA, model-dimension, and log-type-dimension mappings.
- **SQL → Power BI:** total requests, token totals, assumed cost, failures, SLA breaches, average elapsed time, median, and P95 are reconciled against SQL with no slicers applied.

This validation layer is important to the portfolio because it demonstrates that dashboard numbers were checked against upstream logic rather than accepted at face value.

---

## 🧰 Tools & Skills Demonstrated

| Tool / Skill | How it is used |
|---|---|
| **Microsoft Excel** | Profiling workbook, data dictionary, assumption log, quality log, PivotTable reconciliation |
| **Power Query** | Creation of the initial 10,000-row CSV sample and preparation of the 9,995-row Excel profiling/validation set |
| **SQL Server** | Staging, typed cleaning, quality flags, dimensions, assumptions, reporting layer |
| **SSMS** | SQL development, ETL execution, profiling, business analysis, validation |
| **Power BI Desktop** | Data model, interactive dashboard, slicers, drill-through, visual analysis |
| **DAX** | KPI measures, filter-aware calculations, P50/P95 metrics, failure and SLA rates |
| **Data Modeling** | Star schema with active one-to-many, single-direction relationships |
| **Data Quality** | Conversion checks, duplicate controls, token validation, audit-friendly inclusion flags |
| **Analytical Validation** | Cross-tool reconciliation from Excel to SQL to Power BI |
| **Business Communication** | Executive KPIs, diagnostic pages, documented assumptions and limitations |

---

## 📁 Repository Structure

```text
GenAI_Operations_Analytics/
│
├── 01_Raw_Data/
│   └── BurstGPT_3.csv
│
├── 02_Documentation/
│   ├── CITATION.cff
│   ├── LICENSE
│   ├── README.md
│   └── Release Note.md
│
├── 03_Excel_Profiling/
│   ├── Samples/
│   │   └── BurstGPT_3_sample_first_10000.csv
│   └── BurstGPT_Excel_Profiling_9995_Rows.xlsx
│
├── 04_SQL_Scripts/
│   ├── 01_Create_Database.sql
│   ├── 02_Create_Import_and_Raw_Tables.sql
│   ├── 03_Profile_Staging.sql
│   ├── 04_Create_Assumptions_and_Dimensions.sql
│   ├── 05_Create_Clean_Table.sql
│   ├── 06_Load_Clean_Data.sql
│   ├── 07_Create_Reporting_View.sql
│   ├── 08_SQL_Analysis.sql
│   └── 09_SQL_Validation.sql
│
├── 05_Power_BI/
│   └── 05_Power_BI_GenAI_Operations_Analytics.pbix
│
├── 06_Dashboard_Images/
│   ├── Page_1_Executive_Overview.png
│   ├── Page_2_Usage_and_Assumed_Cost.png
│   ├── Page_3_Latency_and_Reliability.png
│   └── Page_4_Drill_Through_Model_&_Log_Type_Details.png
│
├── 07_Project_Report/
│   ├── Final_Insight_Summary.xlsx
│   ├── GenAI_Operations_Analysis_and_Insights.docx
│   └── GenAI_Operations_Analysis_and_Insights.pdf
│
└── README.md
```

The repository keeps the complete portfolio workflow together: source data and attribution, Excel profiling, reproducible SQL scripts, the Power BI report, dashboard screenshots, and final analysis/reporting deliverables.

---

## ⚠️ Assumptions & Limitations

This project intentionally separates **source facts** from **portfolio assumptions**:

- The workload records come from the public **BurstGPT** dataset; they were not generated by NovaServe AI Solutions.
- Calendar labels are synthetic because the source uses relative trace time rather than real calendar dates.
- Pricing assumptions are fictional and do not represent actual provider billing.
- SLA thresholds are fictional and are not contractual service targets.
- `Elapsed time` represents end-to-end request duration, **not Time to First Token (TTFT)**.
- A failure is defined only as `Response tokens = 0`; the dataset does not provide failure reasons.
- Recalculated total tokens are used for analysis so source totals can be independently checked.
- The dataset does not contain user ratings, prompt categories, response-quality scores, or guardrail events.
- The dashboard can identify where unusual cost, latency, or reliability patterns occur, but it cannot establish root cause from fields that do not exist in the source data.

---

## 🚀 Future Improvements

A few improvements I may add later:

- Add P90/P99 latency views for deeper tail-latency analysis.
- Add a small assumptions page for the pricing and SLA rules.
- Explore session-level failure patterns.
- Improve tooltips and navigation as the dashboard grows.

---

## 🎓 What I Learned

This project was designed to go beyond building attractive visuals. The main learning was how to structure a small analytics solution so that the final dashboard is supported by a clear chain of source verification, profiling, transformation, modeling, validation, and business interpretation.

In particular, the project strengthened my ability to:

- translate a business scenario into measurable KPIs;
- separate raw, clean, and reporting layers;
- preserve data-quality issues through flags rather than hiding them;
- use dimensional modeling and DAX filter context effectively;
- compare averages with percentile metrics for operational performance;
- validate outputs across Excel, SQL Server, and Power BI; and
- communicate assumptions and limitations alongside insights.

The result is intended to demonstrate not just **Power BI dashboarding**, but an **end-to-end data analyst workflow** with traceable calculations and explainable business logic.



---

## 👤 Author

**R. Harshith Subramanyam**  
Aspiring Data Analyst | Data Analytics & Business Intelligence

This project was developed as part of my Data Analytics portfolio to demonstrate end-to-end data analysis, SQL, Excel, Power BI, and business intelligence skills.

---

If you found this project useful, feel free to explore the dashboard and share feedback.

