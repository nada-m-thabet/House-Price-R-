# Data Science Project Report: House Price Analysis

## 1\. Data Understanding

The dataset (`House\\\_Price.csv`) contains real estate records where each row represents a single house sale/listing and each column describes a property attribute:

* **Price:** Sale price of the house (target/clustering/classification variable).
* **Bedrooms:** Number of bedrooms in the house.
* **Bathrooms:** Number of bathrooms in the house.
* **Living\_Area:** Interior living space area.
* **Land\_Area:** Total land/lot area.
* **Floors:** Number of floors in the house.
* **Condition:** Overall condition rating of the house.
* **Year\_Built:** Year the house was constructed.

## 2\. Data Cleaning \& Outliers

* **Initial Size:** 8,000 rows and 8 columns before cleaning.
* **Duplicates \& Missing Values:** 1 duplicate row was removed (leaving 7,999 rows), and 0 missing/blank values were found (`NA`/`NaN`/empty strings). Final cleaned dataset (`House\\\_Price\\\_Cleaned.csv`) has **7,999 rows** and **8 columns**.
* **Outliers ($1.5 \\times \\text{IQR}$ rule):** Extreme values were detected in numeric variables (such as `Price`, `Living\\\_Area`, `Land\\\_Area`, `Bedrooms`, `Bathrooms`, and `Condition`). Rather than blindly deleting rows and losing valid high-end or large-lot properties, rows were retained during general cleaning, while `Land\\\_Area` was excluded from K-Means clustering because its extreme values and weak relationship with other features would pull cluster centroids.

## 3\. Exploratory Data Analysis (EDA) \& Visualizations

* **Price Distribution:** House prices are right-skewed (`min = 81,000`, `median = 450,000`, `mean = 540,769.84`, `max = 6,885,000`), with most homes concentrated in lower-to-mid price ranges and a long tail of expensive properties.
* **Prices by Bedrooms \& Condition:** Larger bedroom counts and higher condition ratings generally correspond to higher price levels, though spread and outliers exist within each group.
* **Living Area vs. Price \& Correlations:** `Living\\\_Area` shows the strongest positive linear correlation with `Price` ($r \\approx 0.70$), followed by `Bathrooms` ($r \\approx 0.53$), while `Bedrooms` ($r \\approx 0.30$) and `Floors` ($r \\approx 0.26$) have moderate positive correlation, and `Land\\\_Area`, `Year\\\_Built`, and `Condition` have weak linear correlation with `Price`.
* **Prices by Construction Decade:** Grouping `Year\\\_Built` into decades (`floor(Year\\\_Built / 10) \\\* 10`) shows variation in median prices across construction eras from 1900 to 2015.

## 4\. Machine Learning Models

### A. K-Means Clustering ($K = 4$)

* **Features \& Scaling:** Clustered on `Price`, `Bedrooms`, `Bathrooms`, `Living\\\_Area`, `Floors`, `Condition`, and `Year\\\_Built` after standardizing with `scale()` so large-scale variables like `Price` and `Living\\\_Area` do not overpower smaller-scale ones. `Land\\\_Area` was excluded due to weak correlation and extreme values.
* **Choosing K:** Using the Elbow method ($K = 1$ to $8$, `set.seed(123)`, `nstart = 25`), $K = 4$ provides a clear balance between cluster compactness and interpretability.
* **Cluster Insights:** The four clusters separate properties into distinct market segments based on size, price, age, and condition (e.g., high-price/large-living-area homes vs. smaller/older or mid-tier/newer homes). Practical use: real estate segmentation, targeted marketing, and comparable property pricing.

### B. Decision Tree Classification (`Price\\\_Class`)

* **Target \& Split:** `Price` was divided into three balanced quantile classes (`Low`, `Medium`, `High` using the 33rd and 66th percentiles: `360,000` and `562,500`), and `Price` was removed from predictors to prevent data leakage. Data was split into 70% training and 30% testing (`set.seed(123)`).
* **Performance \& Key Predictors:** Evaluated on the test set using the confusion matrix, overall test accuracy, and per-class accuracy. Structural and age attributes—especially `Living\\\_Area`, `Land\\\_Area`, and `Year\\\_Built`—drive the primary splits.
* **Limitations:** Thresholding a continuous variable (`Price`) into three discrete bands can cause borderline houses near cutoffs to be misclassified between adjacent classes (`Low` vs. `Medium` or `Medium` vs. `High`).

* 
* #### \## 5. Team Contribution

#### \---

* #### \- \*\*Jumana:\*\* Worked on data cleaning and preprocessing (removing duplicate rows, handling missing values, checking outliers using the $1.5 \\times \\text{IQR}$ rule, inspecting dataset structure/summaries, and exporting `House\\\_Price\\\_Cleaned.csv`).

#### \---

* #### \- \*\*Basmla:\*\* Worked on Exploratory Data Analysis (EDA) visualizations Part 1 (price distribution histogram, boxplots of price by bedrooms and condition rating, and scatter plot of living area vs. price).

#### \---

* #### \- \*\*Asmaa:\*\* Worked on Exploratory Data Analysis (EDA) visualizations Part 2 (numerical correlation analysis and barplot with `Price`, plus construction decade analysis, summary/boxplot, and median price by decade).

#### \---

* #### \- \*\*Nada:\*\* Built and evaluated the Decision Tree classification model (`Price\\\_Class` into `Low`, `Medium`, and `High` quantile classes using `rpart` and `rpart.plot`, 70/30 train-test split, confusion matrix, overall and per-class accuracy, and variable importance).

#### \---

* #### \- \*\*Renad:\*\* Built and evaluated the K-Means clustering model ($K = 4$ using `scale()`, Elbow method for $K = 1$ to $8$, cluster sizes, scaled and original-scale cluster centers, `Land\\\_Area` check, and cluster scatter visualization).

#### \---

* #### \- \*\*Maryam:\*\* Verified and ran the R script, reviewed the cleaned data, EDA visualizations, K-Means ($K = 4$), and Decision Tree outputs, and organized/formatted the English report for printing and discussion.

