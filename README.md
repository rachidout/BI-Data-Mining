# BI-Data-Mining

## Overview

A Business Intelligence and Data Mining project focused on employee absenteeism in an enterprise. The system centralizes and analyzes absence data to support productivity, work organization and human resources decision-making.

The project follows the official BI & Data Mining assignment: design and implement the operational database `AbsenceDB`, construct a relational OLAP (R-OLAP) data warehouse, implement ETL mappings, create dashboards, and apply K-Means clustering to historical employee absence data.

## Objectives

- Design and implement `AbsenceDB` based on the five entities in the assignment: Employe, Ville, Categorie, Demande_Absence and Detail_Absence.
- Propose a conceptual data warehouse model and translate it into an R-OLAP schema.
- Implement exactly three dimension tables and one fact table; their grain, attributes and measures must be validated during modeling.
- Define and implement ETL mappings with Talend.
- Create dashboards with Power BI (Excel is an alternative permitted by the assignment).
- Apply K-Means to historical data to group employees by low, moderate and high absenteeism rates.
- Optionally extend the R-OLAP implementation with an SSAS multidimensional cube and MDX queries.

## Key Performance Indicator

**Absenteeism rate (%) = (Total days of absence / Total theoretical working days) × 100**

The numerator and denominator must cover the same employee population and period. Define the working-day calendar, applicable absence statuses, and treatment of partial/overlapping absences during requirements analysis. The supplied operational diagram does not explicitly specify a theoretical working-day measure; the team must document how it will be derived or supplied. A zero denominator must not be reported as a zero absenteeism rate.

The three K-Means groups are interpreted by ordering their centroid rates; thresholds are not prescribed by the assignment. Results are exploratory and must not be used to make individual employment decisions.

## Architecture

```mermaid
flowchart TD
    A[AbsenceDB - SQL Server] --> B[ETL - Talend]
    B --> C[R-OLAP Data Warehouse]
    C --> E[Employee absenteeism dataset]
    E --> K[K-Means - Weka]
    C --> G[Power BI Dashboards]
    C -. Optional .-> D[OLAP - SSAS]
    D -. Optional .-> F[MDX Analysis]
```

## Technology Stack

| Technology | Purpose |
|---|---|
| SQL Server | Database and Data Warehouse |
| Talend Open Studio | ETL processes |
| SSAS | Optional multidimensional OLAP extension |
| MDX | Optional multidimensional queries |
| Power BI | Dashboards and visualization |
| Weka | Data Mining |
| Git and GitHub | Version control and collaboration |

## Development Environment & Prerequisites

Both contributors should install and test the shared toolchain, regardless of their assigned tasks. SQL Server, SSMS, Git, Talend with its compatible JDK, Weka and Power BI are the selected core tools. SSAS, Visual Studio, SSDT and the Analysis Services extension are shared optional OLAP tools, not mandatory deliverables in the official assignment. Use compatible versions and record exact installed builds before integration.

### System requirements

- 64-bit Windows supported by the selected tools (Windows 11 recommended).
- 16 GB RAM recommended and sufficient free disk space.
- GitHub account, repository access for pushing changes, internet connection and local installation permissions.

### Shared software (core and optional OLAP extension)

| Software | Target version / configuration | Download |
|---|---|---|
| Git for Windows | Stable | [Official download](https://git-scm.com/download/win) |
| SQL Server Database Engine | 2025 Standard Developer (development and testing) | [Microsoft](https://www.microsoft.com/en-us/sql-server/sql-server-downloads) |
| SQL Server Management Studio (SSMS) | 22.x; include Business Intelligence / Analysis Services components if using SSAS | [Microsoft Learn](https://learn.microsoft.com/en-us/ssms/install/install) |
| Eclipse Temurin JDK | 11 x64 for legacy Talend; verify compatibility with the course build | [Adoptium](https://adoptium.net/temurin/releases/?version=11) |
| Talend Open Studio for Data Integration | 8.0.1, build 20211109_1610 | Original trusted course archive shared separately |
| Visual Studio Community (optional OLAP) | 2026 | [Microsoft](https://visualstudio.microsoft.com/downloads/) |
| SQL Server Data Tools (SSDT, optional OLAP) | Data storage and processing workload, compatible with VS 2026 | [Microsoft Learn](https://learn.microsoft.com/en-us/sql/ssdt/download-sql-server-data-tools-ssdt) |
| SQL Server Analysis Services (SSAS, optional OLAP) | 2025 Standard Developer, Multidimensional and Data Mining Mode | [Installation guide](https://learn.microsoft.com/en-us/sql/analysis-services/instances/install-windows/install-analysis-services) |
| Microsoft Analysis Services Projects (optional OLAP) | Extension compatible with VS 2026; multidimensional project template required | [Visual Studio Marketplace](https://marketplace.visualstudio.com/items?itemName=ProBITools.MicrosoftAnalysisServicesModelingProjects2022) |
| Weka | Stable 3.8.x release, Windows x64 with bundled JVM; agree on the same build | [Weka Wiki](https://waikato.github.io/weka-wiki/downloading_weka/) |
| Power BI Desktop | 64-bit; same release/build on both PCs | [Microsoft Learn](https://learn.microsoft.com/en-us/power-bi/fundamentals/desktop-get-the-desktop) |

Optional: [GitHub CLI](https://cli.github.com/) and Microsoft Excel for OLAP exploration. SSIS and SSRS are not required for the planned workflow.

### Installation and verification

1. Install Git, configure your own Git identity and clone the repository.
2. Install SQL Server Database Engine and SSMS; include Analysis Services support for the optional OLAP extension. Test the local SQL connection. Enable TCP/IP if required for Talend JDBC and record the port.
3. Install a compatible JDK and extract the original Talend archive outside the repository. Verify Talend starts, install the required JDBC driver, and test SQL Server connectivity.
4. Optional OLAP extension: install Visual Studio with SSDT and the Analysis Services Projects extension. Verify the multidimensional project template.
5. Optional OLAP extension: install SSAS in multidimensional mode as a named instance (suggested: SSAS). Add your own Windows account as an SSAS administrator. Test the SSAS connection in SSMS.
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
| OLTP database (required by assignment) | `AbsenceDB` |
| Data Warehouse (proposed) | `AbsenceDW` |
| Text encoding | UTF-8 |
| Date format | YYYY-MM-DD |
| Main branch | `main` |
| Development branches | `feature/*`, `docs/*`, `fix/*` |

The operational database name is specified by the assignment; the warehouse name and connection conventions are proposed until validated. Local paths, credentials and instance names may differ; parameterize connections and never commit secrets or real employee records.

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
| SSMS Analysis Services support installed (optional OLAP) | ☐ | ☐ |
| JDK and Talend installed; JDBC connection tested | ☐ | ☐ |
| Visual Studio, SSDT and multidimensional template verified (optional OLAP) | ☐ | ☐ |
| SSAS service running; multidimensional connection tested (optional OLAP) | ☐ | ☐ |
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

- [ ] Requirements analysis (documented; team validation pending)
- [x] AbsenceDB relational database design and implementation
- [ ] Conceptual warehouse modeling and R-OLAP schema (documented; team validation pending)
- [x] Data Warehouse implementation (3 dimensions, 1 fact table)
- [x] Talend ETL mappings and loading
- [ ] SQL validation and absenteeism KPI calculation (ETL checks completed; further analysis pending)
- [ ] Power BI dashboard development
- [ ] Historical data preparation and K-Means clustering (3 groups)
- [ ] Optional SSAS cube and MDX analysis
- [ ] Integration and testing
- [ ] Final documentation

## Collaboration

The project follows a feature-based Git workflow. Each contributor develops features in dedicated branches and integrates changes through Pull Requests.

## Data Privacy

Only synthetic or appropriately anonymized datasets will be included in this public repository. Database credentials and sensitive employee or HR information must not be committed.

## Academic Context

- Institution: Faculty of Sciences, Agadir — Ibn Zohr University
- Program: Master's in Software Engineering
- Module: Business Intelligence and Data Mining
- Academic Year: 2026–2027

## Project Status

Under development.
