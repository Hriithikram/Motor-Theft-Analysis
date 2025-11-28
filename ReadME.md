# 🚗 Motor Vehicle Theft Intelligence Report  
*A Data Cleaning + SQL Analysis + Power BI Dashboard Project*

---

## 📈 Dashboard Preview
![Theft Dashboard](Power%20BI%20files/Motor_Theft_Dashboard.jpg)
 
---

## 📌 Project Overview  
This project analyzes **motor vehicle theft patterns** using a combination of **PostgreSQL** for data cleaning & transformation and **Power BI** for visualization.  
The goal is to uncover insights into **theft frequency**, **vehicle types**, **regional risks**, and **high-risk time periods**.

The final outcome is a **fully interactive analytics dashboard** supported by **clean, deduplicated, and standardized SQL-processed data**.

---

## 📂 Tools & Technologies  
- **CSV Dataset** (Raw data provided by Maven Analytics)  
- **PostgreSQL** (Data cleaning, transformations, NULL removal, normalization, deduplication)  
- **SQL Window Functions** for ranking and analytical queries  
- **Power BI** for dashboard design and visual analytics  
- **DAX** (light usage for measures)  

---

## 🛠 Data Cleaning & Transformation (PostgreSQL)
Performed extensive cleaning before analysis:

### ✔ Standardized Text Fields  
- Trimmed region names, make names, and vehicle descriptions  
- Unified inconsistent vehicle type entries (e.g., *Stationwagon → Station Wagon*)

### ✔ Removed Invalid Data  
- Filtered out rows containing **ANY NULL** fields  
- Removed **30 duplicate records** using CTID deduplication

### ✔ Added Derived Columns  
- Extracted **day**, **month**, and **year** from theft dates  
- Calculated **vehicle age at theft**  
- Cleaned population fields by removing commas and converting to integer  

### ✔ Final Clean Dataset  
**4,523 validated records** ready for analysis.

---

## 🔍 Business Questions & SQL Analysis

### **1️⃣ Which day of the week has the most and least vehicle theft?**  
- **Most stolen:** Monday  
- **Least stolen:** Saturday  

### **2️⃣ What types of vehicles are most and least stolen? Does this vary by region?**  
SQL revealed clear regional patterns, for example:  
- **Auckland:** Saloon most stolen, Mobile Machine least stolen  
- **Canterbury:** Station Wagon most stolen  
- **Wellington:** Station Wagon most stolen  

This helped shape the dashboard's regional breakdown.

### **3️⃣ What is the average age of stolen vehicles?**  
Vehicle age ranges from **4 to 64 years**, varying significantly by type.

### **4️⃣ Which regions have the highest and lowest theft counts?**  
- **Highest:** Auckland (1,624 thefts)  
- **Lowest:** Southland (26 thefts)

These insights directly drive the dashboard’s “Top Regions” visuals.

---

## 📊 Power BI Dashboard Insights  

### **Key Metrics Displayed**
- **Total thefts:** 4,523  
- **Most targeted vehicle type:** Station Wagon  
- **Most targeted make:** Toyota  
- **Most stolen color:** Silver  
- **Most thefts month:** March  

### **Major Visual Components**
- **KPI Cards:** Theft totals, top vehicle types, colors, months  
- **Donut Chart:** Percentage theft by vehicle type  
- **Bar Charts:** Monthly trend, regional comparison  
- **Filter Panel:** Region-wise slicing  
- **Top 3 Region Profiles:** Population & density statistics  

The report delivers a **comprehensive view of vehicle theft risks**, enabling quick and informed decision-making.

---

