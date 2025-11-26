# global.R
# Load libraries and data for the application

library(shiny)
library(bslib)
library(ggplot2)
library(dplyr)
library(DT)
library(corrplot)
library(plotly)
library(naniar)
library(caret)
library(ranger)
library(xgboost)

# Source helper files
source("R/model_config.R")
source("R/model_training.R")

# Check if file exists
file_path <- "student_study_habits.csv"

# Load data
tryCatch({
  df <- read.csv(file_path)
  # Basic cleaning if needed (ensure column names are safe)
  names(df) <- make.names(names(df), unique = TRUE)
}, error = function(e) {
  df <- data.frame()
  warning("Dataset not found.")
})

# Helper function to get feature names (excluding target)
get_features <- function(data) {
  setdiff(names(data), "final_grade")
}
