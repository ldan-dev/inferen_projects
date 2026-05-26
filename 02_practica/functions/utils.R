# ==============================================================================
# utils.R: Funciones Utilitarias de Lectura e Inferencia
# ==============================================================================

library(dplyr)
library(ggplot2)
library(car)

# --- FUNCIÓN DE LECTURA Y PREPROCESAMIENTO GENÉRICO ---
cargar_y_limpiar <- function(datos, manejo_nas = "eliminar") {
  #
#   Carga y limpia un dataset:
#   - Elimina duplicados
#   - Maneja valores faltantes
#   - Convierte tipos de datos
#   
#   Args:
#     datos: DataFrame o nombre del dataset
#     manejo_nas: "eliminar" (omit), "mediana" (imputación) o "especifico"
#   
#   Returns:
#     DataFrame limpio
  #
  
  # Eliminar duplicados
  df <- distinct(datos)
  
  # Análisis de NAs
  porcentaje_nas <- colMeans(is.na(df))
  col_drop <- names(porcentaje_nas[porcentaje_nas > 0.60])
  
  if (length(col_drop) > 0) {
    cat("  Eliminando columnas con > 60% de NAs:", col_drop, "\n")
    df <- df %>% select(-any_of(col_drop))
  }
  
  # Manejo de valores faltantes
  if (manejo_nas == "eliminar") {
    df <- na.omit(df)
  } else if (manejo_nas == "mediana") {
    df <- df %>% 
      mutate(across(where(is.numeric), 
                    ~ifelse(is.na(.), median(., na.rm = TRUE), .)))
  }
  
  return(df)
}

# --- CÁLCULO DE ODDS RATIO ---
calcular_odds_ratio <- function(modelo, referencia = NULL) {
  #
#   Calcula Odds Ratios para un modelo logístico
#   
#   Args:
#     modelo: Objeto glm con familia binomial
#     referencia: Categoría de referencia (para multiclase)
#   
#   Returns:
#     DataFrame con coeficientes y OR interpretados
  #
  
  coef_modelo <- coef(modelo)
  se_modelo <- sqrt(diag(vcov(modelo)))
  
  odds_ratios <- data.frame(
    Variable = names(coef_modelo),
    Coeficiente = coef_modelo,
    Error_Estandar = se_modelo,
    Odds_Ratio = exp(coef_modelo),
    IC_Lower = exp(coef_modelo - 1.96 * se_modelo),
    IC_Upper = exp(coef_modelo + 1.96 * se_modelo),
    z_value = coef_modelo / se_modelo,
    p_value = 2 * (1 - pnorm(abs(coef_modelo / se_modelo)))
  )
  
  rownames(odds_ratios) <- NULL
  return(odds_ratios)
}

# --- DIAGNÓSTICO DE MULTICOLINEALIDAD (VIF) ---
diagnosticar_multicolinealidad <- function(modelo) {
  #
#   Calcula VIF para detectar multicolinealidad
#   
#   Args:
#     modelo: Objeto glm o lm
#   
#   Returns:
#     DataFrame con valores VIF y diagnóstico
  #
  
  vif_valores <- car::vif(modelo)
  
  diagnostico <- data.frame(
    Variable = names(vif_valores),
    VIF = as.numeric(vif_valores),
    Diagnostico = ifelse(as.numeric(vif_valores) > 10, 
                        "⚠️ ALTO (VIF > 10)",
                        ifelse(as.numeric(vif_valores) > 5,
                               "⚠️ MODERADO (5 < VIF ≤ 10)",
                               "✓ ACEPTABLE (VIF ≤ 5)"))
  )
  
  rownames(diagnostico) <- NULL
  return(diagnostico)
}

# --- DIAGNÓSTICO DE SOBREDISPERSIÓN (POISSON) ---
diagnosticar_sobredispersion <- function(modelo) {
  #
#   Diagnostica sobredispersión en modelos de Poisson
#   
#   Args:
#     modelo: Objeto glm con familia poisson
#   
#   Returns:
#     Lista con estadísticos de diagnóstico
  #
  
  y <- modelo$y
  media_y <- mean(y)
  var_y <- var(y)
  
  # Razón de dispersión
  razon_dispersion <- var_y / media_y
  
  # Chi-squared de Pearson
  residuos_pearson <- residuals(modelo, type = "pearson")
  chi2_pearson <- sum(residuos_pearson^2)
  df_residuales <- modelo$df.residual
  
  # Estadístico de dispersión
  dispersion_stat <- chi2_pearson / df_residuales
  
  resultado <- list(
    Media_Y = media_y,
    Varianza_Y = var_y,
    Razon_Varianza_Media = razon_dispersion,
    Chi2_Pearson = chi2_pearson,
    GL_Residuales = df_residuales,
    Estadistico_Dispersion = dispersion_stat,
    Conclusion = ifelse(razon_dispersion > 1.5,
                       "⚠️ SOBREDISPERSIÓN: Var > Media\nConsiderar modelo Quasi-Poisson o Binomial Negativa",
                       "✓ SUBDISPERSIÓN o DISTRIBUCIÓN APROPIADA")
  )
  
  return(resultado)
}

# --- R² AJUSTADO (LINEAL) ---
calcular_r2_ajustado <- function(modelo) {
  #
#   Calcula R² y R² Ajustado para modelos lineales
#   
#   Args:
#     modelo: Objeto lm
#   
#   Returns:
#     DataFrame con métricas de bondad de ajuste
  #
  
  summary_modelo <- summary(modelo)
  
  metricas <- data.frame(
    R_Cuadrado = round(summary_modelo$r.squared, 4),
    R_Cuadrado_Ajustado = round(summary_modelo$adj.r.squared, 4),
    F_Estadistico = round(summary_modelo$fstatistic[1], 4),
    P_Valor = format.pval(pf(summary_modelo$fstatistic[1], 
                             summary_modelo$fstatistic[2],
                             summary_modelo$fstatistic[3],
                             lower.tail = FALSE), 
                         digits = 6),
    AIC = round(AIC(modelo), 4),
    BIC = round(BIC(modelo), 4)
  )
  
  return(metricas)
}

# --- GENERACIÓN DE TABLA DE INFERENCIA ---
tabla_inferencia <- function(modelo, tipo_modelo = "lineal") {
  #
#   Genera tabla de inferencia para cualquier GLM
#   
#   Args:
#     modelo: Objeto del modelo entrenado
#     tipo_modelo: "lineal", "logistica" o "poisson"
#   
#   Returns:
#     DataFrame con coeficientes, SE, t/z, p-valor
  #
  
  summary_modelo <- summary(modelo)
  
  if (tipo_modelo %in% c("lineal", "gaussian")) {
    tabla <- data.frame(
      Coeficiente = rownames(summary_modelo$coefficients),
      Estimado = round(summary_modelo$coefficients[, 1], 6),
      Std_Error = round(summary_modelo$coefficients[, 2], 6),
      t_valor = round(summary_modelo$coefficients[, 3], 4),
      p_valor = format.pval(summary_modelo$coefficients[, 4], digits = 4),
      Significancia = ifelse(summary_modelo$coefficients[, 4] < 0.001, "***",
                            ifelse(summary_modelo$coefficients[, 4] < 0.01, "**",
                                  ifelse(summary_modelo$coefficients[, 4] < 0.05, "*",
                                        "")))
    )
  } else {
    tabla <- data.frame(
      Coeficiente = rownames(summary_modelo$coefficients),
      Estimado = round(summary_modelo$coefficients[, 1], 6),
      Std_Error = round(summary_modelo$coefficients[, 2], 6),
      z_valor = round(summary_modelo$coefficients[, 3], 4),
      p_valor = format.pval(summary_modelo$coefficients[, 4], digits = 4),
      Significancia = ifelse(summary_modelo$coefficients[, 4] < 0.001, "***",
                            ifelse(summary_modelo$coefficients[, 4] < 0.01, "**",
                                  ifelse(summary_modelo$coefficients[, 4] < 0.05, "*",
                                        "")))
    )
  }
  
  rownames(tabla) <- NULL
  return(tabla)
}

# --- EXPORTACIÓN DE RESULTADOS ---
exportar_resultados <- function(nombre_modelo, tabla_resultados, carpeta = "resultados") {
  #
#   Exporta tabla de resultados a CSV
#   
#   Args:
#     nombre_modelo: Nombre base del archivo
#     tabla_resultados: DataFrame con los resultados
#     carpeta: Ruta de la carpeta de destino
  #
  
  dir.create(carpeta, showWarnings = FALSE)
  nombre_archivo <- paste0(carpeta, "/", nombre_modelo, ".csv")
  write.csv(tabla_resultados, nombre_archivo, row.names = FALSE)
  
  cat("✓ Archivo exportado:", nombre_archivo, "\n")
}
