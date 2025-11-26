# ui.R
# User Interface definition

ui <- page_sidebar(
  title = "Student Habits Analytics",
  theme = bs_theme(version = 5, bootswatch = "zephyr"),
  
  sidebar = sidebar(
    title = "Controls",
    
    # Global Filter (Always visible)
    sliderInput("grade_filter", "Filter by Final Grade:",
                min = 0, max = 100, value = c(0, 100)),
    hr(),
    
    # --- EDA Controls ---
    conditionalPanel(
      condition = "input.tabs === 'Univariate'",
      selectInput("uni_var", "Select Variable:", choices = names(df))
    ),
    conditionalPanel(
      condition = "input.tabs === 'Bivariate'",
      selectInput("bi_var_x", "X Axis:", choices = names(df), selected = names(df)[1]),
      selectInput("bi_var_y", "Y Axis:", choices = names(df), selected = names(df)[5])
    ),
    conditionalPanel(
      condition = "input.tabs === 'Correlation'",
      helpText("Correlation matrix for numeric variables.")
    ),
    
    # --- Model Controls ---
    conditionalPanel(
      condition = "input.tabs === 'Models'",
      h5("Model Settings"),
      
      # Task Selection
      radioButtons("task_type", "Task Type:", 
                   choices = c("Regression", "Classification"), 
                   selected = "Regression"),
      
      # Conditional Threshold for Classification
      conditionalPanel(
        condition = "input.task_type === 'Classification'",
        sliderInput("pass_threshold", "Passing Grade Threshold:", 
                    min = 0, max = 100, value = 50)
      ),
      
      selectInput("model_type", "Select Model:", 
                  choices = c("Linear Regression", "Random Forest", "XGBoost")), # Initial choices
      
      # Dynamic Hyperparameters
      uiOutput("hyperparams_ui"),
      
      hr(),
      sliderInput("split_ratio", "Train/Test Split %:", 
                  min = 50, max = 90, value = 80, step = 5),
      actionButton("train_btn", "Train Model", class = "btn-primary w-100")
    ),
    
    # --- Prediction Controls ---
    conditionalPanel(
      condition = "input.tabs === 'Prediction'",
      h5("New Student Data"),
      helpText("Enter values below to predict Final Grade."),
      uiOutput("pred_inputs"),
      br(),
      actionButton("predict_btn", "Predict Grade", class = "btn-success w-100")
    )
  ),
  
  # Main Content Area
  navset_card_underline(
    id = "tabs",
    
    # --- EDA Tabs ---
    nav_panel("Data View", DTOutput("dataTable")),
    
    nav_panel("Summary", 
              layout_columns(
                card(card_header("Dataset Structure"), verbatimTextOutput("str_summary")),
                card(card_header("Statistical Summary"), verbatimTextOutput("summary"))
              )
    ),
    
    nav_panel("Missing Data",
              card(card_header("Missing Values Map"), plotOutput("missingPlot"))
    ),
    
    nav_panel("Univariate", 
              card(card_header("Distribution Analysis"), plotlyOutput("uniPlot"), verbatimTextOutput("uniSummary"))
    ),
    
    nav_panel("Bivariate", 
              card(card_header("Relationship Analysis"), plotlyOutput("biPlot"), verbatimTextOutput("biSummary"))
    ),
    
    nav_panel("Correlation", 
              card(plotOutput("corrPlot", height = "600px"))
    ),
    
    # --- New Model Tabs ---
    nav_panel("Models",
              layout_columns(
                col_widths = c(4, 8),
                card(
                  card_header("Model Performance"),
                  verbatimTextOutput("model_metrics")
                ),
                card(
                  card_header("Feature Importance"),
                  plotOutput("model_importance")
                )
              ),
              card(
                card_header("Actual vs Predicted (Test Set)"),
                plotlyOutput("model_pred_plot")
              )
    ),
    
    nav_panel("Prediction",
              card(
                card_header("Prediction Result"),
                h3(textOutput("prediction_result"), style = "text-align: center; color: #4E79A7;"),
                hr(),
                verbatimTextOutput("prediction_details")
              )
    )
  )
)
