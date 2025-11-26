# Base image
FROM rocker/shiny:latest

# Install system dependencies required for R packages
RUN apt-get update && apt-get install -y \
    libcurl4-gnutls-dev \
    libcairo2-dev \
    libxt-dev \
    libssl-dev \
    libxml2-dev \
    && rm -rf /var/lib/apt/lists/*

# Install R packages
RUN R -e "install.packages(c('bslib', 'ggplot2', 'dplyr', 'DT', 'corrplot', 'plotly', 'naniar', 'caret', 'ranger', 'xgboost'), repos='https://cran.rstudio.com/')"

# Copy the application code
COPY . /srv/shiny-server/

# Expose port
EXPOSE 3838

# Run the application
CMD ["R", "-e", "shiny::runApp('/srv/shiny-server/', host = '0.0.0.0', port = 3838)"]
