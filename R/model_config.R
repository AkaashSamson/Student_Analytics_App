# R/model_config.R

# Define available models for each task
get_model_choices <- function(task_type) {
  if (task_type == "Regression") {
    c("Linear Regression", "Random Forest", "XGBoost")
  } else {
    c("Logistic Regression", "Random Forest", "XGBoost")
  }
}

# Generate UI for hyperparameters based on selected model
render_hyperparams_ui <- function(model_name) {
  ns <- NS("hyperparams") # Not strictly needed if not using modules, but good practice
  
  if (model_name == "Random Forest") {
    tagList(
      numericInput("rf_ntree", "Number of Trees:", value = 500, min = 10, max = 2000),
      sliderInput("rf_mtry", "Mtry (Variables per split):", min = 1, max = 10, value = 3)
    )
  } else if (model_name == "XGBoost") {
    tagList(
      numericInput("xgb_nrounds", "Rounds (nrounds):", value = 100, min = 10, max = 1000),
      sliderInput("xgb_max_depth", "Max Depth:", min = 1, max = 10, value = 3),
      numericInput("xgb_eta", "Learning Rate (eta):", value = 0.3, min = 0.01, max = 1, step = 0.01)
    )
  } else if (model_name %in% c("Linear Regression", "Logistic Regression")) {
    tagList(
      helpText("No hyperparameters to tune for this model.")
    )
  }
}
