# Population & Fertility Data Explorer
# An interactive Shiny application for exploring demographic relationships

library(shiny)
library(readr)
library(dplyr)
library(ggplot2)
library(plotly)

# ==============================================================================
# DATA LOADING AND PREPARATION
# ==============================================================================

# Load datasets
fertility_data <- read_csv("data/fertility-rate-with-projections.csv", show_col_types = FALSE)
births_deaths_data <- read_csv("data/births-and-deaths.csv", show_col_types = FALSE)
child_mortality_data <- read_csv("data/child-mortality-vs-population-growth.csv", show_col_types = FALSE)
pop_growth_data <- read_csv("data/population-growth-rate-with-and-without-migration.csv", show_col_types = FALSE)

# Clean and prepare each dataset
fertility_clean <- fertility_data %>%
  select(Entity, Code, Year, 
         Fertility_Rate = `Fertility rate - Sex: all - Age: all - Variant: estimates`) %>%
  filter(!is.na(Fertility_Rate))

births_deaths_clean <- births_deaths_data %>%
  select(Entity, Code, Year,
         Birth_Rate = `Birth rate - Sex: all - Age: all - Variant: estimates`,
         Death_Rate = `Death rate - Sex: all - Age: all - Variant: estimates`) %>%
  filter(!is.na(Birth_Rate))

child_mortality_clean <- child_mortality_data %>%
  select(Entity, Code, Year,
         Child_Mortality = `Child mortality rate - Sex: all - Variant: estimates`) %>%
  filter(!is.na(Child_Mortality))

pop_growth_clean <- pop_growth_data %>%
  select(Entity, Code, Year,
         Population_Growth_Rate = `Population growth rate - Sex: all - Age: all - Variant: estimates`) %>%
  filter(!is.na(Population_Growth_Rate))

# Merge all datasets
combined_data <- fertility_clean %>%
  full_join(births_deaths_clean, by = c("Entity", "Code", "Year")) %>%
  full_join(child_mortality_clean, by = c("Entity", "Code", "Year")) %>%
  full_join(pop_growth_clean, by = c("Entity", "Code", "Year")) %>%
  filter(!is.na(Entity), !is.na(Year)) %>%
  arrange(Entity, Year)

# Get list of countries with at least 5 data points
country_list <- combined_data %>%
  group_by(Entity) %>%
  summarise(n = n()) %>%
  filter(n >= 5) %>%
  arrange(Entity) %>%
  pull(Entity)

# Filter to valid countries
combined_data <- combined_data %>%
  filter(Entity %in% country_list)

# ==============================================================================
# USER INTERFACE
# ==============================================================================

ui <- fluidPage(
  # Custom CSS for better styling
  tags$head(
    tags$style(HTML("
      .title-panel {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        color: white;
        padding: 30px;
        margin-bottom: 30px;
        border-radius: 10px;
        box-shadow: 0 4px 6px rgba(0,0,0,0.1);
      }
      .title-panel h1 {
        margin: 0;
        font-weight: 600;
      }
      .title-panel p {
        margin: 10px 0 0 0;
        font-size: 16px;
        opacity: 0.95;
      }
      .well {
        background-color: #f8f9fa;
        border: 1px solid #e9ecef;
        border-radius: 8px;
      }
      .btn-primary {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        border: none;
        font-weight: 600;
        padding: 10px 30px;
      }
      .btn-primary:hover {
        background: linear-gradient(135deg, #5568d3 0%, #6941a0 100%);
      }
      .stats-output {
        background-color: white;
        padding: 20px;
        border-radius: 8px;
        border: 1px solid #e9ecef;
        margin-top: 20px;
        font-family: 'Courier New', monospace;
        font-size: 13px;
      }
    "))
  ),
  
  # Title Panel
  div(class = "title-panel",
    h1("Population & Fertility Data Explorer"),
    p("Interactive analysis of demographic relationships across countries")
  ),
  
  # Sidebar and Main Panel Layout
  sidebarLayout(
    # Sidebar with controls
    sidebarPanel(
      width = 3,
      
      # Country selector
      selectInput(
        inputId = "country",
        label = "Select Country:",
        choices = country_list,
        selected = "Kenya"
      ),
      
      hr(),
      
      # X-axis variable selector
      selectInput(
        inputId = "x_var",
        label = "X-axis Variable:",
        choices = c(
          "Fertility Rate" = "Fertility_Rate",
          "Birth Rate" = "Birth_Rate",
          "Death Rate" = "Death_Rate",
          "Child Mortality" = "Child_Mortality",
          "Population Growth Rate" = "Population_Growth_Rate"
        ),
        selected = "Fertility_Rate"
      ),
      
      # Y-axis variable selector
      selectInput(
        inputId = "y_var",
        label = "Y-axis Variable:",
        choices = c(
          "Child Mortality" = "Child_Mortality",
          "Birth Rate" = "Birth_Rate",
          "Fertility Rate" = "Fertility_Rate",
          "Population Growth Rate" = "Population_Growth_Rate",
          "Death Rate" = "Death_Rate"
        ),
        selected = "Child_Mortality"
      ),
      
      hr(),
      
      # Analyze button
      actionButton(
        inputId = "analyze",
        label = "Analyze Relationship",
        class = "btn-primary",
        icon = icon("chart-line"),
        width = "100%"
      ),
      
      br(), br(),
      
      # Info box
      div(
        style = "background-color: #e7f3ff; padding: 15px; border-radius: 8px; border-left: 4px solid #2196F3;",
        icon("info-circle"), strong(" How to use:"),
        br(), br(),
        "1. Select a country", br(),
        "2. Choose X and Y variables", br(),
        "3. Click 'Analyze Relationship'", br(),
        "4. View results below"
      )
    ),
    
    # Main panel with outputs
    mainPanel(
      width = 9,
      
      # Plot output
      div(
        style = "background-color: white; padding: 20px; border-radius: 8px; border: 1px solid #e9ecef;",
        plotlyOutput("scatterplot", height = "500px")
      ),
      
      br(),
      
      # Tabs for different statistical outputs
      tabsetPanel(
        type = "tabs",
        
        tabPanel(
          "Correlation Analysis",
          icon = icon("calculator"),
          div(
            class = "stats-output",
            verbatimTextOutput("correlation_output")
          )
        ),
        
        tabPanel(
          "Regression Analysis",
          icon = icon("chart-line"),
          div(
            class = "stats-output",
            verbatimTextOutput("regression_output")
          )
        ),
        
        tabPanel(
          "Data Summary",
          icon = icon("table"),
          div(
            class = "stats-output",
            verbatimTextOutput("data_summary")
          )
        )
      )
    )
  ),
  
  # Footer
  hr(),
  div(
    style = "text-align: center; color: #6c757d; padding: 20px;",
    p("Created with R Shiny | Data source: Our World in Data"),
    p("© 2024 Population Growth Analysis Project")
  )
)

# ==============================================================================
# SERVER LOGIC
# ==============================================================================

server <- function(input, output, session) {
  
  # Reactive: Filter data based on selected country
  filtered_data <- reactive({
    combined_data %>%
      filter(Entity == input$country) %>%
      select(Year, all_of(c(input$x_var, input$y_var))) %>%
      filter(!is.na(.data[[input$x_var]]), !is.na(.data[[input$y_var]]))
  })
  
  # Reactive: Get nice variable names for display
  get_var_name <- function(var_code) {
    var_names <- c(
      "Fertility_Rate" = "Fertility Rate",
      "Birth_Rate" = "Birth Rate",
      "Death_Rate" = "Death Rate",
      "Child_Mortality" = "Child Mortality Rate",
      "Population_Growth_Rate" = "Population Growth Rate"
    )
    return(var_names[var_code])
  }
  
  # Output: Scatterplot with regression line
  output$scatterplot <- renderPlotly({
    # Wait for analyze button
    input$analyze
    
    isolate({
      data <- filtered_data()
      
      if (nrow(data) < 3) {
        # Not enough data points
        plot_ly() %>%
          layout(
            title = list(
              text = paste("Insufficient data for", input$country),
              font = list(size = 18)
            ),
            annotations = list(
              text = "Please select a different country or variable combination",
              x = 0.5, y = 0.5,
              xref = "paper", yref = "paper",
              showarrow = FALSE,
              font = list(size = 16)
            )
          )
      } else {
        # Create scatterplot
        x_var <- input$x_var
        y_var <- input$y_var
        x_name <- get_var_name(x_var)
        y_name <- get_var_name(y_var)
        
        # Fit linear model for regression line
        fit <- lm(data[[y_var]] ~ data[[x_var]])
        data$predicted <- predict(fit)
        
        plot_ly(data = data) %>%
          add_trace(
            x = ~get(x_var), 
            y = ~get(y_var),
            type = 'scatter',
            mode = 'markers',
            name = 'Data Points',
            marker = list(
              size = 10,
              color = '#667eea',
              line = list(color = '#764ba2', width = 1)
            ),
            text = ~paste("Year:", Year),
            hovertemplate = paste(
              "<b>Year:</b> %{text}<br>",
              "<b>", x_name, ":</b> %{x:.2f}<br>",
              "<b>", y_name, ":</b> %{y:.2f}<br>",
              "<extra></extra>"
            )
          ) %>%
          add_trace(
            x = ~get(x_var),
            y = ~predicted,
            type = 'scatter',
            mode = 'lines',
            name = 'Regression Line',
            line = list(color = '#dc3545', width = 3)
          ) %>%
          layout(
            title = list(
              text = paste("<b>", y_name, "vs.", x_name, "</b><br>",
                          "<sub>", input$country, "</sub>"),
              font = list(size = 20)
            ),
            xaxis = list(
              title = x_name,
              titlefont = list(size = 14, family = "Arial, sans-serif"),
              gridcolor = '#e9ecef'
            ),
            yaxis = list(
              title = y_name,
              titlefont = list(size = 14, family = "Arial, sans-serif"),
              gridcolor = '#e9ecef'
            ),
            plot_bgcolor = '#f8f9fa',
            paper_bgcolor = 'white',
            hovermode = 'closest',
            showlegend = TRUE,
            legend = list(x = 0.02, y = 0.98)
          )
      }
    })
  })
  
  # Output: Correlation test results
  output$correlation_output <- renderPrint({
    input$analyze
    
    isolate({
      data <- filtered_data()
      
      if (nrow(data) < 3) {
        cat("Insufficient data for correlation analysis.\n")
        cat("At least 3 observations are required.\n")
        cat("\nCurrent observations:", nrow(data))
      } else {
        cat("═══════════════════════════════════════════════════════════\n")
        cat("              PEARSON CORRELATION TEST\n")
        cat("═══════════════════════════════════════════════════════════\n\n")
        
        cat("Country:", input$country, "\n")
        cat("Sample Size:", nrow(data), "observations\n")
        cat("Year Range:", min(data$Year), "to", max(data$Year), "\n\n")
        
        cat("Variables:\n")
        cat("  X:", get_var_name(input$x_var), "\n")
        cat("  Y:", get_var_name(input$y_var), "\n\n")
        
        cat("───────────────────────────────────────────────────────────\n\n")
        
        # Perform correlation test
        cor_test <- cor.test(data[[input$x_var]], data[[input$y_var]])
        
        cat("Correlation coefficient (r):", round(cor_test$estimate, 4), "\n")
        cat("P-value:", format.pval(cor_test$p.value, digits = 4), "\n")
        cat("95% Confidence Interval: [", 
            round(cor_test$conf.int[1], 4), ", ",
            round(cor_test$conf.int[2], 4), "]\n\n", sep = "")
        
        # Interpretation
        cat("───────────────────────────────────────────────────────────\n")
        cat("INTERPRETATION:\n\n")
        
        r_val <- abs(cor_test$estimate)
        if (cor_test$p.value < 0.001) {
          sig_text <- "highly significant (p < 0.001)"
        } else if (cor_test$p.value < 0.01) {
          sig_text <- "very significant (p < 0.01)"
        } else if (cor_test$p.value < 0.05) {
          sig_text <- "significant (p < 0.05)"
        } else {
          sig_text <- "not significant (p >= 0.05)"
        }
        
        strength <- if (r_val < 0.3) "weak" else if (r_val < 0.7) "moderate" else "strong"
        direction <- if (cor_test$estimate > 0) "positive" else "negative"
        
        cat("There is a", strength, direction, "correlation that is", sig_text, ".\n")
        
        if (cor_test$p.value < 0.05) {
          cat("\nWe reject the null hypothesis (H₀: r = 0).\n")
          cat("Conclusion: The variables are significantly correlated.\n")
        } else {
          cat("\nWe fail to reject the null hypothesis (H₀: r = 0).\n")
          cat("Conclusion: No significant correlation detected.\n")
        }
      }
    })
  })
  
  # Output: Linear regression results
  output$regression_output <- renderPrint({
    input$analyze
    
    isolate({
      data <- filtered_data()
      
      if (nrow(data) < 3) {
        cat("Insufficient data for regression analysis.\n")
        cat("At least 3 observations are required.\n")
        cat("\nCurrent observations:", nrow(data))
      } else {
        cat("═══════════════════════════════════════════════════════════\n")
        cat("              LINEAR REGRESSION ANALYSIS\n")
        cat("═══════════════════════════════════════════════════════════\n\n")
        
        cat("Model:", get_var_name(input$y_var), "~", get_var_name(input$x_var), "\n")
        cat("Country:", input$country, "\n")
        cat("Sample Size:", nrow(data), "observations\n\n")
        
        cat("───────────────────────────────────────────────────────────\n\n")
        
        # Fit linear model
        model <- lm(data[[input$y_var]] ~ data[[input$x_var]])
        
        # Print summary
        print(summary(model))
        
        cat("\n───────────────────────────────────────────────────────────\n")
        cat("INTERPRETATION:\n\n")
        
        coef_val <- coef(model)[2]
        intercept <- coef(model)[1]
        r_squared <- summary(model)$r.squared
        
        cat("Regression Equation:\n")
        cat(sprintf("  %s = %.4f + %.4f × %s\n\n",
                   get_var_name(input$y_var),
                   intercept,
                   coef_val,
                   get_var_name(input$x_var)))
        
        cat(sprintf("For every 1-unit increase in %s,\n", get_var_name(input$x_var)))
        cat(sprintf("%s %s by %.4f units.\n\n",
                   get_var_name(input$y_var),
                   if(coef_val > 0) "increases" else "decreases",
                   abs(coef_val)))
        
        cat(sprintf("The model explains %.2f%% of the variance in %s.\n",
                   r_squared * 100,
                   get_var_name(input$y_var)))
      }
    })
  })
  
  # Output: Data summary
  output$data_summary <- renderPrint({
    input$analyze
    
    isolate({
      data <- filtered_data()
      
      cat("═══════════════════════════════════════════════════════════\n")
      cat("                    DATA SUMMARY\n")
      cat("═══════════════════════════════════════════════════════════\n\n")
      
      cat("Country:", input$country, "\n")
      cat("Number of observations:", nrow(data), "\n")
      cat("Year Range:", min(data$Year), "to", max(data$Year), "\n\n")
      
      cat("───────────────────────────────────────────────────────────\n\n")
      
      if (nrow(data) > 0) {
        cat("DESCRIPTIVE STATISTICS:\n\n")
        
        # X variable stats
        x_var <- input$x_var
        cat(get_var_name(x_var), ":\n")
        cat(sprintf("  Mean:   %.4f\n", mean(data[[x_var]], na.rm = TRUE)))
        cat(sprintf("  Median: %.4f\n", median(data[[x_var]], na.rm = TRUE)))
        cat(sprintf("  SD:     %.4f\n", sd(data[[x_var]], na.rm = TRUE)))
        cat(sprintf("  Min:    %.4f\n", min(data[[x_var]], na.rm = TRUE)))
        cat(sprintf("  Max:    %.4f\n\n", max(data[[x_var]], na.rm = TRUE)))
        
        # Y variable stats
        y_var <- input$y_var
        cat(get_var_name(y_var), ":\n")
        cat(sprintf("  Mean:   %.4f\n", mean(data[[y_var]], na.rm = TRUE)))
        cat(sprintf("  Median: %.4f\n", median(data[[y_var]], na.rm = TRUE)))
        cat(sprintf("  SD:     %.4f\n", sd(data[[y_var]], na.rm = TRUE)))
        cat(sprintf("  Min:    %.4f\n", min(data[[y_var]], na.rm = TRUE)))
        cat(sprintf("  Max:    %.4f\n", max(data[[y_var]], na.rm = TRUE)))
      } else {
        cat("No data available for the selected combination.\n")
      }
    })
  })
}

# ==============================================================================
# RUN APPLICATION
# ==============================================================================

shinyApp(ui = ui, server = server)

