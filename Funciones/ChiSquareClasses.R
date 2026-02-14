library(R6)
library(ggplot2)
library(dplyr)
library(tidyr)

# Clase Base: ChiSquareTest
# Maneja la lógica común y almacenamiento de resultados
ChiSquareTest <- R6Class("ChiSquareTest",
  public = list(
    observed = NULL,
    expected = NULL,
    chisq_stat = NULL,
    df = NULL,
    p_value = NULL,
    alpha = 0.05,
    
    initialize = function(observed, alpha = 0.05) {
      self$observed <- observed
      self$alpha <- alpha
    },
    
    # Método para reportar resultados en consola
    print_results = function() {
      cat("\n--- Resultados de la Prueba Chi-Cuadrada ---\n")
      cat(sprintf("Estadístico Chi^2: %.4f\n", self$chisq_stat))
      cat(sprintf("Grados de libertad: %d\n", self$df))
      cat(sprintf("P-valor: %.4e\n", self$p_value))
      decision <- if(self$p_value < self$alpha) "Rechazar H0 (Significativo)" else "No Rechazar H0"
      cat(sprintf("Decisión (alpha=%.2f): %s\n", self$alpha, decision))
    }
  )
)

# Subclase: Prueba de Independencia / Homogeneidad
# Implementa Yates y Medidas de Asociación [cite: 7, 28, 45]
IndependenceTest <- R6Class("IndependenceTest",
  inherit = ChiSquareTest,
  public = list(
    contingency_table = NULL,
    association_measure = NULL,
    
    initialize = function(contingency_table) {
      self$contingency_table <- as.matrix(contingency_table)
      super$initialize(self$contingency_table)
    },
    
    run_test = function() {
      n <- sum(self$contingency_table)
      rows <- nrow(self$contingency_table)
      cols <- ncol(self$contingency_table)
      
      # Cálculo de frecuencias esperadas
      row_sums <- rowSums(self$contingency_table)
      col_sums <- colSums(self$contingency_table)
      self$expected <- outer(row_sums, col_sums) / n
      
      self$df <- (rows - 1) * (cols - 1)
      
      # Lógica para Corrección de Yates [cite: 7, 8]
      # Se aplica si df=1 (tabla 2x2) y alguna Esperada < 5
      use_yates <- (self$df == 1) && any(self$expected < 5)
      
      if (use_yates) {
        cat(">> Aplicando Corrección de Yates (df=1 y E < 5)\n")
        # Fórmula Yates: sum((|O-E| - 0.5)^2 / E) 
        term <- (abs(self$contingency_table - self$expected) - 0.5)^2 / self$expected
        self$chisq_stat <- sum(term)
      } else {
        # Fórmula estándar [cite: 20]
        self$chisq_stat <- sum((self$contingency_table - self$expected)^2 / self$expected)
      }
      
      self$p_value <- pchisq(self$chisq_stat, self$df, lower.tail = FALSE)
      self$calculate_association(n, rows, cols)
    },
    
    # Cálculo de medidas de asociación [cite: 28, 30, 32]
    calculate_association = function(n, r, c) {
      if (r == 2 && c == 2) {
        # Coeficiente Phi
        phi <- sqrt(self$chisq_stat / n)
        self$association_measure <- list(name = "Phi", value = phi)
      } else {
        # V de Cramér (más robusta)
        v <- sqrt(self$chisq_stat / (n * min(r-1, c-1)))
        self$association_measure <- list(name = "V de Cramér", value = v)
      }
      # Nota: También se podría implementar Pearson C aquí si se prefiere
    }
  )
)

# Subclase: Prueba de Bondad de Ajuste
# Implementa comparación con distribuciones teóricas [cite: 23, 42]
GoodnessOfFit <- R6Class("GoodnessOfFit",
  inherit = ChiSquareTest,
  public = list(
    dist_type = NULL,
    params = NULL,
    categories = NULL,
    
    initialize = function(observed_vector, categories = NULL) {
      # observed_vector: frecuencias observadas
      super$initialize(observed_vector)
      if(is.null(categories)) self$categories <- 1:length(observed_vector) else self$categories <- categories
    },
    
    # Generador de Probabilidades según distribución [cite: 42]
    fit_distribution = function(dist_type, params_list) {
      self$dist_type <- dist_type
      self$params <- params_list
      n <- sum(self$observed)
      k <- length(self$observed)
      
      probs <- numeric(k)
      x <- as.numeric(self$categories) # Asumiendo categorías numéricas para el cálculo
      
      # Switch para seleccionar distribución
      probs <- switch(dist_type,
        "poisson" = dpois(x, lambda = params_list$lambda),
        "binomial" = dbinom(x, size = params_list$size, prob = params_list$prob),
        "normal"  = {
           # Discretización simple para ejemplo (idealmente usar rangos)
           dnorm(x, mean = params_list$mean, sd = params_list$sd)
        },
        "uniform" = rep(1/k, k),
        "exponential" = dexp(x, rate = params_list$rate)
      )
      
      # Normalizar probabilidades para que sumen 1
      probs <- probs / sum(probs)
      self$expected <- probs * n
      
      # Cálculo de Chi2 y DF
      # DF = m - 1 - p (donde p es num parámetros estimados) [cite: 23]
      p_params <- length(params_list)
      self$df <- k - 1 - p_params
      
      self$chisq_stat <- sum((self$observed - self$expected)^2 / self$expected)
      self$p_value <- pchisq(self$chisq_stat, self$df, lower.tail = FALSE)
    },
    
    # Visualización con ggplot2 [cite: 46]
    plot_fit = function() {
      df_plot <- data.frame(
        Categoria = factor(self$categories),
        Observado = self$observed,
        Esperado = self$expected
      ) %>%
        pivot_longer(cols = c("Observado", "Esperado"), names_to = "Tipo", values_to = "Frecuencia")
      
      p <- ggplot(df_plot, aes(x = Categoria, y = Frecuencia, fill = Tipo)) +
        geom_bar(stat = "identity", position = "dodge") +
        theme_minimal() +
        labs(title = paste("Bondad de Ajuste - Distribución", toupper(self$dist_type)),
             subtitle = sprintf("Chi2: %.2f, p-valor: %.4f", self$chisq_stat, self$p_value)) +
        scale_fill_manual(values = c("Observado" = "#1f77b4", "Esperado" = "#ff7f0e"))
      
      print(p)
    }
  )
)
