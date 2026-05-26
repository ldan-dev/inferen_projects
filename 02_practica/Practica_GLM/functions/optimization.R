# ==============================================================================
# optimization.R: Funciones de Optimización y Descenso de Gradiente
# ==============================================================================

# ==============================================================================
# FUNCIONES DE ENLACE (LINK FUNCTIONS)
# ==============================================================================

# --- FUNCIÓN DE ENLACE: IDENTIDAD ---
enlace_identidad <- function(X, B) {
  """
  Función de enlace identidad: g(µ) = µ
  Usado en regresión lineal
  
  Args:
    X: Matriz de diseño
    B: Vector de parámetros
  
  Returns:
    Vector predicho (η = X*B)
  """
  eta <- X %*% B
  return(as.numeric(eta))
}

# --- FUNCIÓN DE ENLACE: LOGIT ---
enlace_logit <- function(X, B) {
  """
  Función de enlace logit: g(µ) = log(µ / (1-µ))
  Mapeo inverso: µ = 1 / (1 + exp(-η))
  Usado en regresión logística
  
  Args:
    X: Matriz de diseño
    B: Vector de parámetros
  
  Returns:
    Vector de probabilidades predichas
  """
  eta <- X %*% B
  mu <- 1 / (1 + exp(-as.numeric(eta)))
  return(mu)
}

# --- FUNCIÓN DE ENLACE: LOG ---
enlace_log <- function(X, B) {
  """
  Función de enlace log: g(µ) = log(µ)
  Mapeo inverso: µ = exp(η)
  Usado en regresión de Poisson
  
  Args:
    X: Matriz de diseño
    B: Vector de parámetros
  
  Returns:
    Vector de tasas predichas (siempre positivas)
  """
  eta <- X %*% B
  mu <- exp(as.numeric(eta))
  return(mu)
}

# ==============================================================================
# FUNCIÓN DE GRADIENTE
# ==============================================================================

gradiente <- function(X, Y, P) {
  """
  Calcula el gradiente del error para descenso de gradiente
  
  Args:
    X: Matriz de diseño (n × p)
    Y: Vector de respuestas observadas (n × 1)
    P: Vector de predicciones (n × 1)
  
  Returns:
    Vector gradiente (p × 1)
  """
  m <- nrow(X)
  gr <- (-(1 / m)) * (t(X) %*% (Y - P))
  return(gr)
}

validar <- function(X, Y, b) {
  if (!is.numeric(X) || !is.numeric(Y) || !is.numeric(b)) {
    stop("X, Y y b deben ser numéricos.")
  }
  X_mat <- as.matrix(X)
  Y_mat <- as.matrix(Y)
  B_mat <- as.matrix(b)
  
  storage.mode(X_mat) <- "double"
  storage.mode(Y_mat) <- "double"
  storage.mode(B_mat) <- "double"
  
  if (nrow(X_mat) != nrow(Y_mat)) {
    stop("Error de dimensiones: nrow(X) != nrow(Y)")
  }
  
  if (nrow(B_mat) != ncol(X_mat)) {
    stop("Error de dimensiones: nrow(b) != ncol(X)")
  }
  
  return(list(X = X_mat, Y = Y_mat, B = B_mat))
}

descenso_gradiente <- function(X, Y, b, alpha, tolerancia, max_iter, funcion_enlace) {
  """
  Algoritmo de descenso de gradiente para ajuste de parámetros GLM
  
  Args:
    X: Matriz de diseño
    Y: Vector de respuestas
    b: Vector de parámetros inicial
    alpha: Tasa de aprendizaje
    tolerancia: Tolerancia para convergencia
    max_iter: Número máximo de iteraciones
    funcion_enlace: Función que mapea X,B -> predicciones
  
  Returns:
    Vector de parámetros optimizados
  """
  datos <- validar(X, Y, b)
  X <- datos$X
  Y <- datos$Y
  B <- datos$B
  
  historial_perdida <- c()
  
  for (i in 1:max_iter) {
    # Predicción usando función de enlace
    P <- funcion_enlace(X, B)
    
    # Cálculo del gradiente
    grad <- gradiente(X, Y, P)
    
    # Actualización de parámetros
    B_act <- B - alpha * grad
    
    # Criterio de convergencia
    cambio <- sqrt(sum((B_act - B)^2))
    
    if (cambio < tolerancia) {
      cat("✓ Algoritmo convergió en iteración", i, "\n")
      cat("  Cambio final:", format(cambio, scientific = TRUE), "\n")
      return(B_act)
    }
    
    B <- B_act
    
    # Guardar histórico cada 10 iteraciones
    if (i %% 10 == 0) {
      perdida <- mean((Y - P)^2)
      historial_perdida <- c(historial_perdida, perdida)
    }
  }
  
  cat("⚠️ Aviso: Límite de iteraciones alcanzado (", max_iter, ")\n", sep = "")
  cat("  El algoritmo NO convergió completamente\n")
  return(B)
}

# ==============================================================================
# PREDICCIÓN CON DESCENSO DE GRADIENTE
# ==============================================================================

predecir_glm <- function(X_new, B_optimo, tipo_enlace = "logit") {
  """
  Realiza predicciones con parámetros optimizados
  
  Args:
    X_new: Matriz de diseño para nuevas observaciones
    B_optimo: Parámetros optimizados
    tipo_enlace: Tipo de función de enlace ("identidad", "logit", "log")
  
  Returns:
    Vector de predicciones
  """
  
  X_new <- as.matrix(X_new)
  B_optimo <- as.matrix(B_optimo)
  
  if (tipo_enlace == "identidad") {
    predicciones <- enlace_identidad(X_new, B_optimo)
  } else if (tipo_enlace == "logit") {
    predicciones <- enlace_logit(X_new, B_optimo)
  } else if (tipo_enlace == "log") {
    predicciones <- enlace_log(X_new, B_optimo)
  } else {
    stop("Tipo de enlace no reconocido")
  }
  
  return(predicciones)
}

