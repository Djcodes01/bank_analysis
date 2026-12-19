# 🏦 Banking Data Analysis Using SQL

![Banking Data Analysis](assets/banking-analysis-banner.png)

## 📌 Project Overview

This project focuses on analyzing banking data using **MySQL** to uncover meaningful insights into customer behaviour, account distribution, transaction performance, and banking operations.

The objective was to explore banking datasets, perform data quality checks, write complex SQL queries, and extract actionable business insights that can support data-driven decision-making.

## 🎯 Project Objectives

- Analyze customer demographics and customer segmentation.
- Examine account distribution across different branches.
- Evaluate successful, failed, pending, and reversed transactions.
- Identify high-value customers based on transaction activity.
- Analyze monthly transaction trends and growth.
- Understand customer engagement and inactivity patterns.
- Apply advanced SQL techniques to solve business problems.

## 🛠️ Tech Stack

- **Database:** MySQL
- **Language:** SQL
- **Environment:** MySQL Workbench
- **Techniques:** Joins, CTEs, Subqueries, Window Functions, Aggregations

## 📂 Database Structure

The project uses a banking database named `bank_analysis`, containing the following tables:

| Table | Purpose |
|---|---|
| Customers | Customer information and segmentation |
| Accounts | Account details and opening balances |
| Branches | Banking branch information |
| Transactions | Transaction records and statuses |
| Cards | Card-related information |
| Card Transactions | Card transaction records |
| Loans | Loan information |
| Loan Payments | Loan repayment records |
| KYC | Customer verification information |
| Complaints | Customer complaints |

## 🔍 Key Analysis & SQL Techniques

### 1. Data Exploration & Quality Checks
- Examined database tables and record counts.
- Checked duplicate customer IDs.
- Identified missing customer information.
- Analyzed customer distribution by city and segment.
- Examined account status and opening balances.

### 2. Customer & Account Analysis
- Identified customers holding multiple accounts.
- Analyzed branch-wise account distribution.
- Calculated customer-level transaction values.
- Identified high-value customers.
- Compared customer transaction averages against overall averages.

### 3. Transaction Analysis
- Evaluated successful, failed, reversed, and pending transactions.
- Calculated transaction success and failure rates.
- Analyzed monthly transaction volume and transaction value.
- Compared transaction performance across different transaction types.

### 4. Advanced SQL Analysis
- Used CTEs to structure complex analytical queries.
- Applied RANK() and DENSE_RANK() to identify top customers.
- Used LAG() to compare previous and current transactions.
- Calculated month-over-month transaction growth.
- Identified customers with declining transaction activity.
- Analyzed customer inactivity and monthly transaction patterns.
- Used correlated subqueries to compare individual customer performance.

## 💡 Business Questions Explored

1. Which cities generate the highest successful transaction value?
2. Who are the top three customers in each city based on transaction value?
3. What percentage of transactions are successful or failed?
4. How does transaction value change month over month?
5. Which customers generate above-average transaction values?
6. Which customers have the highest monthly transaction activity?
7. Which customers show a consistent decline in monthly transaction value?
8. Which previously active customers have become inactive?
9. Which customer segments contribute the highest transaction value?
10. How do transaction amounts change across individual accounts?

## 📈 Key Learning Outcomes

Through this project, I strengthened my ability to:

- Work with relational databases and multiple interconnected tables.
- Perform data exploration and quality checks using SQL.
- Write complex queries involving multiple joins and subqueries.
- Apply CTEs and window functions to solve analytical problems.
- Analyze customer behaviour and transaction patterns.
- Convert business questions into SQL-based analytical solutions.

## 📁 Repository Structure

```text
Banking-Data-Analysis-SQL/
│
├── assets/
│   └── banking-analysis-banner.png
│
├── bank_analysis_sql.sql
│
└── README.md
```

## 🚀 How to Run This Project

1. Download or clone this repository.
2. Open MySQL Workbench.
3. Create or select the `bank_analysis` database.
4. Import the required banking dataset and tables.
5. Open `bank_analysis_sql.sql`.
6. Execute the queries in MySQL Workbench.

**Note:** Some exploratory queries in the SQL script use different column names and transaction-status conventions. Verify the relevant table and column names against your database before executing those sections.

## Screentshots / Demo
### My SQL 
![ Bank analysis query insight ](./bank_analysis_query.png)
![ Project_poster ](./project_poster.png)



⭐ If you find this project interesting, feel free to explore the SQL queries and share your feedback!
