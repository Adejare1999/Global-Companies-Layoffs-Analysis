# Global Companies Layoffs Analysis

An end-to-end data analytics portfolio project exploring company layoffs across countries, industries, funding stages, and time. It uses **MySQL 8.0** for data cleaning and exploratory data analysis (EDA), and **Microsoft Power BI** for dashboard reporting.

## Dashboard Preview

![Global Layoffs Analysis Dashboard](Screenshots/global_layoffs_dashboard.png)

## Project Objectives
- Clean and standardize the layoffs dataset.
- Identify and remove duplicate records while preserving the original source table.
- Handle missing and blank values using documented rules.
- Explore layoffs by company, industry, country, funding stage, year, and month.
- Present findings in an interactive Power BI dashboard.

## Tools
- MySQL 8.0 and MySQL Workbench
- Microsoft Power BI Desktop
- SQL and CSV

## Repository Structure
```text
Global-Companies-Layoffs-Analysis/
├── Dataset/companies_world_layoffs.csv
├── PowerBI/Global_Layoffs_Analysis.pbix
├── Screenshots/global_layoffs_dashboard.png
├── SQL/layoffs_data_cleaning_and_eda.sql
├── .gitignore
├── LICENSE
└── README.md
```

## Dataset Overview
The supplied CSV contains **1,995 rows** and **9 columns**: `company`, `location`, `industry`, `total_laid_off`, `percentage_laid_off`, `date`, `stage`, `country`, and `funds_raised_millions`.

Basic checks on the supplied raw CSV show:
- 51 distinct non-null countries
- 30 distinct non-null industry labels
- 1,633 distinct company names
- 383,659 total in `total_laid_off` (null values are ignored by the sum)

These are raw CSV figures, not guaranteed final cleaned-table or dashboard figures. Cleaning rules and filters can change counts.

## How to Run the SQL Script
1. Install MySQL 8.0 and open MySQL Workbench.
2. Create or select a database for the project.
3. Import `Dataset/companies_world_layoffs.csv` into a table named `layoffs`.
4. Ensure the imported columns match the nine source columns above. The script expects the `date` values to be stored as text in `YYYY-MM-DD` format before conversion.
5. Open `SQL/layoffs_data_cleaning_and_eda.sql` in MySQL Workbench.
6. Review the script and execute it in order.
7. The script creates `layoffs_staging` and performs cleaning and EDA on that staging table. The original `layoffs` table is preserved.

**Important:** Back up your database first. The script drops and recreates `layoffs_staging` if it already exists. It does not drop the original `layoffs` table.

## Power BI Dashboard
Open `PowerBI/Global_Layoffs_Analysis.pbix` using Power BI Desktop. The dashboard includes summary KPIs, layoffs by stage and year, top industries, top countries, top companies, and a detailed summary table.

## Validation Notes
Before publishing final conclusions, validate these Power BI measures:
- Use `DISTINCTCOUNT(company)` for a KPI intended to show distinct companies, rather than a row count.
- For maximum/minimum daily layoffs, first sum layoffs per date, then take the maximum/minimum daily total. A simple maximum/minimum of `total_laid_off` finds the largest/smallest source record, not necessarily a daily total.
- Reconcile the industry count: the supplied raw CSV contains 30 distinct non-null industry labels, while the dashboard screenshot displays 31. Check whether the dashboard includes a blank/unknown category or uses a different cleaned dataset or filter context.
- Confirm report filters and date ranges are consistent with the figures in the dashboard.

## Dashboard Figures Shown
The screenshot displays 383,659 total employees laid off, 51 countries, 31 industries affected, and a date range from March 11, 2020 to March 6, 2023. These are dashboard-displayed values and should be validated against the final cleaned data and Power BI measures before being treated as definitive findings.

## Limitations
- The dataset reflects the records supplied in the CSV; it should not be interpreted as a complete census of every company layoff worldwide.
- Missing layoff values may limit totals and comparisons.
- Company names, industry classifications, and reporting dates may contain inconsistencies or incomplete information.
- Layoff totals are not the same as the number of affected companies.

## Author
Shamsudeen Bashir

## License and Dataset Notice
The project code and documentation are provided under the MIT License. The dataset may be subject to the original provider's terms and redistribution restrictions. Confirm that you have permission to redistribute the CSV before making the repository public; otherwise, remove the CSV and document how users can obtain it.
