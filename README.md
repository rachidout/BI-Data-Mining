# BI-Data-Mining

## Overview

A Business Intelligence and Data Mining project focused on student attendance analytics, absenteeism patterns, and academic decision support.

The project aims to transform operational academic data into meaningful insights through data warehousing, ETL processes, multidimensional analysis, data mining, and interactive dashboards.

## Objectives

- Design a relational database for student attendance management.
- Build a dimensional Data Warehouse.
- Develop automated ETL pipelines.
- Create multidimensional OLAP cubes.
- Analyze academic data using SQL and MDX queries.
- Identify attendance patterns using data mining techniques.
- Develop interactive dashboards and key performance indicators.

## Architecture

```mermaid
flowchart TD
    A[Operational Database] --> B[ETL - Talend]
    B --> C[Data Warehouse - SQL Server]
    C --> D[OLAP - SSAS]
    C --> E[Data Mining - Weka]
    D --> F[MDX Analysis]
    C --> G[Power BI Dashboards]
```

## Technology Stack

| Technology | Purpose |
|---|---|
| SQL Server | Database and Data Warehouse |
| Talend Open Studio | ETL processes |
| SSAS | Multidimensional OLAP cubes |
| MDX | Multidimensional queries |
| Power BI | Dashboards and visualization |
| Weka | Data Mining |
| Git and GitHub | Version control and collaboration |

## Repository Structure

```text
BI-Data-Mining/
├── database/
│   ├── oltp/
│   └── dwh/
├── datasets/
├── etl/
├── olap/
├── mdx/
├── data-mining/
├── dashboard/
├── docs/
├── .gitignore
└── README.md
```

## Project Roadmap

- [ ] Requirements analysis
- [ ] Relational database design
- [ ] Dimensional modeling
- [ ] Data Warehouse implementation
- [ ] ETL development
- [ ] OLAP cube implementation
- [ ] SQL and MDX analysis
- [ ] Data Mining
- [ ] Dashboard development
- [ ] Integration and testing
- [ ] Final documentation

## Collaboration

The project follows a feature-based Git workflow. Each contributor develops features in dedicated branches and integrates changes through Pull Requests.

## Data Privacy

Only synthetic or appropriately anonymized datasets will be included in this public repository. Database credentials and sensitive academic information must not be committed.

## Academic Context

- Institution: Faculty of Sciences, Agadir — Ibn Zohr University
- Program: Master's in Software Engineering
- Module: Business Intelligence and Data Mining
- Academic Year: 2026–2027

## Project Status

Under development.