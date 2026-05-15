# ==============================================================================
#  Funciones para Pruebas Chi-Cuadrada (χ²)
# Práctica #1: Implementación de Pruebas χ² mediante Programación en R
#
# Dependencias: R6, ggplot2 (se cargan desde main.R)
#
# Contenido:
#   1. generar_probabilidades() - Generador de vectores de probabilidad (5 dist.)
#   2. validar_esperadas()      - Validación de frecuencias esperadas (E_i >= 5)
#   3. calcular_asociacion()    - Medidas de asociación (Phi, C Pearson, V Cramér)
#   4. ChiSquareTest (R6)       - Clase base con lógica común
#   5. GoodnessOfFit (R6)       - Prueba de Bondad de Ajuste + visualización
#   6. IndependenceTest (R6)    - Prueba de Independencia + Yates + asociación
#   7. HomogeneityTest (R6)     - Prueba de Homogeneidad
#   8. tabla_comparativa_bondad() - Tabla resumen comparativa (Tabla I)
# ==============================================================================
library(R6)

# ==============================================================================
# 1. GENERADOR DE PROBABILIDADES
# ==============================================================================
generar_probabilidades <- function(dist_type, params, categorias,
                                   breaks = NULL, acumular_ultimo = FALSE) {
  k <- length(categorias)
  x <- as.numeric(categorias)
  
  probs <- switch(tolower(dist_type),
                  "uniforme" = , "uniform" = {
                    rep(1 / k, k)
                  },
                  "binomial" = {
                    if (is.null(params$size) || is.null(params$prob))
                      stop("Binomial requiere parametros: size (n) y prob (p)")
                    dbinom(x, size = params$size, prob = params$prob)
                  },
                  "poisson" = {
                    if (is.null(params$lambda))
                      stop("Poisson requiere parametro: lambda")
                    dpois(x, lambda = params$lambda)
                  },
                  "normal" = {
                    if (is.null(params$mean) || is.null(params$sd))
                      stop("Normal requiere parametros: mean y sd")
                    if (is.null(breaks)) {
                      breaks <- c(-Inf, (x[-length(x)] + x[-1]) / 2, Inf)
                    }
                    pnorm(breaks[-1], mean = params$mean, sd = params$sd) -
                      pnorm(breaks[-(length(breaks))], mean = params$mean, sd = params$sd)
                  },
                  "exponencial" = , "exponential" = {
                    if (is.null(params$rate))
                      stop("Exponencial requiere parametro: rate")
                    if (is.null(breaks)) {
                      breaks <- c(x[1], (x[-length(x)] + x[-1]) / 2, Inf)
                      if (x[1] == 0) breaks[1] <- 0
                    }
                    pexp(breaks[-1], rate = params$rate) -
                      pexp(breaks[-(length(breaks))], rate = params$rate)
                  },
                  stop(paste("Distribucion no reconocida:", dist_type,
                             "\nOpciones validas: uniforme, binomial, poisson, normal, exponencial"))
  )
  
  if (acumular_ultimo && k > 1) {
    probs[k] <- 1 - sum(probs[1:(k - 1)])
  }
  
  probs <- probs / sum(probs)
  return(probs)
}

# ==============================================================================
# 2. VALIDACIÓN DE FRECUENCIAS ESPERADAS
# ==============================================================================
validar_esperadas <- function(expected) {
  n_validas <- sum(expected >= 5)
  n_total <- length(expected)
  pct_validas <- (n_validas / n_total) * 100
  es_valida <- pct_validas >= 80
  
  cat(sprintf("   Validacion E_i >= 5: %d/%d (%.1f%%) -> %s\n",
              n_validas, n_total, pct_validas,
              ifelse(es_valida, "VALIDA", "PRECAUCION: < 80%")))
  return(es_valida)
}

# ==============================================================================
# 3. MEDIDAS DE ASOCIACIÓN
# ==============================================================================
calcular_asociacion <- function(chi2, n, r, c_cols) {
  medidas <- list()
  if (r == 2 && c_cols == 2) {
    medidas$phi <- sqrt(chi2 / n)
    cat(sprintf("    Coeficiente Phi: %.4f\n", medidas$phi))
  }
  medidas$C_pearson <- sqrt(chi2 / (chi2 + n))
  cat(sprintf("    C de Pearson:    %.4f\n", medidas$C_pearson))
  k <- min(r - 1, c_cols - 1)
  medidas$V_cramer <- sqrt(chi2 / (n * k))
  cat(sprintf("    V de Cramer:     %.4f\n", medidas$V_cramer))
  return(medidas)
}

# ==============================================================================
# 4. CLASE BASE: ChiSquareTest
# ==============================================================================
ChiSquareTest <- R6Class("ChiSquareTest",
                         public = list(
                           observed = NULL,
                           expected = NULL,
                           chisq_stat = NULL,
                           df = NULL,
                           p_value = NULL,
                           alpha = 0.05,
                           yates_applied = FALSE,
                           
                           initialize = function(observed, alpha = 0.05) {
                             self$observed <- observed
                             self$alpha <- alpha
                           },
                           
                           get_decision = function() {
                             if (self$p_value < self$alpha) "Rechazar H0" else "No Rechazar H0"
                           },
                           
                           print_results = function(titulo = "Prueba Chi-Cuadrada") {
                             chi2_crit <- qchisq(1 - self$alpha, self$df)
                             cat(sprintf("\n  --- %s ---\n", titulo))
                             cat(sprintf("  Estadistico Chi2_obs : %.4f\n", self$chisq_stat))
                             cat(sprintf("  Grados de libertad   : %d\n", self$df))
                             cat(sprintf("  Chi2_crit (alpha=%.2f): %.4f\n", self$alpha, chi2_crit))
                             cat(sprintf("  P-valor              : %.6f\n", self$p_value))
                             if (self$yates_applied) {
                               cat("  [Correccion de Yates aplicada automáticamente]\n")
                             }
                             cat(sprintf("  Decision             : %s\n", self$get_decision()))
                           }
                         )
)

# ==============================================================================
# 5. CLASE: Prueba de Bondad de Ajuste (GoodnessOfFit) - MODIFICADA
# ==============================================================================
GoodnessOfFit <- R6Class("GoodnessOfFit",
                         inherit = ChiSquareTest,
                         public = list(
                           dist_type = NULL,
                           params = NULL,
                           categories = NULL,
                           probs = NULL,
                           original_categories = NULL,
                           
                           initialize = function(observed_vector, categories = NULL, alpha = 0.05) {
                             super$initialize(observed_vector, alpha)
                             if (is.null(categories)) {
                               self$categories <- seq_along(observed_vector) - 1
                             } else {
                               self$categories <- categories
                             }
                             self$original_categories <- self$categories
                           },
                           
                           fit_distribution = function(dist_type, params_list = list(),
                                                       n_params_estimated = NULL, breaks = NULL,
                                                       acumular_ultimo = FALSE) {
                             self$dist_type <- dist_type
                             n <- sum(self$observed)
                             x <- as.numeric(self$categories)
                             n_estimated <- 0  
                             dtype <- tolower(dist_type)
                             
                             # --- AUTO-ESTIMACIÓN ---
                             if (dtype %in% c("poisson")) {
                               if (is.null(params_list$lambda)) {
                                 params_list$lambda <- sum(x * self$observed) / n
                                 n_estimated <- n_estimated + 1
                               }
                             }
                             if (dtype %in% c("binomial")) {
                               if (is.null(params_list$size)) params_list$size <- max(x)
                               if (is.null(params_list$prob)) {
                                 params_list$prob <- (sum(x * self$observed) / n) / params_list$size
                                 n_estimated <- n_estimated + 1
                               }
                             }
                             if (dtype %in% c("normal")) {
                               media <- sum(x * self$observed) / n
                               varianza <- sum((x - media)^2 * self$observed) / (n - 1)
                               if (is.null(params_list$mean)) { params_list$mean <- media; n_estimated <- n_estimated + 1 }
                               if (is.null(params_list$sd)) { params_list$sd <- sqrt(varianza); n_estimated <- n_estimated + 1 }
                             }
                             if (dtype %in% c("exponencial", "exponential")) {
                               if (is.null(params_list$rate)) {
                                 media <- sum(x * self$observed) / n
                                 params_list$rate <- if(media > 0) 1/media else 1
                                 n_estimated <- n_estimated + 1
                               }
                             }
                             
                             self$params <- params_list
                             if (is.null(n_params_estimated)) n_params_estimated <- n_estimated
                             
                             self$probs <- generar_probabilidades(dist_type, params_list, self$categories, breaks, acumular_ultimo)
                             self$expected <- self$probs * n
                             while(any(self$expected < 5) && length(self$expected) > (n_params_estimated + 1)) {
                               idx_bajo <- which(self$expected < 5)
                               i <- idx_bajo[length(idx_bajo)]
                               
                               if (i > 1) {
                                 self$observed[i-1] <- self$observed[i-1] + self$observed[i]
                                 self$probs[i-1] <- self$probs[i-1] + self$probs[i]
                                 self$expected[i-1] <- self$expected[i-1] + self$expected[i]
                                 
                                 self$categories[i-1] <- paste0(self$categories[i-1], "+")
                                 
                                 self$observed <- self$observed[-i]
                                 self$probs <- self$probs[-i]
                                 self$expected <- self$expected[-i]
                                 self$categories <- self$categories[-i]
                               } else {
                                 
                                 self$observed[i+1] <- self$observed[i+1] + self$observed[i]
                                 self$probs[i+1] <- self$probs[i+1] + self$probs[i]
                                 self$expected[i+1] <- self$expected[i+1] + self$expected[i]
                                 self$observed <- self$observed[-i]
                                 self$probs <- self$probs[-i]
                                 self$expected <- self$expected[-i]
                                 self$categories <- self$categories[-i]
                               }
                             }
                             
                             validar_esperadas(self$expected)
                             
                             k <- length(self$observed)
                             self$df <- k - 1 - n_params_estimated
                             if (self$df < 1) self$df <- 1
                             
                             self$chisq_stat <- sum((self$observed - self$expected)^2 / self$expected)
                             self$p_value <- pchisq(self$chisq_stat, self$df, lower.tail = FALSE)
                             
                             invisible(self)
                           },
                           
                           plot_fit = function(guardar = FALSE, ruta = NULL) {
                             df_obs <- data.frame(Categoria = factor(self$categories, levels = self$categories),
                                                  Frecuencia = self$observed, Tipo = "Observado")
                             df_exp <- data.frame(Categoria = factor(self$categories, levels = self$categories),
                                                  Frecuencia = round(self$expected, 2), Tipo = "Esperado")
                             df_plot <- rbind(df_obs, df_exp)
                             
                             p <- ggplot(df_plot, aes(x = Categoria, y = Frecuencia, fill = Tipo)) +
                               geom_bar(stat = "identity", position = "dodge", width = 0.7) +
                               theme_minimal(base_size = 12) +
                               labs(title = paste("Bondad de Ajuste -", toupper(self$dist_type)),
                                    subtitle = sprintf("Chi2 = %.4f | df = %d | p = %.4f | %s",
                                                       self$chisq_stat, self$df, self$p_value, self$get_decision()),
                                    x = "Categoria", y = "Frecuencia", fill = "") +
                               scale_fill_manual(values = c("Observado" = "#2196F3", "Esperado" = "#FF9800")) +
                               theme(plot.title = element_text(face = "bold", hjust = 0.5),
                                     plot.subtitle = element_text(hjust = 0.5, size = 10),
                                     legend.position = "bottom")
                             
                             if (guardar && !is.null(ruta)) ggsave(ruta, plot = p, width = 8, height = 5, dpi = 150)
                             print(p)
                             invisible(p)
                           },
                           
                           print_detail_table = function() {
                             k <- length(self$observed)
                             cat(sprintf("\n  %s (REAGRUPADO SI APLICA)\n", toupper(self$dist_type)))
                             cat("  -------------------------------------------------\n")
                             cat("   i   |  Oi  |  Pi      |  Ei      | (O-E)^2/E\n")
                             cat("  -------------------------------------------------\n")
                             for (i in seq_len(k)) {
                               oi <- self$observed[i]; pi <- self$probs[i]; ei <- self$expected[i]
                               chi_part <- (oi - ei)^2 / ei
                               alerta <- ifelse(ei < 5, "*", " ")
                               cat(sprintf("  %2d %s | %3d  | %.5f | %7.2f | %7.4f  (%s)\n",
                                           i, alerta, as.integer(oi), pi, ei, chi_part, self$categories[i]))
                             }
                             cat("  -------------------------------------------------\n")
                             cat(sprintf("  Chi2 = %.4f   |   gl = %d\n", self$chisq_stat, self$df))
                           }
                         )
)

# ==============================================================================
# 6. CLASE: Prueba de Independencia (IndependenceTest)
# ==============================================================================
IndependenceTest <- R6Class("IndependenceTest",
                            inherit = ChiSquareTest,
                            public = list(
                              contingency_table = NULL,
                              association_measures = NULL,
                              
                              initialize = function(contingency_table, alpha = 0.05) {
                                self$contingency_table <- as.matrix(contingency_table)
                                super$initialize(self$contingency_table, alpha)
                              },
                              
                              run_test = function() {
                                tabla <- self$contingency_table
                                n <- sum(tabla); r <- nrow(tabla); c_cols <- ncol(tabla)
                                row_sums <- rowSums(tabla); col_sums <- colSums(tabla)
                                self$expected <- outer(row_sums, col_sums) / n
                                self$df <- (r - 1) * (c_cols - 1)
                                validar_esperadas(self$expected)
                                use_yates <- (self$df == 1) && any(self$expected < 5)
                                self$yates_applied <- use_yates
                                if (use_yates) {
                                  self$chisq_stat <- sum((abs(tabla - self$expected) - 0.5)^2 / self$expected)
                                } else {
                                  self$chisq_stat <- sum((tabla - self$expected)^2 / self$expected)
                                }
                                self$p_value <- pchisq(self$chisq_stat, self$df, lower.tail = FALSE)
                                self$association_measures <- calcular_asociacion(self$chisq_stat, n, r, c_cols)
                                invisible(self)
                              },
                              
                              print_results = function() {
                                super$print_results("Prueba de Independencia")
                                print(self$contingency_table)
                              }
                            )
)

# ==============================================================================
# 7. CLASE: Prueba de Homogeneidad (HomogeneityTest)
# ==============================================================================
HomogeneityTest <- R6Class("HomogeneityTest",
                           inherit = ChiSquareTest,
                           public = list(
                             contingency_table = NULL,
                             population_names = NULL,
                             
                             initialize = function(contingency_table, population_names = NULL, alpha = 0.05) {
                               self$contingency_table <- as.matrix(contingency_table)
                               super$initialize(self$contingency_table, alpha)
                               if (is.null(population_names)) {
                                 self$population_names <- paste("Poblacion", 1:nrow(self$contingency_table))
                               } else { self$population_names <- population_names }
                             },
                             
                             run_test = function() {
                               tabla <- self$contingency_table
                               n <- sum(tabla); r <- nrow(tabla); c_cols <- ncol(tabla)
                               row_sums <- rowSums(tabla); col_sums <- colSums(tabla)
                               self$expected <- outer(row_sums, col_sums) / n
                               self$df <- (r - 1) * (c_cols - 1)
                               validar_esperadas(self$expected)
                               use_yates <- (self$df == 1) && any(self$expected < 5)
                               self$yates_applied <- use_yates
                               if (use_yates) {
                                 self$chisq_stat <- sum((abs(tabla - self$expected) - 0.5)^2 / self$expected)
                               } else {
                                 self$chisq_stat <- sum((tabla - self$expected)^2 / self$expected)
                               }
                               self$p_value <- pchisq(self$chisq_stat, self$df, lower.tail = FALSE)
                               invisible(self)
                             },
                             
                             print_results = function() {
                               super$print_results("Prueba de Homogeneidad")
                               print(self$contingency_table)
                             }
                           )
)

# ==============================================================================
# 8. FUNCIÓN: Tabla Comparativa de Bondad de Ajuste
# ==============================================================================
tabla_comparativa_bondad <- function(resultados_lista, alpha = 0.05) {
  n <- length(resultados_lista)
  tabla <- data.frame(Distribucion = character(n), Chi2_obs = numeric(n),
                      df = integer(n), Chi2_crit = numeric(n),
                      P_valor = numeric(n), Decision = character(n),
                      stringsAsFactors = FALSE)
  for (i in seq_along(resultados_lista)) {
    res <- resultados_lista[[i]]
    chi2_crit <- qchisq(1 - alpha, res$df)
    tabla$Distribucion[i] <- toupper(res$dist_type)
    tabla$Chi2_obs[i] <- round(res$chisq_stat, 4)
    tabla$df[i] <- res$df
    tabla$Chi2_crit[i] <- round(chi2_crit, 4)
    tabla$P_valor[i] <- round(res$p_value, 6)
    tabla$Decision[i] <- res$get_decision()
  }
  return(tabla)
}