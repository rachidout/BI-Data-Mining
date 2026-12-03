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

## Development Environment & Prerequisites

Both contributors must install and test the complete toolchain, regardless of their assigned tasks. Use compatible versions and record the exact installed builds before starting integration.

### System requirements

- 64-bit Windows supported by the selected tools (Windows 11 recommended).
- 16 GB RAM recommended and sufficient free disk space.
- GitHub account, repository access for pushing changes, internet connection and local installation permissions.

### Required software

| Software | Target version / configuration | Download |
|---|---|---|
| Git for Windows | Stable | [Official download](https://git-scm.com/download/win) |
| SQL Server Database Engine | 2025 Standard Developer (development and testing) | [Microsoft](https://www.microsoft.com/en-us/sql-server/sql-server-downloads) |
| SQL Server Management Studio (SSMS) | 22.x; include Business Intelligence / Analysis Services management components | [Microsoft Learn](https://learn.microsoft.com/en-us/ssms/install/install) |
| Eclipse Temurin JDK | 11 x64 for legacy Talend; verify compatibility with the course build | [Adoptium](https://adoptium.net/temurin/releases/?version=11) |
| Talend Open Studio for Data Integration | 8.0.1, build 20211109_1610 | Original trusted course archive shared separately |
| Visual Studio Community | 2026 | [Microsoft](https://visualstudio.microsoft.com/downloads/) |
| SQL Server Data Tools (SSDT) | Data storage and processing workload, compatible with VS 2026 | [Microsoft Learn](https://learn.microsoft.com/en-us/sql/ssdt/download-sql-server-data-tools-ssdt) |
| SQL Server Analysis Services (SSAS) | 2025 Standard Developer, Multidimensional and Data Mining Mode | [Installation guide](https://learn.microsoft.com/en-us/sql/analysis-services/instances/install-windows/install-analysis-services) |
| Microsoft Analysis Services Projects | Extension compatible with VS 2026; multidimensional project template required | [Visual Studio Marketplace](https://marketplace.visualstudio.com/items?itemName=ProBITools.MicrosoftAnalysisServicesModelingProjects2022) |
| Weka | Stable 3.8.x release, Windows x64 with bundled JVM; agree on the same build | [Weka Wiki](https://waikato.github.io/weka-wiki/downloading_weka/) |
| Power BI Desktop | 64-bit; same release/build on both PCs | [Microsoft Learn](https://learn.microsoft.com/en-us/power-bi/fundamentals/desktop-get-the-desktop) |

Optional: [GitHub CLI](https://cli.github.com/) and Microsoft Excel for OLAP exploration. SSIS and SSRS are not required for the planned workflow.

### Installation and verification

1. Install Git, configure your own Git identity and clone the repository.
2. Install SQL Server Database Engine and SSMS with Analysis Services support. Test the local SQL connection. Enable TCP/IP if required for Talend JDBC and record the port.
3. Install a compatible JDK and extract the original Talend archive outside the repository. Verify Talend starts, install the required JDBC driver, and test SQL Server connectivity.
4. Install Visual Studio with SSDT and the Analysis Services Projects extension. Verify the multidimensional project template.
5. Install SSAS in multidimensional mode as a named instance (suggested: SSAS). Add your own Windows account as an SSAS administrator. Test the SSAS connection in SSMS.
6. Install Weka with its bundled JVM and load a synthetic CSV/ARFF dataset.
7. Install Power BI Desktop and test its SQL Server connection.

Talend Open Studio is discontinued; use the trusted course archive rather than unofficial modified installers. Existing SQL Server installations do not need to be removed. Evaluation editions are temporary; plan a supported migration before expiry if necessary.

### Shared configuration (proposed)

| Setting | Convention |
|---|---|
| SQL Server host | `localhost` |
| Database Engine instance | `MSSQLSERVER` (default) |
| SQL Server TCP port | `1433` where available |
| SSAS server | `localhost\SSAS` |
| SSAS mode | Multidimensional |
| OLTP database | `EduPulseOLTP` |
| Data Warehouse | `EduPulseDW` |
| Text encoding | UTF-8 |
| Date format | YYYY-MM-DD |
| Main branch | `main` |
| Development branches | `feature/*`, `docs/*`, `fix/*` |

Database names and connection conventions are proposed until the models are validated. Local paths, credentials and instance names may differ; parameterize connections and never commit secrets or real student records.

### Getting started

```bash
git clone https://github.com/rachidout/BI-Data-Mining.git
cd BI-Data-Mining
```

Cloning the public repository does not require collaborator access; pushing to it does. Work on dedicated branches and integrate through Pull Requests.

### Environment readiness checklist

Each contributor should complete every check independently. Empty boxes indicate verification is still to be recorded, not necessarily that the software is missing.

| Verification | Rachid | Amine |
|---|---|---|
| Git and GitHub access verified | ☐ | ☐ |
| SQL Server and SSMS connection successful | ☐ | ☐ |
| SSMS Analysis Services support installed | ☐ | ☐ |
| JDK and Talend installed; JDBC connection tested | ☐ | ☐ |
| Visual Studio, SSDT and multidimensional template verified | ☐ | ☐ |
| SSAS service running; multidimensional connection tested | ☐ | ☐ |
| Weka installed and sample dataset loaded | ☐ | ☐ |
| Power BI Desktop installed and SQL connection tested | ☐ | ☐ |
| Exact builds and JDBC driver version compared | ☐ | ☐ |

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
