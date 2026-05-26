# ==============================================================================
# training.R: Funciones de Entrenamiento de Modelos GLM
# ==============================================================================

# --- ENTRENAMIENTO DE REGRESIÓN LINEAL ---
entrenar_lineal <- function(datos, formula, ...) {
  #
#   Ajusta un modelo de regresión lineal (OLS)
#   
#   Args:
#     datos: DataFrame con los datos de entrenamiento
#     formula: Fórmula del modelo (ej. Volume ~ Girth + Height)
#     ...: Argumentos adicionales para lm()
#   
#   Returns:
#     Objeto lm con el modelo ajustado
  #
  modelo <- lm(formula, data = datos, ...)
  return(modelo)
}

# --- ENTRENAMIENTO DE REGRESIÓN LOGÍSTICA BINARIA ---
entrenar_logistica_binaria <- function(datos, formula, ...) {
  #
#   Ajusta un modelo de regresión logística binaria
#   
#   Args:
#     datos: DataFrame con los datos de entrenamiento
#     formula: Fórmula del modelo
#     ...: Argumentos adicionales
#   
#   Returns:
#     Objeto glm con familia binomial
  #
  modelo <- glm(formula, data = datos, family = binomial(link = "logit"), ...)
  return(modelo)
}

# --- ENTRENAMIENTO DE REGRESIÓN LOGÍSTICA MULTICLASE ---
entrenar_logistica_multiclase <- function(datos, formula, ...) {
  #
#   Ajusta un modelo de regresión logística multinomial
#   
#   Args:
#     datos: DataFrame con los datos de entrenamiento
#     formula: Fórmula del modelo
#     ...: Argumentos adicionales
#   
#   Returns:
#     Objeto multinom con el modelo ajustado
  #
  require(nnet)
  modelo <- nnet::multinom(formula, data = datos, ...)
  return(modelo)
}

# --- ENTRENAMIENTO DE REGRESIÓN DE POISSON ---
entrenar_poisson <- function(datos, formula, ...) {
  #
#   Ajusta un modelo de regresión de Poisson
#   
#   Args:
#     datos: DataFrame con los datos de entrenamiento
#     formula: Fórmula del modelo
#     ...: Argumentos adicionales
#   
#   Returns:
#     Objeto glm con familia Poisson
  #
  modelo <- glm(formula, data = datos, family = poisson(link = "log"), ...)
  return(modelo)
}

# --- FUNCIÓN GENÉRICA DE ENTRENAMIENTO ---
entrenar <- function(tipo_modelo, datos, formula, ...) {
  #
#   Función genérica que entrena diferentes tipos de modelos GLM
#   
#   Args:
#     tipo_modelo: "lineal", "logistica_binaria", "logistica_multiclase" o "poisson"
#     datos: DataFrame de entrenamiento
#     formula: Fórmula del modelo
#     ...: Argumentos adicionales
#   
#   Returns:
#     Modelo entrenado del tipo especificado
  #
  tipo_modelo <- tolower(tipo_modelo)
  
  if (tipo_modelo == "lineal") {
    modelo <- entrenar_lineal(datos, formula, ...)
  } else if (tipo_modelo == "logistica_binaria") {
    modelo <- entrenar_logistica_binaria(datos, formula, ...)
  } else if (tipo_modelo == "logistica_multiclase") {
    modelo <- entrenar_logistica_multiclase(datos, formula, ...)
  } else if (tipo_modelo == "poisson") {
    modelo <- entrenar_poisson(datos, formula, ...)
  } else {
    stop(paste("Tipo de modelo no reconocido:", tipo_modelo))
  }
  
  return(modelo)
}
