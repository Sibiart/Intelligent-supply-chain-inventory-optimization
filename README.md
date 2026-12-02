# Intelligent Supply Chain & Inventory Optimization System

![Supply Chain Analytics Warehouse banner](images/banner.png)

## Summary

An end-to-end retail analytics and AI-powered demand forecasting system that optimizes inventory, identifies stock shortage risks, and supports cost-efficient replenishment decisions.

## Problem

How can retailers accurately forecast future product sales, identify inventory shortages and overstock risks, and optimize replenishment quantities to minimize inventory management costs?

## Project Description

Developed an end-to-end supply chain analytics system using 5.9 million historical Walmart retail sales records across 3,049 products.

The project includes data cleaning, memory optimization, exploratory data analysis, MySQL integration, and time-series feature engineering. An XGBoost regression model generates 28-day recursive sales forecasts for 100 selected products without using actual future sales.

SciPy optimization calculates economic order quantities, safety stock, reorder points, and inventory costs under simulated inventory conditions. SHAP supports model explainability, and an automated Python pipeline connects the analysis to MySQL and a five-page interactive Power BI dashboard.

## Results

- Analyzed 7.83 million units sold, representing approximately $22.95 million in historical sales revenue.
- Reduced one-step forecasting MAE by 25.64% compared with the seasonal naive baseline.
- Achieved a 28-day recursive forecasting R² of 0.6493, MAE of 4.8857, and forecast bias of −1.28%.
- Generated approximately 34,600 forecasted units across 100 products over 28 days.
- Identified 26 products at shortage risk, 16 requiring replenishment, and 58 within optimal stock thresholds.
- Identified a projected shortage of 597 units and recommended approximately 59,000 replenishment units.
- Estimated $48,100 in replenishment expenditure and $24,040 in optimized annual inventory operating costs under simulated conditions.
- Automated demand forecasting, inventory optimization, and database exports through a reusable Python pipeline.

## Technology

Python, SQL, MySQL, Pandas, NumPy, XGBoost, SciPy, Scikit-learn, SHAP, Power BI, DAX, Jupyter Notebook, SQLAlchemy, Matplotlib

## Analysis

Exploratory Data Analysis, Time-Series Forecasting, Predictive Analytics, Prescriptive Analytics, Seasonal Demand Analysis, ABC Classification, Inventory Risk Analysis, Economic Order Quantity Optimization, Cost Optimization, Explainable AI, Feature Engineering

## Power BI Dashboard

[Open the interactive Power BI dashboard](https://app.powerbi.com/links/KDJXvjz3wX?ctid=406a6e9a-2c6d-4cd4-b5fc-299c924534e7&pbi_source=linkShare)

![Supply Chain dashboard](images/dashboard.png)

## Project Structure

- `Data/` — source and processed datasets
- `Notebooks/` — analysis and experimentation notebooks
- `SQL/` — database queries and scripts
- `Models/` — trained models and model artifacts
- `PowerBI/` — Power BI reports and related files
- `Results/` — outputs, charts, and evaluation results
