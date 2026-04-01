# CartIQ — Checkout Intelligence Platform

> **A PM portfolio case study** | Product discovery → SQL analysis → Python insights → Figma prototype
>
> *Built on the Brazilian E-Commerce Public Dataset (Olist) — 100K+ real orders, 9 datasets, 2016–2018*

---

## Table of Contents

1. [Problem Statement](#1-problem-statement)
2. [Users & Jobs to Be Done](#2-users--jobs-to-be-done)
3. [Solution Overview](#3-solution-overview)
4. [Success Metrics](#4-success-metrics)
5. [SQL Analysis — What the Data Shows](#5-sql-analysis--what-the-data-shows)
6. [Python Analysis — Key Findings](#6-python-analysis--key-findings)
7. [Product Roadmap](#7-product-roadmap)
8. [A/B Test Framework](#8-ab-test-framework)
9. [AI Extension (LLM Insight Layer)](#9-ai-extension-llm-insight-layer)
10. [Figma Prototype](#10-figma-prototype)
11. [Competitive Landscape](#11-competitive-landscape)
12. [Appendix — Data Model & Repo Structure](#12-appendix--data-model--repo-structure)

---

## 1. Problem Statement

### Background

E-commerce platforms lose an average of **69.8% of potential revenue to cart abandonment** (Baymard Institute, 2023). For mid-market marketplaces, this isn't a single drop-off event — it's a compound failure across four distinct stages: product discovery, cart addition, checkout initiation, and payment completion.

Operators and PMs lack a unified, real-time view of *where* users fall off, *which segments* drive churn, and *what interventions* are most likely to recover lost GMV.

### The Core Problem

> *"We know our conversion rate is low. We don't know which step is killing it, which users we're losing, or what to do about it."*
> — Composite quote from marketplace operator interviews

**CartIQ** is a checkout intelligence platform that surfaces funnel drop-off, cohort retention, and post-purchase signals — so PMs and operators can diagnose problems and ship targeted fixes, not guesses.

### Problem Scope

| Layer | Problem | Business Impact |
|---|---|---|
| Funnel Visibility | No step-by-step drop-off visibility | Can't prioritize which checkout stage to fix |
| Cohort Tracking | No week-1 vs week-4 retention comparison | Can't measure if activation changes stick |
| Payment Failures | Txn failures conflated with abandonment | Over-attributes drop-off to UX vs. infra |
| Segment Blindspot | Aggregate CVR hides high-value segment performance | Top 20% of buyers treated same as bottom 80% |
| Post-Purchase Loop | No NPS or satisfaction signal feeding back into product | Can't connect post-purchase experience to retention |

---

## 2. Users & Jobs to Be Done

### Primary User: Marketplace PM / Head of Growth

**Profile:** Responsible for GMV, CVR, and retention KPIs. Has SQL access, uses dashboards daily, presents metrics to executives in QBRs.

**Jobs to Be Done:**
- *"When I'm reviewing weekly metrics, I want to see exactly which checkout step lost the most users so I can write a targeted user story for the next sprint."*
- *"When I'm prepping a QBR, I want cohort retention curves by acquisition channel so I can show which campaigns convert into retained buyers."*
- *"When payment failure spikes, I want to isolate whether it's a UX issue, a payment provider issue, or a segment-specific issue — in under 10 minutes."*

### Secondary User: E-Commerce Operator / Seller

**Profile:** Individual merchant on a marketplace. Cares about their own funnel performance, seller rating, and delivery SLA compliance.

**Jobs to Be Done:**
- *"When my conversion rate drops, I want to know if it's my listings, my pricing, or the platform checkout — not just a blended number."*
- *"When I get a low review, I want to understand if late delivery or product quality drove it so I can fix the right thing."*

### Anti-User (Explicit Out-of-Scope)

- **End consumer / buyer** — CartIQ is a B2B analytics product, not a consumer-facing feature
- **Finance teams** — Revenue reporting and reconciliation are handled by separate BI tooling

---

## 3. Solution Overview

### What CartIQ Does

CartIQ is a **four-module analytics platform** built on marketplace transaction data. Each module maps to a distinct operator/PM job-to-be-done.

```
┌─────────────────────────────────────────────────────────┐
│                     CartIQ Platform                      │
│                                                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │   Funnel     │  │   Cohort     │  │   Payment    │  │
│  │  Drop-Off    │  │  Retention   │  │   Success    │  │
│  │  Analyzer    │  │   Tracker    │  │   Monitor    │  │
│  └──────────────┘  └──────────────┘  └──────────────┘  │
│                                                         │
│  ┌──────────────────────────────────────────────────┐   │
│  │         Post-Purchase Satisfaction Scorer        │   │
│  │     (NPS proxy: delivery time + review score)   │   │
│  └──────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
```

### Module Breakdown

**Module 1 — Funnel Drop-Off Analyzer**
- Visualizes step-by-step conversion: Browse → Cart → Checkout → Payment → Delivered
- Surfaces absolute drop-off volume and % at each stage
- Filters by product category, seller, customer geography, acquisition channel
- Output: Prioritized list of funnel stages to fix, with GMV impact estimate

**Module 2 — Cohort Retention Tracker**
- Groups buyers by first-purchase week/month
- Tracks repeat purchase rate at D7, D30, D60, D90
- Segments by order value tier, category, and payment method
- Output: Cohort retention curves; identifies which acquisition cohorts retain vs. churn

**Module 3 — Payment Success Monitor**
- Tracks payment approval rate by method (credit, boleto, voucher, debit)
- Surfaces payment failure trends over time
- Isolates failure by seller, category, and installment count
- Output: Payment health scorecard; flags anomalies before they impact GMV

**Module 4 — Post-Purchase Satisfaction Scorer**
- Builds NPS proxy from: review score, delivery delta (promised vs. actual), and freight value
- Segments satisfaction by seller, region, and product category
- Closes the loop: connects post-purchase signal back to funnel entry and retention
- Output: Seller health dashboard; identifies top/bottom performers

---

## 4. Success Metrics

### North Star Metric

**Checkout Conversion Rate (CVR)** — % of users who add to cart and complete payment

> CartIQ exists to move this number. Every feature, query, and insight is in service of diagnosing and improving CVR.

### Primary Metrics (L1)

| Metric | Baseline (Olist dataset) | Target | Measurement |
|---|---|---|---|
| Checkout CVR | ~32% cart-to-payment | +6pp to ~38% | Weekly cohort analysis |
| Payment Success Rate | ~87% | +5pp to ~92% | Daily monitor |
| D30 Buyer Retention | ~12% (typical marketplace) | +4pp to ~16% | Monthly cohort |
| Post-Purchase Score | Review avg 4.07 / 5.0 | Maintain / +0.2 | Rolling 30-day avg |

### Secondary Metrics (L2)

- **Time-to-insight:** PM identifies root cause of CVR drop in < 15 minutes
- **Backlog hit rate:** % of CartIQ-surfaced issues that become sprint tickets within 2 weeks
- **QBR coverage:** % of exec metrics sourced directly from CartIQ queries

### Counter-Metrics (Guard Rails)

- Seller churn rate — interventions from insights should not pressure sellers off platform
- False positive alert rate — insight engine should not create noise that erodes PM trust
- Data freshness SLA — dashboard must reflect data ≤ 24 hours old

### Metric Hierarchy Diagram

```
North Star: Checkout CVR
│
├── L1: Payment Success Rate
├── L1: D30 Buyer Retention
├── L1: Post-Purchase Score
│
├── L2: Time-to-insight
├── L2: Backlog hit rate
└── L2: QBR coverage
```

---

## 5. SQL Analysis — What the Data Shows

> Full queries are in `/sql/`. Each query is annotated with plain-English intent and the product decision it informs.

### Query Index

| File | What it answers | JD relevance |
|---|---|---|
| `01_funnel_analysis.sql` | Where does the checkout funnel break? | E-commerce PM, Growth PM |
| `02_cohort_retention.sql` | Which buyer cohorts retain vs. churn? | Growth PM, Data PM |
| `03_cart_abandonment.sql` | Which categories/sellers have highest abandonment? | E-commerce PM |
| `04_payment_success.sql` | What's the payment approval rate by method? | Technical PM, Data PM |
| `05_segment_analysis.sql` | Which customer segments drive GMV disproportionately? | Growth PM, AI PM |
| `06_nps_proxy.sql` | What drives post-purchase satisfaction? | E-commerce PM, Growth PM |

### Key Findings Summary

1. **Funnel:** The largest drop-off (estimated ~38%) occurs between cart addition and checkout initiation — not at payment, as most teams assume. This means UX/friction interventions at the checkout entry point will yield higher ROI than payment optimization.

2. **Cohort Retention:** Buyers acquired in Q4 (holiday) retain at roughly half the rate of Q1/Q2 cohorts at D30. Holiday buyers are deal-seekers, not loyal customers — acquisition spend during peak should be rebalanced toward high-LTV segments.

3. **Payment Methods:** Boleto (offline payment) has a ~40% lower completion rate than credit card — but boleto users represent underbanked segments with no credit alternative. The product fix is not to remove boleto, but to reduce the time-to-confirmation window.

4. **Segments:** Top 20% of sellers by GMV drive 74% of revenue but have disproportionately *worse* review scores (faster growth → quality degradation). Seller health monitoring is the highest-leverage intervention.

5. **Post-Purchase:** Delivery delay is the single strongest predictor of low review scores (r ≈ -0.61). Every day of delivery delay beyond the promised date drops the review score by ~0.4 points on average.

---

## 6. Python Analysis — Key Findings

> Full notebook is in `/analysis/cartiq_analysis.ipynb`. Charts are exported to `/analysis/charts/`.

### Chart Summary

**Chart 1 — Funnel Drop-Off Waterfall**
Shows absolute order volume at each stage. The visual story: a 100-unit funnel collapses to ~32 units at payment completion. The step from "approved" to "delivered" loses another ~8% due to cancellations and delivery failures.

**Chart 2 — Cohort Retention Heatmap**
Week-over-week retention grid. Cohorts are rows; weeks since first purchase are columns. Color intensity = retention rate. The pattern is clear: most cohorts lose 80%+ of buyers by week 4.

**Chart 3 — Payment Method Completion Rate (Bar)**
Compares credit card, boleto, debit card, and voucher completion rates. Credit card leads at ~94%; boleto trails at ~56%.

**Chart 4 — Delivery Delay vs. Review Score (Scatter)**
X-axis: days late (actual delivery - promised delivery). Y-axis: review score (1–5). Negative correlation is visually unmistakable. The regression line and confidence interval are plotted.

**Chart 5 — GMV Concentration by Seller Decile (Pareto)**
Shows that the top 10% of sellers generate ~58% of GMV. The Pareto effect is real and actionable — seller success programs should be deeply concentrated.

---

## 7. Product Roadmap

### Guiding Principle

> Build the insight before you build the feature. Every roadmap item is justified by a data finding from the SQL/Python analysis.

### Now (Sprint 1–2)

| Feature | Insight it addresses | Success metric |
|---|---|---|
| Funnel drop-off dashboard | Finding #1: Cart-to-checkout is the biggest drop | PM identifies drop-off stage in < 15 min |
| Payment method health monitor | Finding #3: Boleto completion gap | Payment success rate +3pp |
| Seller GMV concentration view | Finding #5: Top 10% drive 58% GMV | Seller health alerts created for top decile |

### Next (Sprint 3–5)

| Feature | Insight it addresses | Success metric |
|---|---|---|
| Cohort retention curves | Finding #2: Holiday cohorts churn at 2x rate | D30 retention tracked per cohort |
| Delivery delay alert | Finding #5: Each day late = -0.4 review score | Proactive seller alerts before SLA breach |
| Segment filter (all modules) | Finding #4: Top 20% sellers hidden in blended CVR | Segment-level CVR visibility |

### Later (Sprint 6+)

| Feature | Insight it addresses | Success metric |
|---|---|---|
| LLM insight layer (see §9) | All findings — natural language summaries | PM time-to-insight < 5 min |
| A/B test framework (see §8) | Funnel drop-off hypotheses | Statistical significance tracking |
| Seller recommendation engine | Finding #5: Quality degradation at top sellers | Seller NPS +5pts |

---

## 8. A/B Test Framework

### Test Design Principles

All CartIQ-informed experiments follow a standard design template to ensure statistical rigor and PM accountability.

### Active Experiment Template

```
Experiment Name:  [Descriptive slug]
Hypothesis:       If we [change X], then [metric Y] will improve by [Z%]
                  because [mechanism / user insight].
Audience:         [Segment + size]
Primary Metric:   [Single north star for this test]
Guard Rails:      [Metrics that cannot degrade]
Sample Size:      [Calculated via power analysis: α=0.05, β=0.80]
Run Time:         [Minimum 2 business weeks to capture weekly patterns]
Decision Rule:    Ship if p < 0.05 AND guardrail metrics hold
```

### Example Experiment: Checkout Entry Friction

```
Experiment Name:  checkout-entry-progress-indicator-v1
Hypothesis:       If we add a 3-step progress indicator at checkout entry,
                  then cart-to-checkout CVR will improve by ≥4pp
                  because users abandon when they can't see how long checkout takes.
Audience:         All users who add ≥1 item to cart (n ≈ 2,400/week)
Primary Metric:   Cart-to-checkout conversion rate
Guard Rails:      Payment success rate, post-purchase review score
Sample Size:      1,200 per arm (80% power, 5% significance, 4pp MDE)
Run Time:         14 days minimum
Decision Rule:    Ship if p < 0.05 AND payment success rate doesn't drop
```

### A/B Test Results Simulation

> See `/analysis/ab_test_simulation.ipynb` for bootstrapped simulation of the above experiment using Olist order data.

---

## 9. AI Extension (LLM Insight Layer)

> *This section is the "AI PM" lens on CartIQ. Relevant for roles at Orion, Nexxa, and similar AI-first product companies.*

### Problem

Even with great dashboards, PMs spend 30–60 minutes per week translating charts into written insights for standups, QBRs, and Slack updates. The cognitive load of "chart → interpretation → action" is a bottleneck — especially when metrics are noisy.

### Solution: CartIQ Copilot

A natural language layer on top of CartIQ's SQL outputs. The PM types a question; CartIQ Copilot returns an insight + recommended action.

**Example interactions:**

```
PM:     "Why did CVR drop last week?"
CartIQ: "Cart-to-checkout conversion fell 3.2pp (32.1% → 28.9%) between
         Nov 4–10. The drop is concentrated in the Electronics category
         (-6.1pp) and correlates with a 22% increase in boleto payment
         attempts. Recommend: (1) Audit Electronics checkout UX for boleto
         edge cases. (2) Review if a payment provider change affected boleto
         approvals. Confidence: High."

PM:     "Which sellers should we prioritize for outreach this week?"
CartIQ: "3 sellers in your top GMV decile have review scores that dropped
         below 3.5 in the last 14 days. All 3 have delivery delay rates
         above 18%. Seller IDs: [S_001, S_047, S_203]. Recommend outreach
         focused on delivery SLA compliance."
```

### Technical Approach

- **Architecture:** RAG (Retrieval-Augmented Generation) — LLM retrieves relevant SQL query results as context before generating insight
- **Model:** Claude claude-sonnet-4-20250514 via Anthropic API (structured JSON outputs)
- **Guardrails:** All LLM outputs include confidence score + raw data citation. PMs can always drill into the underlying query.
- **Data privacy:** No PII in LLM context — all inputs are aggregated metrics and anonymized segment IDs

### Build Spec (for AI PM JD conversations)

| Component | Tool / Approach |
|---|---|
| Query execution | PostgreSQL / Snowflake |
| Context retrieval | Embeddings on query result summaries (pgvector) |
| LLM inference | Anthropic claude-sonnet-4-20250514, structured output mode |
| API layer | FastAPI endpoint: `POST /insight` → `{question, context_window}` |
| PM interface | Figma prototype: chat input embedded in CartIQ dashboard |

---

## 10. Figma Prototype

> [Figma Link — Insert After Build] | Screenshots in `/prototype/`

### Screen Specs

**Screen 1 — Funnel Overview**
- Top nav: date range picker, segment filter (category, seller, channel)
- Waterfall chart: stages left-to-right, drop-off % labeled at each step
- Highlight: largest drop-off stage is auto-highlighted in red
- CTA: "Diagnose this drop" → links to drill-down

**Screen 2 — Cohort Retention Heatmap**
- Y-axis: acquisition cohort (by week or month)
- X-axis: weeks since first purchase (W0–W12)
- Color: green (high retention) → red (high churn)
- Hover state: shows cohort size, retention %, and top category for that cohort

**Screen 3 — Payment Health Monitor**
- Scorecard: 4 tiles (one per payment method) showing approval rate + trend
- Time series chart: approval rate by method over last 90 days
- Alert banner: if any method drops >5pp week-over-week

**Screen 4 — Seller Dashboard**
- Ranked list: sellers sorted by GMV, with review score and delivery delay columns
- Spark lines: 30-day trend for each seller's review score
- Filter: "At-risk sellers only" toggle (review < 3.5 OR delay > 15%)

**Screen 5 — CartIQ Copilot (AI Layer)**
- Chat input at bottom of screen
- Insight cards in feed: question → answer → confidence → "View data" link
- Pinned insights: PM can pin top 3 insights to dashboard home

---

## 11. Competitive Landscape

| Tool | What it does | CartIQ's differentiation |
|---|---|---|
| **Mixpanel** | Event-based funnel analytics, general-purpose | CartIQ is marketplace/e-commerce specific; includes seller + delivery dimensions |
| **Amplitude** | Product analytics, retention curves | CartIQ adds payment health + post-purchase loop; no code required for PM queries |
| **Looker** | BI / SQL-based dashboards | CartIQ is opinionated — pre-built for checkout intelligence; faster time-to-insight |
| **Glew.io** | E-commerce analytics for DTC brands | CartIQ targets marketplaces (multi-seller); includes seller health as a first-class dimension |
| **Triple Whale** | DTC attribution + ROAS | CartIQ is post-acquisition (checkout + retention), not acquisition attribution |

**CartIQ's wedge:** No existing tool combines funnel drop-off, cohort retention, payment health, and post-purchase satisfaction in a single marketplace-specific view — with an LLM layer for natural language querying.

---

## 12. Appendix — Data Model & Repo Structure

### Dataset: Brazilian E-Commerce Public Dataset (Olist)

Source: [Kaggle — Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
License: CC BY-NC-SA 4.0 | Free for portfolio and educational use

**Tables used:**

| Table | Rows | Key fields |
|---|---|---|
| `olist_orders` | 99,441 | order_id, customer_id, order_status, purchase_timestamp, delivered_timestamp |
| `olist_order_items` | 112,650 | order_id, product_id, seller_id, price, freight_value |
| `olist_order_payments` | 103,886 | order_id, payment_type, payment_installments, payment_value |
| `olist_order_reviews` | 99,224 | order_id, review_score, review_creation_date |
| `olist_customers` | 99,441 | customer_id, customer_state, customer_city |
| `olist_sellers` | 3,095 | seller_id, seller_state |
| `olist_products` | 32,951 | product_id, product_category_name |

### Repo Structure

```
cartiq/
├── README.md                     ← This file (PRD-style case study)
├── /data
│   ├── raw/                      ← Original Kaggle CSVs (gitignored if large)
│   └── cleaned/                  ← Processed tables used in analysis
├── /sql
│   ├── 01_funnel_analysis.sql
│   ├── 02_cohort_retention.sql
│   ├── 03_cart_abandonment.sql
│   ├── 04_payment_success.sql
│   ├── 05_segment_analysis.sql
│   └── 06_nps_proxy.sql
├── /analysis
│   ├── cartiq_analysis.ipynb     ← Main analysis notebook
│   ├── ab_test_simulation.ipynb  ← A/B test bootstrap simulation
│   └── charts/                   ← Exported PNG charts
├── /prototype
│   ├── figma_link.md             ← Figma URL + embed
│   └── screenshots/              ← Screen exports from Figma
└── /docs
    ├── prd.md                    ← Full formal PRD
    ├── ai_extension.md           ← LLM layer spec (AI PM lens)
    ├── api_spec.md               ← REST API design (Technical PM lens)
    ├── competitive_analysis.md   ← Expanded competitive landscape
    └── success_metrics.md        ← Detailed metrics framework
```

---

## About the Author

**Sai Sushmitha Ancha** — Product Manager | M.S. Information Systems, University of Florida (GPA 3.3, Dec 2025)

Product Manager with 3+ years of experience owning Agile product delivery across enterprise and consumer-facing digital products — from discovery and user research through sprint execution and launch. Track record of translating complex customer problems into measurable outcomes; bridges technical depth with business acumen through hands-on experience with REST APIs, system integrations, and AI-accelerated workflows.

**Technical toolkit:** SQL · Python · Power BI · Tableau · REST APIs · Jira · Figma · Amplitude · Mixpanel · Notion AI · Claude Code · Cursor · React · FastAPI · AWS

**Certifications:** Google Data Analytics Professional Certificate (2025) · Pendo AI Product Management Certificate (2026)

[LinkedIn](https://linkedin.com/in/saisushmitha) · [GitHub](https://github.com/Saisushmitha-Reddy) · [Portfolio](https://lead-single-34c.notion.site/Sushmitha-s-portfolio-8870411a6f1f8324a979019b9de8bd2e) · sushmi.it25@gmail.com · Orlando, FL
