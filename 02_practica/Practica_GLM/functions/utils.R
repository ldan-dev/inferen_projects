library(dplyr)

# skewness
calc_skewness <- function(x) {
  x <- x[!is.na(x)]
  n <- length(x)
  m <- mean(x)
  s <- sd(x)
  (sum((x - m)^3) / n) / s^3
}

# limpieza
limpiar_datos <- function(df) {
  umbral_alto <- 0.60
  umbral_bajo <- 0.05

  # >60% columnas
  cols_eliminar <- names(df)[colMeans(is.na(df)) > umbral_alto]
  if (length(cols_eliminar) > 0) df <- df %>% select(-all_of(cols_eliminar))

  # imputacion 5-60%
  for (col in names(df)) {
    prop_na <- mean(is.na(df[[col]]))
    if (prop_na >= umbral_bajo && prop_na <= umbral_alto) {
      if (is.numeric(df[[col]])) {
        skew <- calc_skewness(df[[col]])
        if (abs(skew) < 0.5) {
          # media
          df[[col]][is.na(df[[col]])] <- mean(df[[col]], na.rm = TRUE)
        } else {
          # mediana
          df[[col]][is.na(df[[col]])] <- median(df[[col]], na.rm = TRUE)
        }
      } else {
        # moda
        moda <- names(sort(table(df[[col]]), decreasing = TRUE))[1]
        df[[col]][is.na(df[[col]])] <- moda
      }
    }
  }

  # menos 5% quitamos filas
  df <- na.omit(df)

  # quitar duplicados
  df <- distinct(df)

  return(df)
}

# outliers
contar_outliers <- function(df) {
  nums <- df %>% select_if(is.numeric)
  for (col in names(nums)) {
    q1 <- quantile(nums[[col]], 0.25, na.rm = TRUE)
    q3 <- quantile(nums[[col]], 0.75, na.rm = TRUE)
    iqr <- q3 - q1
    n_out <- sum(nums[[col]] < (q1 - 1.5 * iqr) | nums[[col]] > (q3 + 1.5 * iqr), na.rm = TRUE)
    cat(sprintf("  %s: %d outliers\n", col, n_out))
  }
}
