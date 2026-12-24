# Gold Dimensional Data Model

## Overview

The Gold warehouse uses a dimensional data model
designed for expense analytics and departmental
budget monitoring.

## Fact Tables

| Table | Grain |
|---|---|
| fact_expense | One row per expense claim |
| fact_budget | One row per department per month |

## Dimension Tables

- dim_employee
- dim_department
- dim_category
- dim_vendor
- dim_date

## Data Model

```mermaid
erDiagram
    DIM_EMPLOYEE ||--o{ FACT_EXPENSE : relates
    DIM_DEPARTMENT ||--o{ FACT_EXPENSE : relates
    DIM_CATEGORY ||--o{ FACT_EXPENSE : relates
    DIM_VENDOR ||--o{ FACT_EXPENSE : relates
    DIM_DATE ||--o{ FACT_EXPENSE : expense_date
    DIM_DEPARTMENT ||--o{ FACT_BUDGET : relates
    DIM_DATE ||--o{ FACT_BUDGET : month_date
```

## Modeling Principles

- Clearly defined fact table grain.
- One-to-many dimension relationships.
- Shared department and date dimensions.
- Single-direction semantic model filtering.
- Separate expense and budget facts.
- No direct fact-to-fact relationships.

Budget analysis uses the department-month grain
to avoid incorrect allocation and double counting.
