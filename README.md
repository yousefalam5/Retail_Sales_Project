# Retail Store Sales Dashboard

**An interactive Excel dashboard for exploring retail transaction performance.** The project combines a Power Query cleaning workflow, six PivotTables, four PivotCharts, five connected slicers, and filter-responsive KPI summaries.

> **Quick start:** Open [the Excel dashboard](./Retail_Sales_Dashboard.xlsx) in desktop Excel. Use the five slicers on the left side of the Dashboard sheet; scroll down in that panel to reach every filter.

## Contents

- [Project overview](#project-overview)
- [Data flow and workbook connections](#data-flow-and-workbook-connections)
- [Dashboard guide](#dashboard-guide)
- [Workbook map](#workbook-map)
- [Data preparation](#data-preparation)
- [Refresh instructions](#refresh-instructions)
- [Project files](#project-files)

## Project overview

| Measure | Current snapshot |
| --- | ---: |
| Source transactions | 12,575 |
| Transactions retained for analysis | 11,971 |
| Retention rate | 95.2% |
| Date coverage | 1 Jan 2022–18 Jan 2025 |

The 2025 results cover January 1–18 only, so 2025 is a partial year. Values below reflect the workbook's current, unfiltered snapshot; slicer selections update the dashboard.

## Data flow and workbook connections

The diagram shows how the source data moves through the project. The workbook uses the embedded-table query by default. The CSV query is a separate alternative for loading the supplied CSV file.

![Retail sales project data flow](./Retail_Sales_Data_Flow.svg)

```mermaid
flowchart LR
    CSV["retail_store_sales.csv<br/>12,575 source rows"] --> CSVQ["CSV Power Query"]
    RAW["tbl_RawSales<br/>inside the workbook"] --> WBQ["Workbook Power Query"]
    CSVQ --> CLEAN["Clean_Retail_Sales<br/>11,971 transactions"]
    WBQ --> CLEAN
    CLEAN --> PIVOT["Pivot_Analysis<br/>6 PivotTables"]
    CLEAN --> QUALITY["Data_Quality_Report"]
    FILTERS["5 slicers<br/>Year · Store Channel · Payment Method<br/>Discount Applied · Product Category"] --> PIVOT
    PIVOT --> DASH["Dashboard<br/>5 KPI cards · 4 PivotCharts<br/>3 filter-responsive highlights"]
```

All five slicers are connected to all six PivotTables. The PivotTables feed the dashboard charts and summary cards; the slicers filter those shared PivotTable results together.

## Dashboard guide

### Filters

| Slicer | Workbook field | What it filters |
| --- | --- | --- |
| Year | Year | Calendar year |
| Store Channel | Location | In-store or online sales |
| Payment Method | Payment Method | Cash, card, or digital wallet |
| Discount Applied | Discount Applied | Yes, no, or unknown |
| Product Category | Category | Product category |

### KPIs and analysis

- **KPI cards:** Total revenue, transaction count, units sold, average order value, and data retention.
- **PivotCharts:** Monthly revenue trend, revenue by product category, revenue share by channel, and revenue by payment method.
- **Filter-responsive highlights:** Top product category, strongest month, and average units per transaction.

The headline measures are calculated as follows: average order value = revenue ÷ transactions; data retention = cleaned transactions ÷ source transactions; average units per transaction = units sold ÷ transactions.

## Workbook map

| Sheet | Purpose |
| --- | --- |
| `Dashboard` | KPI cards, slicers, charts, and filter-responsive highlights |
| `Clean_Sales_Data` | Cleaned transaction table used for analysis |
| `Pivot_Analysis` | Six PivotTables connected to the dashboard visuals and slicers |
| `Data_Quality_Report` | Data-quality checks and cleaning summary |
| `Raw_Dirty_Data` | Original source table, `tbl_RawSales` |

## Data preparation

The Power Query workflow standardizes data types and text, removes duplicate transaction IDs, recovers missing unit prices from transaction totals and quantities when possible, fills missing item names from matching category/price records, standardizes discount values, and adds year, quarter, month, and year-month fields. Rows are retained only when both Quantity and Total Spent are present. In this source file, 604 rows are missing both fields; the remaining 11,971 transactions are retained.

## Refresh instructions

1. Extract the ZIP to a local folder and open `Retail_Sales_Dashboard.xlsx` in desktop Excel.
2. If prompted, allow the workbook's data connection when you trust the file location.
3. Select **Data → Refresh All** to refresh the Power Query output and PivotTables.
4. Use the Dashboard slicers to explore the results. Scroll down the left filter panel to see all five slicers.

The workbook query reads `tbl_RawSales` from the workbook itself. The standalone CSV query reads `retail_store_sales.csv`; if Power Query cannot resolve the relative path, edit its `File.Contents` argument to the full path of the extracted CSV file.

## Project files

| File | Description |
| --- | --- |
| [Excel dashboard](./Retail_Sales_Dashboard.xlsx) | Interactive workbook with the dashboard, source data, Power Query output, PivotTables, charts, and slicers |
| [Source data](./retail_store_sales.csv) | Original 12,575-row CSV dataset |
| [Workbook Power Query](./Clean_Retail_Sales_From_Workbook.pq) | M query that reads the embedded `tbl_RawSales` table |
| [CSV Power Query](./Clean_Retail_Sales_From_CSV.pq) | M query for loading the CSV as a separate source |
| [Data-flow diagram](./Retail_Sales_Data_Flow.svg) | Vector diagram of the source-to-dashboard connections |

---

*Retail Store Sales Dashboard · Excel and Power Query project*
