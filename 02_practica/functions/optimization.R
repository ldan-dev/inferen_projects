gradiente <- function(X, Y, P) {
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
    stop("Error de dimensiones")
  }
  
  if (nrow(B_mat) != ncol(X_mat)) {
    stop("Error de dimensiones")
  }
  
  return(list(X = X_mat, Y = Y_mat, B = B_mat))
}

descenso_gradiente <- function(X, Y, b, alpha, tolerancia, max_iter, funcion_enlace) {
  datos <- validar(X, Y, b)
  X <- datos$X
  Y <- datos$Y
  B <- datos$B
  
  for (i in 1:max_iter) {
    P <- funcion_enlace(X, B)
    
    grad <- gradiente(X, Y, P)
    B_act <- B - alpha * grad
    
    if (sqrt(sum((B_act - B)^2)) < tolerancia) {
      cat("El algoritmo convergió en la iteración: ", i, "\n")
      return(B_act)
    }
    B <- B_act
  }
  cat("Aviso: Límite de iteraciones alcanzado.\n")
  return(B)
}
