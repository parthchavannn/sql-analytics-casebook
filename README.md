# SQL Analytics Casebook (MySQL)

This repo contains 10 business analytics questions with MySQL queries on the **Northwind dataset**. Topics: orders, churn, retention, cohorts, funnels.

## Structure
- /sql : SQL queries grouped by theme
- /findings : Place your query outputs + commentary here
- /img : Optional charts

## How to Run
1. Load Northwind MySQL database
2. Run `00_views_setup.sql`
3. Run analysis queries in order
4. Export results into Findings.md and charts into /img

## Topics Covered
1. Monthly revenue trends
2. Top customers
3. Top products
4. AOV by month & country
5. Cohort retention
6. Rolling 90-day retention
7. Churn rate
8. RFM segmentation
9. CLV proxy
10. Order funnel (Placed → Shipped)
