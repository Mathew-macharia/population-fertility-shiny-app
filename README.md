# Population & Fertility Data Explorer

An interactive R Shiny web application for exploring demographic relationships across 200+ countries, focusing on fertility rates, child mortality, birth rates, and population growth.

## Live Demo

**[View Live Application](https://mathew-macharia.shinyapps.io/populationgrowth_shinyapp/)**

## Overview

This application allows users to interactively explore relationships between demographic variables across countries. Users can select any country (Kenya by default) and analyze correlations between variables like fertility rate, child mortality, birth rate, and population growth rate.

## Features

- **Interactive Country Selection**: Explore data from 200+ countries
- **Flexible Variable Analysis**: Choose X and Y variables from 5 demographic indicators
- **Real-time Visualizations**: Dynamic scatterplots with regression lines using Plotly
- **Statistical Analysis**: Pearson correlation tests and linear regression with detailed summaries
- **Professional UI**: Clean, modern interface with tabbed results display

## Technology Stack

- R (Statistical computing)
- Shiny (Web application framework)
- Plotly (Interactive visualizations)
- tidyverse (dplyr, ggplot2, readr)
- HTML/CSS (Custom styling)

## Available Variables

- Fertility Rate
- Birth Rate  
- Death Rate
- Child Mortality Rate
- Population Growth Rate

## Statistical Methods

- Pearson correlation coefficient with 95% confidence intervals
- Linear regression analysis with model summaries
- Descriptive statistics (mean, median, SD, min, max)
- Hypothesis testing with p-values

## Data Sources

All demographic data sourced from [Our World in Data](https://ourworldindata.org/), compiled from:
- United Nations Population Division
- World Bank
- UNICEF
- WHO

## Academic Foundation

This project extends original statistical research analyzing demographic relationships in Kenya, transforming static analysis into an interactive, multi-country exploration tool. Key findings from original research:
- Strong positive correlation between fertility rate and child mortality (r = 0.737)
- Very strong positive correlation between birth rate and fertility rate (r = 0.976)

## Installation & Usage

### Requirements
```r
install.packages(c("shiny", "readr", "dplyr", "ggplot2", "plotly"))
```

### Run Locally
```r
setwd("path/to/PopulationGrowth_ShinyApp")
shiny::runApp()
```

### Deploy to shinyapps.io
```r
install.packages("rsconnect")
library(rsconnect)

# Configure account (get token from shinyapps.io dashboard)
rsconnect::setAccountInfo(name="username", token="...", secret="...")

# Deploy
rsconnect::deployApp()
```

## Project Structure

```
PopulationGrowth_ShinyApp/
├── app.R              # Main application (540+ lines)
├── data/              # CSV datasets
│   ├── fertility-rate-with-projections.csv
│   ├── births-and-deaths.csv
│   ├── child-mortality-vs-population-growth.csv
│   └── population-growth-rate-with-and-without-migration.csv
└── README.md          # This file
```

## Skills Demonstrated

- Statistical analysis and hypothesis testing
- R programming and Shiny framework
- Interactive data visualization
- Web application development
- Data cleaning and preprocessing
- UI/UX design
- Cloud deployment

## Author

Mathew Macharia  
Ashesi University  
Statistics Course Project

## License

Open source - available for educational purposes.
