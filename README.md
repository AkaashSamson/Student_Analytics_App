# Student Analytics App

An interactive R Shiny application designed to analyze student study habits, train machine learning models, and predict student performance (Final Grades or Pass/Fail status).

## Features

### 1. Exploratory Data Analysis (EDA)
- **Data View**: Browse the raw dataset.
- **Summary Statistics**: View statistical summaries and data structure.
- **Missing Data**: Visualize missing values in the dataset.
- **Univariate Analysis**: Interactive histograms and bar charts for individual variables.
- **Bivariate Analysis**: Interactive scatter plots and box plots to explore relationships between variables.
- **Correlation Matrix**: Heatmap visualization of numeric variable correlations.

### 2. Machine Learning Modeling
- **Task Types**: Support for both **Regression** (predicting exact grade) and **Classification** (predicting Pass/Fail).
- **Models Supported**:
  - Linear Regression / Logistic Regression
  - Random Forest
  - XGBoost
- **Hyperparameter Tuning**: Dynamic UI controls to adjust model parameters (e.g., Number of Trees, Max Depth, Learning Rate).
- **Performance Metrics**:
  - Regression: RMSE, R-Squared, MAE.
  - Classification: Accuracy, Precision, Recall, F1 Score.
- **Visualizations**: Feature Importance plots and Actual vs. Predicted charts.

### 3. Prediction
- **Interactive Interface**: Input new student data via a dynamic form.
- **Instant Results**: Get real-time predictions based on the trained model.

## Project Structure

```
Student_Analytics_App/
├── global.R            # Library imports and data loading
├── ui.R                # User Interface definition
├── server.R            # Server logic and reactivity
├── student_study_habits.csv  # Dataset
├── Dockerfile          # Docker configuration
├── R/
│   ├── model_config.R  # Model definitions and hyperparameter UI
│   └── model_training.R # Training wrappers and metric calculations
└── README.md           # Project documentation
```

## Getting Started

### Prerequisites
- **R** (version 4.0 or higher)
- **R Packages**: `shiny`, `bslib`, `ggplot2`, `dplyr`, `DT`, `corrplot`, `plotly`, `naniar`, `caret`, `ranger`, `xgboost`.

You can install the dependencies by running:
```r
install.packages(c("shiny", "bslib", "ggplot2", "dplyr", "DT", "corrplot", "plotly", "naniar", "caret", "ranger", "xgboost"))
```

### Running Locally
1. Open the project folder in your terminal or R console.
2. Run the app using the following command:
   ```r
   shiny::runApp("Student_Analytics_App")
   ```
   *Note: Adjust the path if you are running from inside the folder.*

### Running with Docker
1. **Build the image**:
   ```bash
   docker build -t student-analytics-app .
   ```
2. **Run the container**:
   ```bash
   docker run -p 3838:3838 student-analytics-app
   ```
3. Open your browser and navigate to `http://localhost:3838`.
