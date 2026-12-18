# لو أول مرة تشغلي Shiny في الجهاز ده، فكّي الكومنت عن السطرين دول مرة واحدة:
# install.packages(c("shiny", "rpart", "rpart.plot"))

library(shiny)
library(rpart)
library(rpart.plot)

ui <- fluidPage(
  titlePanel("House Price Analysis — Data Science GUI"),
  
  sidebarLayout(
    sidebarPanel(
      h4("1. Data Loading & Cleaning"),
      fileInput("csv_file", "Upload CSV (or leave empty to auto-load from folder)",
                accept = ".csv"),
      actionButton("load_clean_btn", "Load & Clean Data", class = "btn-primary"),
      br(), br(),
      downloadButton("download_cleaned", "Download Cleaned CSV"),
      hr(),
      h4("2. K-Means Settings"),
      sliderInput("k_clusters", "Number of Clusters (K):", min = 2, max = 8, value = 4, step = 1),
      hr(),
      h4("3. Decision Tree Train Split"),
      sliderInput("train_split", "Training Ratio (%):", min = 50, max = 85, value = 70, step = 5)
    ),
    
    mainPanel(
      tabsetPanel(
        id = "main_tabs",
        
        # Tab 1: Data & Cleaning
        tabPanel(
          "Data & Cleaning",
          br(),
          h4("Cleaning Summary"),
          verbatimTextOutput("cleaning_summary"),
          h4("Cleaned Data Preview (First 10 Rows)"),
          tableOutput("data_preview")
        ),
        
        # Tab 2: Visualizations
        tabPanel(
          "Visualizations",
          br(),
          selectInput(
            "plot_choice",
            "Choose a Plot:",
            choices = c(
              "Price Distribution (Histogram)" = "hist_price",
              "Price by Bedrooms (Boxplot)" = "box_bed",
              "Price by Condition (Boxplot)" = "box_cond",
              "Living Area vs. Price (Scatter)" = "scatter_area",
              "Correlation with Price (Barplot)" = "cor_bar",
              "Price by Construction Decade (Boxplot)" = "box_decade"
            )
          ),
          plotOutput("eda_plot", height = "450px")
        ),
        
        # Tab 3: K-Means Clustering
        tabPanel(
          "K-Means Clustering",
          br(),
          fluidRow(
            column(6, plotOutput("elbow_plot", height = "320px")),
            column(6, plotOutput("kmeans_plot", height = "320px"))
          ),
          hr(),
          h4("Cluster Sizes & Centers (Original Scale)"),
          verbatimTextOutput("kmeans_summary")
        ),
        
        # Tab 4: Decision Tree
        tabPanel(
          "Decision Tree",
          br(),
          plotOutput("tree_plot", height = "420px"),
          hr(),
          h4("Evaluation Metrics (Confusion Matrix & Accuracy)"),
          verbatimTextOutput("tree_metrics"),
          hr(),
          h4("Try Predicting a New House Class"),
          fluidRow(
            column(3, numericInput("in_living", "Living_Area", value = 2000, min = 100)),
            column(3, numericInput("in_land", "Land_Area", value = 7500, min = 100)),
            column(3, numericInput("in_bed", "Bedrooms", value = 3, min = 1, max = 15)),
            column(3, numericInput("in_bath", "Bathrooms", value = 2, min = 1, max = 10))
          ),
          fluidRow(
            column(4, numericInput("in_floors", "Floors", value = 1.5, min = 1, max = 5, step = 0.5)),
            column(4, numericInput("in_cond", "Condition", value = 3, min = 1, max = 5)),
            column(4, numericInput("in_year", "Year_Built", value = 1995, min = 1850, max = 2026))
          ),
          br(),
          actionButton("pred_btn", "Predict Class", class = "btn-success"),
          br(), br(),
          verbatimTextOutput("single_pred_out")
        )
      )
    )
  )
)

server <- function(input, output, session) {
  
  # Helper to load raw data either from upload or project folder
  get_raw_data <- reactive({
    if (!is.null(input$csv_file)) {
      read.csv(input$csv_file$datapath, stringsAsFactors = FALSE)
    } else if (file.exists("House_Price.csv")) {
      read.csv("House_Price.csv", stringsAsFactors = FALSE)
    } else if (file.exists("House_Price_Cleaned.csv")) {
      read.csv("House_Price_Cleaned.csv", stringsAsFactors = FALSE)
    } else {
      stop("No CSV file found. Please upload House_Price.csv or place it in the working directory.")
    }
  })
  
  # Reactive cleaned dataset + log
  cleaned_obj <- eventReactive(input$load_clean_btn, {
    df <- get_raw_data()
    raw_rows <- nrow(df)
    raw_cols <- ncol(df)
    
    df <- unique(df)
    after_dup_rows <- nrow(df)
    
    df[] <- lapply(df, function(x) {
      if (is.character(x)) {
        x <- trimws(x)
        x[x == ""] <- NA
      }
      x
    })
    
    na_before <- sum(is.na(df))
    df <- na.omit(df)
    final_rows <- nrow(df)
    
    list(
      data = df,
      log = paste0(
        "Initial dimensions: ", raw_rows, " rows x ", raw_cols, " cols\n",
        "Rows after removing duplicates: ", after_dup_rows, " (removed: ", raw_rows - after_dup_rows, ")\n",
        "Missing/blank entries found: ", na_before, "\n",
        "Final cleaned dimensions: ", final_rows, " rows x ", ncol(df), " cols"
      )
    )
  }, ignoreNULL = FALSE)
  
  output$cleaning_summary <- renderText({
    cleaned_obj()$log
  })
  
  output$data_preview <- renderTable({
    head(cleaned_obj()$data, 10)
  })
  
  output$download_cleaned <- downloadHandler(
    filename = function() { "House_Price_Cleaned.csv" },
    content = function(file) {
      write.csv(cleaned_obj()$data, file, row.names = FALSE)
    }
  )
  
  # EDA Plots
  output$eda_plot <- renderPlot({
    df <- cleaned_obj()$data
    switch(
      input$plot_choice,
      "hist_price" = hist(df$Price, col = "steelblue", border = "white",
                          main = "Distribution of House Prices", xlab = "Price", ylab = "Frequency"),
      "box_bed" = boxplot(Price ~ factor(Bedrooms), data = df, col = "lightgreen",
                          main = "House Prices by Bedroom Count", xlab = "Bedrooms", ylab = "Price"),
      "box_cond" = boxplot(Price ~ factor(Condition), data = df, col = "lightcoral",
                           main = "House Prices by Condition Rating", xlab = "Condition", ylab = "Price"),
      "scatter_area" = plot(df$Living_Area, df$Price, col = "darkblue", pch = 19,
                            main = "Living Area vs. House Price", xlab = "Living Area", ylab = "Price"),
      "cor_bar" = {
        num_df <- df[sapply(df, is.numeric)]
        cor_vec <- cor(num_df)[, "Price"]
        cor_vec <- sort(cor_vec[names(cor_vec) != "Price"], decreasing = TRUE)
        barplot(cor_vec, col = "steelblue", las = 2,
                main = "Correlation of Numerical Attributes with Price", ylab = "Correlation")
      },
      "box_decade" = {
        decade <- floor(df$Year_Built / 10) * 10
        boxplot(df$Price ~ decade, col = "khaki", las = 2,
                main = "House Prices by Construction Decade", xlab = "Decade", ylab = "Price")
      }
    )
  })
  
  # K-Means Reactive
  kmeans_res <- reactive({
    df <- cleaned_obj()$data
    vars <- intersect(c("Price", "Bedrooms", "Bathrooms", "Living_Area", "Floors", "Condition", "Year_Built"), names(df))
    scaled_x <- scale(df[, vars])
    
    set.seed(123)
    wss <- sapply(1:8, function(k) kmeans(scaled_x, centers = k, nstart = 25)$tot.withinss)
    
    set.seed(123)
    km <- kmeans(scaled_x, centers = input$k_clusters, nstart = 25)
    
    df$Cluster <- km$cluster
    centers_orig <- aggregate(df[, vars], by = list(Cluster = df$Cluster), FUN = mean)
    
    list(df = df, wss = wss, km = km, centers_orig = centers_orig, vars = vars)
  })
  
  output$elbow_plot <- renderPlot({
    wss <- kmeans_res()$wss
    plot(1:8, wss, type = "b", pch = 19, col = "steelblue",
         xlab = "Number of Clusters (K)", ylab = "Total Within-Cluster SS",
         main = "Elbow Method (K = 1 to 8)")
  })
  
  output$kmeans_plot <- renderPlot({
    res <- kmeans_res()
    plot(res$df$Living_Area, res$df$Price, col = res$df$Cluster, pch = 19, log = "y",
         xlab = "Living Area", ylab = "Price (log scale)",
         main = paste0("K-Means Clusters (K = ", input$k_clusters, ")"))
    legend("bottomright", legend = paste("Cluster", 1:input$k_clusters),
           col = 1:input$k_clusters, pch = 19)
  })
  
  output$kmeans_summary <- renderText({
    res <- kmeans_res()
    paste0(
      "Cluster Sizes: ", paste(res$km$size, collapse = ", "), "\n\n",
      "Cluster Centers (Original Units):\n",
      paste(capture.output(print(round(res$centers_orig, 1))), collapse = "\n")
    )
  })
  
  # Decision Tree Reactive
  dt_res <- reactive({
    df <- cleaned_obj()$data
    cutoffs <- quantile(df$Price, probs = c(0, 1/3, 2/3, 1), na.rm = TRUE)
    df$Price_Class <- cut(df$Price, breaks = cutoffs,
                          labels = c("Low", "Medium", "High"), include.lowest = TRUE)
    
    tree_df <- df[, names(df) != "Price"]
    set.seed(123)
    idx <- sample(1:nrow(tree_df), size = (input$train_split / 100) * nrow(tree_df))
    train_df <- tree_df[idx, ]
    test_df <- tree_df[-idx, ]
    
    model <- rpart(Price_Class ~ ., data = train_df, method = "class")
    preds <- predict(model, newdata = test_df, type = "class")
    cm <- table(Actual = test_df$Price_Class, Predicted = preds)
    acc <- sum(diag(cm)) / sum(cm)
    
    list(model = model, cm = cm, acc = acc, cutoffs = cutoffs)
  })
  
  output$tree_plot <- renderPlot({
    rpart.plot(dt_res()$model, type = 2, extra = 104, main = "Decision Tree for Price_Class")
  })
  
  output$tree_metrics <- renderText({
    res <- dt_res()
    paste0(
      "Quantile Cutoffs: ", paste(round(res$cutoffs, 1), collapse = " | "), "\n",
      "Overall Test Accuracy: ", round(res$acc * 100, 2), "%\n\n",
      "Confusion Matrix (Rows = Actual, Cols = Predicted):\n",
      paste(capture.output(print(res$cm)), collapse = "\n")
    )
  })
  
  observeEvent(input$pred_btn, {
    new_row <- data.frame(
      Bedrooms = input$in_bed,
      Bathrooms = input$in_bath,
      Living_Area = input$in_living,
      Land_Area = input$in_land,
      Floors = input$in_floors,
      Condition = input$in_cond,
      Year_Built = input$in_year
    )
    p <- predict(dt_res()$model, newdata = new_row, type = "class")
    output$single_pred_out <- renderText({
      paste("Predicted Price Class:", as.character(p))
    })
  })
}

shinyApp(ui = ui, server = server)