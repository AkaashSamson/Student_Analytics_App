# server.R
# Server logic

server <- function(input, output, session) {
  
  # --- Reactive Data ---
  filtered_df <- reactive({
    req(df)
    df %>% filter(final_grade >= input$grade_filter[1], 
                  final_grade <= input$grade_filter[2])
  })
  
  # --- EDA Outputs ---
  
  output$dataTable <- renderDT({
    datatable(filtered_df(), options = list(scrollX = TRUE, pageLength = 10))
  })
  
  output$summary <- renderPrint({ summary(filtered_df()) })
  output$str_summary <- renderPrint({ str(filtered_df()) })
  
  output$missingPlot <- renderPlot({
    vis_miss(filtered_df()) + theme(axis.text.x = element_text(angle = 45))
  })
  
  output$uniPlot <- renderPlotly({
    req(input$uni_var)
    data <- filtered_df()
    var <- data[[input$uni_var]]
    is_binary <- all(var %in% c(0, 1, NA))
    
    p <- ggplot(data, aes(x = .data[[input$uni_var]])) 
    if (is_binary) {
      p <- p + geom_bar(fill = "#4E79A7") + labs(y = "Count")
    } else {
      p <- p + geom_histogram(aes(y = after_stat(density)), bins = 30, fill = "#A0CBE8", color = "white") +
        geom_density(alpha = .3, fill = "#FF9D9A") + labs(y = "Density")
    }
    ggplotly(p + theme_minimal() + labs(title = paste("Distribution of", input$uni_var)))
  })
  
  output$uniSummary <- renderPrint({
    req(input$uni_var)
    summary(filtered_df()[[input$uni_var]])
  })
  
  output$biPlot <- renderPlotly({
    req(input$bi_var_x, input$bi_var_y)
    data <- filtered_df()
    x_var <- data[[input$bi_var_x]]; y_var <- data[[input$bi_var_y]]
    is_x_bin <- all(x_var %in% c(0, 1, NA)); is_y_bin <- all(y_var %in% c(0, 1, NA))
    
    p <- ggplot(data, aes(x = .data[[input$bi_var_x]], y = .data[[input$bi_var_y]]))
    if (is_x_bin && !is_y_bin) {
      p <- p + geom_boxplot(aes(group = .data[[input$bi_var_x]]), fill = "#F28E2B")
    } else if (!is_x_bin && is_y_bin) {
      p <- p + geom_point(alpha = 0.6, color = "#59A14F") + geom_smooth(method = "lm", se = FALSE)
    } else if (is_x_bin && is_y_bin) {
      p <- p + geom_jitter(width = 0.1, height = 0.1, color = "#E15759")
    } else {
      p <- p + geom_point(alpha = 0.6, color = "#4E79A7") + geom_smooth(method = "lm", color = "#D37295")
    }
    ggplotly(p + theme_minimal() + labs(title = paste(input$bi_var_y, "vs", input$bi_var_x)))
  })
  
  output$biSummary <- renderPrint({
    req(input$bi_var_x, input$bi_var_y)
    cat("Correlation:", cor(filtered_df()[[input$bi_var_x]], filtered_df()[[input$bi_var_y]], use = "complete.obs"))
  })
  
  output$corrPlot <- renderPlot({
    data <- filtered_df()
    nums <- unlist(lapply(data, is.numeric))
    if(nrow(data) > 5) {
      M <- cor(data[, nums], use = "complete.obs")
      corrplot(M, method = "color", type = "upper", order = "hclust", 
               addCoef.col = "black", tl.col = "black", tl.srt = 45, 
               number.cex = 0.7, diag = FALSE)
    }
  })
  
  # --- Modeling Logic ---
  
  # Update model choices based on task type
  observeEvent(input$task_type, {
    updateSelectInput(session, "model_type", choices = get_model_choices(input$task_type))
  })
  
  # Render Hyperparameters UI
  output$hyperparams_ui <- renderUI({
    req(input$model_type)
    render_hyperparams_ui(input$model_type)
  })
  
  # Store model results
  rv <- reactiveValues(model = NULL, test_data = NULL, predictions = NULL, metrics = NULL, task_type = NULL)
  
  observeEvent(input$train_btn, {
    req(df)
    
    # Prepare Data
    data <- df %>% select(-any_of("cluster")) %>% filter(!is.na(final_grade))
    
    # Handle Classification Target
    if (input$task_type == "Classification") {
      # Create binary target
      data$passed <- factor(ifelse(data$final_grade >= input$pass_threshold, "Pass", "Fail"), levels = c("Pass", "Fail"))
      data <- data %>% select(-final_grade) # Remove original target
    }
    
    # Split
    set.seed(123)
    target_col <- if(input$task_type == "Regression") data$final_grade else data$passed
    train_idx <- createDataPartition(target_col, p = input$split_ratio / 100, list = FALSE)
    train_set <- data[train_idx, ]
    test_set <- data[-train_idx, ]
    
    # Wrap in tryCatch to catch errors
    tryCatch({
      withProgress(message = 'Training Model...', value = 0, {
        
        incProgress(0.2, detail = paste("Training", input$model_type))
        
        # Train using wrapper
        model <- train_model_wrapper(input$task_type, input$model_type, train_set, input)
        
        incProgress(0.6, detail = "Evaluating Performance")
        
        # Calculate Metrics
        # Use input$pass_threshold if available (even for regression we use it for implied accuracy), else 50
        th <- if(!is.null(input$pass_threshold)) input$pass_threshold else 50
        metrics <- calculate_metrics(model, test_set, input$task_type, th)
        
        # Store results
        rv$model <- model
        rv$test_data <- test_set
        rv$metrics <- metrics
        rv$task_type <- input$task_type
        
        # Store predictions for plotting
        if (input$task_type == "Regression") {
          rv$predictions <- predict(model, newdata = test_set)
        } else {
          rv$predictions <- predict(model, newdata = test_set, type = "prob")[, "Pass"] # Prob of passing
        }
        
        incProgress(1, detail = "Done!")
      })
    }, error = function(e) {
      showNotification(paste("Training Failed:", e$message), type = "error", duration = 10)
      print(e)
    })
  })
  
  output$model_metrics <- renderPrint({
    req(rv$metrics)
    cat("Task:", rv$task_type, "\n")
    cat("Model:", input$model_type, "\n")
    cat("-------------------\n")
    for (name in names(rv$metrics)) {
      cat(name, ":", round(rv$metrics[[name]], 4), "\n")
    }
  })
  
  output$model_importance <- renderPlot({
    req(rv$model)
    # varImp returns a list, we need to plot it
    # Check if model supports importance
    tryCatch({
      plot(varImp(rv$model), main = paste("Feature Importance -", input$model_type))
    }, error = function(e) {
      plot.new()
      text(0.5, 0.5, "Feature Importance not available for this model")
    })
  })
  
  output$model_pred_plot <- renderPlotly({
    req(rv$predictions, rv$test_data)
    
    if (rv$task_type == "Regression") {
      plot_df <- data.frame(Actual = rv$test_data$final_grade, Predicted = rv$predictions)
      
      p <- ggplot(plot_df, aes(x = Actual, y = Predicted)) +
        geom_point(color = "#4E79A7", alpha = 0.6) +
        geom_abline(slope = 1, intercept = 0, color = "red", linetype = "dashed") +
        labs(title = "Actual vs Predicted Grades", x = "Actual Grade", y = "Predicted Grade") +
        theme_minimal()
      
      ggplotly(p)
      
    } else {
      # Classification Plot (ROC Curve or Probability Dist)
      # Let's do a probability distribution for Pass/Fail
      plot_df <- data.frame(
        Actual = rv$test_data$passed,
        Prob_Pass = rv$predictions
      )
      
      p <- ggplot(plot_df, aes(x = Prob_Pass, fill = Actual)) +
        geom_density(alpha = 0.5) +
        labs(title = "Prediction Probability Distribution", x = "Probability of Passing", fill = "Actual Outcome") +
        theme_minimal()
      
      ggplotly(p)
    }
  })
  
  # --- Prediction Logic ---
  
  # Dynamic Inputs
  output$pred_inputs <- renderUI({
    req(df)
    feats <- get_features(df)
    
    # Create a list of inputs
    inputs <- lapply(feats, function(f) {
      if (is.numeric(df[[f]])) {
        numericInput(paste0("pred_", f), label = f, value = mean(df[[f]], na.rm = TRUE))
      } else {
        selectInput(paste0("pred_", f), label = f, choices = unique(df[[f]]))
      }
    })
    
    # Arrange in a grid
    do.call(flowLayout, inputs)
  })
  
  observeEvent(input$predict_btn, {
    req(rv$model) # Must have a trained model
    
    # Gather inputs
    feats <- get_features(df)
    new_data <- data.frame(matrix(ncol = length(feats), nrow = 1))
    colnames(new_data) <- feats
    
    for (f in feats) {
      new_data[[f]] <- input[[paste0("pred_", f)]]
    }
    
    # Ensure types match
    # (Simple coercion, might need more robust handling for factors in production)
    for (f in feats) {
      if (is.numeric(df[[f]])) {
        new_data[[f]] <- as.numeric(new_data[[f]])
      } else {
        new_data[[f]] <- as.factor(new_data[[f]])
      }
    }
    
    pred <- predict(rv$model, newdata = new_data)
    
    output$prediction_result <- renderText({
      paste("Predicted Grade:", round(pred, 2))
    })
    
    output$prediction_details <- renderPrint({
      print(new_data)
    })
  })
}
