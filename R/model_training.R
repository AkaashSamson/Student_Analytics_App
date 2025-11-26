# R/model_training.R

# Wrapper to train models
train_model_wrapper <- function(task_type, model_name, train_data, inputs) {
  
  # Define formula
  if (task_type == "Regression") {
    form <- as.formula("final_grade ~ .")
    metric <- "RMSE"
  } else {
    form <- as.formula("passed ~ .")
    metric <- "Accuracy"
  }
  
  # Train Control
  ctrl <- trainControl(method = "cv", number = 5)
  
  # Model specific training
  if (model_name == "Linear Regression") {
    model <- train(form, data = train_data, method = "lm", trControl = ctrl)
    
  } else if (model_name == "Logistic Regression") {
    model <- train(form, data = train_data, method = "glm", family = "binomial", trControl = ctrl)
    
  } else if (model_name == "Random Forest") {
    # Construct tune grid from inputs
    # Note: caret ranger method uses 'mtry', 'splitrule', 'min.node.size'
    tgrid <- expand.grid(
      mtry = inputs$rf_mtry,
      splitrule = if(task_type=="Regression") "variance" else "gini",
      min.node.size = 5
    )
    
    model <- train(form, data = train_data, method = "ranger",
                   trControl = ctrl,
                   tuneGrid = tgrid,
                   num.trees = inputs$rf_ntree,
                   importance = "impurity")
    
  } else if (model_name == "XGBoost") {
    # Construct tune grid
    tgrid <- expand.grid(
      nrounds = inputs$xgb_nrounds,
      max_depth = inputs$xgb_max_depth,
      eta = inputs$xgb_eta,
      gamma = 0,
      colsample_bytree = 1,
      min_child_weight = 1,
      subsample = 1
    )
    
    model <- train(form, data = train_data, method = "xgbTree",
                   trControl = ctrl,
                   tuneGrid = tgrid,
                   verbosity = 0)
  }
  
  return(model)
}

# Calculate metrics
calculate_metrics <- function(model, test_data, task_type, threshold = 50) {
  
  if (task_type == "Regression") {
    preds <- predict(model, newdata = test_data)
    actuals <- test_data$final_grade
    
    rmse <- sqrt(mean((preds - actuals)^2))
    r2 <- cor(preds, actuals)^2
    mae <- mean(abs(preds - actuals))
    
    # Implied Classification Metrics (Did the student Pass/Fail correctly?)
    th <- if(is.numeric(threshold)) threshold else 50
    
    pred_class <- factor(ifelse(preds >= th, "Pass", "Fail"), levels = c("Pass", "Fail"))
    actual_class <- factor(ifelse(actuals >= th, "Pass", "Fail"), levels = c("Pass", "Fail"))
    
    # Calculate CM safely
    cm_metrics <- tryCatch({
      cm <- confusionMatrix(pred_class, actual_class, mode = "prec_recall", positive = "Pass")
      list(
        "Accuracy (Implied)" = cm$overall["Accuracy"],
        "Precision (Implied)" = cm$byClass["Precision"],
        "Recall (Implied)" = cm$byClass["Recall"],
        "F1 Score (Implied)" = cm$byClass["F1"]
      )
    }, error = function(e) {
      list("Accuracy (Implied)" = NA)
    })
    
    c(list("RMSE" = rmse, "R-Squared" = r2, "MAE" = mae), cm_metrics)
    
  } else {
    # Classification
    preds_class <- predict(model, newdata = test_data)
    actuals <- test_data$passed
    
    cm <- confusionMatrix(preds_class, actuals, mode = "prec_recall", positive = "Pass")
    
    list(
      "Accuracy" = cm$overall["Accuracy"],
      "Precision" = cm$byClass["Precision"],
      "Recall" = cm$byClass["Recall"],
      "F1 Score" = cm$byClass["F1"]
    )
  }
}
