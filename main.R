# 1. Configuración del Entorno [cite: 54]
library(here) # Para gestión de rutas relativa
source("Funciones/ChiSquareClasses.R") # Carga de clases

# --- EJEMPLO 1: Prueba de Independencia (con Datos Simulados) ---
cat("\n============================================\n")
cat("   ANÁLISIS DE INDEPENDENCIA / HOMOGENEIDAD\n")
cat("============================================\n")

# Datos: Tabla de contingencia 2x2 (Ejemplo para probar Yates)
# Supongamos: Tratamiento vs Recuperación con números bajos para forzar Yates
datos_indep <- matrix(c(4, 15, 6, 20), nrow = 2, byrow = TRUE)
colnames(datos_indep) <- c("Recuperado", "No Recuperado")
rownames(datos_indep) <- c("Tratamiento A", "Tratamiento B")

# Instanciar objeto
test_indep <- IndependenceTest$new(datos_indep)

# Ejecutar prueba
test_indep$run_test()

# Resultados
test_indep$print_results()
if (!is.null(test_indep$association_measure)) {
  cat(sprintf("Medida de Asociación (%s): %.4f\n", 
              test_indep$association_measure$name, 
              test_indep$association_measure$value))
}

# --- EJEMPLO 2: Prueba de Bondad de Ajuste ---
cat("\n============================================\n")
cat("       PRUEBAS DE BONDAD DE AJUSTE\n")
cat("============================================\n")

# Datos observados (Ejemplo: Llegadas de clientes por hora - Poisson)
obs_data <- c(10, 25, 30, 20, 10, 5) # Frecuencias para 0, 1, 2, 3, 4, 5 eventos
categorias <- 0:5

# Instanciar objeto
fit_test <- GoodnessOfFit$new(obs_data, categorias)

# a) Ajuste POISSON
cat("\n--- Evaluando Poisson (lambda estimada aprox 2.2) ---\n")
fit_test$fit_distribution("poisson", list(lambda = 2.2))
fit_test$print_results()
fit_test$plot_fit() # Genera el gráfico ggplot2

# b) Ajuste UNIFORME (Comparativa)
cat("\n--- Evaluando Uniforme ---\n")
fit_test$fit_distribution("uniform", list())
fit_test$print_results()
# fit_test$plot_fit() 

# NOTA: Para cumplir con el PDF, deberías crear una tabla resumen
# comparando los Chi_obs y decisiones de los diferentes ajustes.
