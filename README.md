# AnyCompany Café — Clickstream Analytics Pipeline

A real-time log analytics pipeline built on AWS to capture, transform, and
visualize website clickstream data for a fictional café business, using
**Amazon EC2, the CloudWatch agent, CloudWatch Logs Insights, and Amazon S3**.

This was a **team capstone project** (4 members) for the **AWS Academy Data
Engineering** course. This repo documents the architecture, queries, and
results, with a focus on the parts I personally built.

> **My contribution:** CloudWatch agent setup & JSON log configuration, IAM
> role / security group configuration, the dashboard's geolocation widgets,
> and the project report & architecture diagram. Query design, EC2/Cloud9
> environment setup, and log simulation were shared across the team — see
> the full report in `docs/Cafe-Project-Report.pdf` for the complete
> breakdown of phases.

---

## Overview

AnyCompany Café sells coffee and desserts through its website and wants to
understand customer behavior — which pages get visited, who actually
purchases, and where visitors are geographically located — to decide where
to invest and where to open new locations.

The pipeline captures every click on the café's site in real time, ships it
to a centralized logging service, analyzes it with a query language built
for log data, visualizes the results on a live dashboard, and archives raw
logs to S3 for further SQL-based analysis.

---

## Architecture

![Architecture diagram](cafe-clickstream-pipeline/architecture/architecture-diagram.png)

**Flow:**
1. Website visitors hit the café site, served by Apache/PHP on a **Cloud9 EC2 instance** (public subnet, Lab VPC).
2. The **CloudWatch agent**, running under the `CafeRole` IAM role, tails the JSON-formatted `access_log` / `error_log` and ships them to **CloudWatch Logs** (`apache/access`, `apache/error` log groups).
3. **CloudWatch Logs Insights** queries the log data to answer specific questions (menu visitors, purchasers, geographic breakdowns).
4. A **CloudWatch dashboard** (`cafe-dashboard`) visualizes the geolocation queries as pie, table, and bar widgets for the business owner.
5. The log file is also copied to **Amazon S3** for archival and future SQL querying (e.g. via Athena).

---

## What I built

- **CloudWatch agent & JSON logging**: Installed and configured the CloudWatch agent on the Cloud9 instance, and reformatted Apache's `httpd.conf` so access and error logs are emitted in JSON — a requirement for CloudWatch Logs Insights to query individual fields like `request`, `remoteIP`, `city`, and `region`. Verified the pipeline end-to-end by tailing the log, generating test traffic, and confirming entries appeared in the CloudWatch console.
- **IAM & security configuration**: Set up the `CafeRole` IAM role (scoped to Systems Manager, S3, and CloudWatch access) and configured the EC2 security group to allow the inbound HTTP traffic needed for the site to be reachable.
- **Dashboard geolocation widgets**: Built two of the four `cafe-dashboard` widgets — the pie charts showing which cities and regions generate the most menu visits and orders — using Logs Insights queries against the geolocation-enabled log data.
- **Project report & architecture diagram**: Authored the written project report and produced the architecture diagram documenting the full pipeline design, used both for grading submission and as the reference architecture in this repo.

---

## Key results

| Metric | Value |
|---|---|
| Menu visitors (`/cafe/menu.php`) | 49,784 |
| Purchasers (`/cafe/processOrder.php`) | 37,269 |
| Menu visitors who did not purchase | 12,515 |
| **Conversion rate** | **74.86%** |

Plus geographic breakdowns (top cities/regions by visits and by orders) —
see `queries/logs_insights_queries.sql` for the exact query definitions.

---

## Repository structure

```
cafe-clickstream-pipeline/
├── architecture/
│   └── architecture-diagram.png       # Full pipeline architecture
├── queries/
│   └── logs_insights_queries.sql      # All Logs Insights + dashboard queries
├── cost-estimate/
│   └── cost_summary.md                # AWS Pricing Calculator estimate
└── docs/
    ├── cloudwatch_agent_setup.md      # Agent install + JSON log config steps
    ├── Cafe-Project-Report.pdf        # Full team report
    └── Cafe-Architecture.pdf          # Original architecture PDF
```

---

## Cost planning

The team estimated running cost *before* building, using the AWS Pricing
Calculator: **~$40/month (~$483/year)** on On-Demand pricing, with EC2
compute as the dominant cost driver. Full breakdown in
`cost-estimate/cost_summary.md`.

---

## Key learnings

- **Structured logging is a prerequisite, not a nice-to-have.** CloudWatch Logs Insights can't query fields out of unstructured text — reformatting Apache's log output to JSON was what actually made the analysis possible, not the CloudWatch setup itself.
- **Scoping IAM permissions early avoids rework later.** Building `CafeRole` with only the specific permissions the pipeline needed (rather than a broad role) meant no surprises when wiring up S3 and CloudWatch access.
- **Cost estimation before building changes design decisions.** Knowing EC2 was going to dominate the bill going in shaped later conversations about instance sizing and idle-time shutdown, rather than being a surprise after the fact.

---

## Tech stack

`Amazon EC2` · `AWS Cloud9` · `Amazon CloudWatch` (Logs, Logs Insights,
Dashboards) · `Amazon S3` · `AWS IAM` · `Apache/PHP` · `AWS Pricing
Calculator`
