# ==============================================================================
# Practica #1: Implementacion de Pruebas Chi-Cuadrada (Chi^2)
#              mediante Programacion en R
#
# Archivo principal de ejecucion (main.R)
# Pipeline centralizado que articula todas las fases de analisis
# ==============================================================================

# =============================================================================
# 1. CONFIGURACION DEL ENTORNO Y GESTION DE RECURSOS
# =============================================================================

# Librerias fundamentales (requeridas por la practica)
library(ggplot2)  # Visualizacion de datos con graficos de calidad
library(here)     # Gestion de rutas relativas al proyecto

# Libreria adicional justificada:
# R6: Permite diseno orientado a objetos con clases R6, facilitando la
#     encapsulacion modular de la logica estadistica y la reutilizacion
#     de codigo entre distintos tipos de pruebas Chi-cuadrada.
library(R6)

# Modularidad: Importacion de funciones estadisticas desde Funciones/
source(here("Funciones", "ChiSquareClasses.R"))

# Crear directorio de Resultados si no existe
dir.create(here("Resultados"), showWarnings = FALSE)

cat("================================================================\n")
cat("  PRACTICA #1: PRUEBAS CHI-CUADRADA (Chi^2)                    \n")
cat("  Implementacion mediante Programacion en R                     \n")
cat("================================================================\n")

# =============================================================================
# 2. CARGA DE DATOS DESDE Datos/
# =============================================================================
cat("\n>> Cargando datasets desde Datos/...\n")

# Dataset para bondad de ajuste (frecuencias observadas por categoria)
datos_bondad <- read.csv(here("Datos", "dataset_prueba.csv"))
cat(sprintf("  [OK] dataset_prueba.csv: %d categorias cargadas\n", nrow(datos_bondad)))

# Dataset para independencia (tabla de contingencia rxc)
datos_indep <- read.csv(here("Datos", "datos_independencia.csv"), row.names = 1)
cat(sprintf("  [OK] datos_independencia.csv: tabla %dx%d\n",
            nrow(datos_indep), ncol(datos_indep)))

# Dataset para prueba 2x2 con verificacion de Yates
datos_yates <- read.csv(here("Datos", "datos_yates.csv"), row.names = 1)
cat(sprintf("  [OK] datos_yates.csv: tabla %dx%d\n",
            nrow(datos_yates), ncol(datos_yates)))

# Dataset para homogeneidad (multiples poblaciones)
datos_homog <- read.csv(here("Datos", "datos_homogeneidad.csv"), row.names = 1)
cat(sprintf("  [OK] datos_homogeneidad.csv: tabla %dx%d (%d poblaciones)\n",
            nrow(datos_homog), ncol(datos_homog), nrow(datos_homog)))

# =============================================================================
# 3. PRUEBAS DE BONDAD DE AJUSTE
#    Realizacion sobre datos provenientes de al menos 3 contextos
#    experimentales distintos (5 distribuciones: Poisson, Binomial,
#    Normal, Uniforme, Exponencial)
# =============================================================================
cat("\n================================================================\n")
cat("  SECCION 1: PRUEBAS DE BONDAD DE AJUSTE                       \n")
cat("================================================================\n")

# Extraer datos observados
obs_freq   <- datos_bondad$frecuencia
categorias <- datos_bondad$categoria
n_total    <- sum(obs_freq)

# Estadisticos descriptivos de los datos
media_obs <- sum(categorias * obs_freq) / n_total
var_obs   <- sum((categorias - media_obs)^2 * obs_freq) / (n_total - 1)
sd_obs    <- sqrt(var_obs)

cat(sprintf("\n  Datos observados: n = %d\n", n_total))
cat(sprintf("  Media muestral     : %.4f\n", media_obs))
cat(sprintf("  Varianza muestral  : %.4f\n", var_obs))
cat(sprintf("  Desviacion estandar: %.4f\n", sd_obs))
cat(sprintf("  Categorias : %s\n", paste(categorias, collapse = ", ")))
cat(sprintf("  Frecuencias: %s\n", paste(obs_freq, collapse = ", ")))

# Lista para almacenar resultados de todas las distribuciones
resultados_bondad <- list()

# --- 3.1 Distribucion POISSON ---
cat(sprintf("\n--- Ajuste 1: POISSON (lambda = %.4f) ---\n", media_obs))
fit_poisson <- GoodnessOfFit$new(obs_freq, categorias)
fit_poisson$fit_distribution("poisson", list(lambda = media_obs),
                             n_params_estimated = 1)
fit_poisson$print_results("Bondad de Ajuste - POISSON")
fit_poisson$plot_fit(guardar = TRUE,
                     ruta = here("Resultados", "bondad_poisson.png"))
resultados_bondad[["Poisson"]] <- fit_poisson

# --- 3.2 Distribucion BINOMIAL ---
n_binom <- max(categorias)
p_binom <- media_obs / n_binom
cat(sprintf("\n--- Ajuste 2: BINOMIAL (n = %d, p = %.4f) ---\n", n_binom, p_binom))
fit_binomial <- GoodnessOfFit$new(obs_freq, categorias)
fit_binomial$fit_distribution("binomial", list(size = n_binom, prob = p_binom),
                              n_params_estimated = 2)
fit_binomial$print_results("Bondad de Ajuste - BINOMIAL")
fit_binomial$plot_fit(guardar = TRUE,
                      ruta = here("Resultados", "bondad_binomial.png"))
resultados_bondad[["Binomial"]] <- fit_binomial

# --- 3.3 Distribucion NORMAL ---
cat(sprintf("\n--- Ajuste 3: NORMAL (mu = %.4f, sigma = %.4f) ---\n",
            media_obs, sd_obs))
fit_normal <- GoodnessOfFit$new(obs_freq, categorias)
fit_normal$fit_distribution("normal", list(mean = media_obs, sd = sd_obs),
                            n_params_estimated = 2)
fit_normal$print_results("Bondad de Ajuste - NORMAL")
fit_normal$plot_fit(guardar = TRUE,
                    ruta = here("Resultados", "bondad_normal.png"))
resultados_bondad[["Normal"]] <- fit_normal

# --- 3.4 Distribucion UNIFORME ---
cat("\n--- Ajuste 4: UNIFORME ---\n")
fit_uniforme <- GoodnessOfFit$new(obs_freq, categorias)
fit_uniforme$fit_distribution("uniforme", list(), n_params_estimated = 0)
fit_uniforme$print_results("Bondad de Ajuste - UNIFORME")
fit_uniforme$plot_fit(guardar = TRUE,
                      ruta = here("Resultados", "bondad_uniforme.png"))
resultados_bondad[["Uniforme"]] <- fit_uniforme

# --- 3.5 Distribucion EXPONENCIAL ---
rate_obs <- 1 / media_obs
cat(sprintf("\n--- Ajuste 5: EXPONENCIAL (rate = %.4f) ---\n", rate_obs))
fit_exp <- GoodnessOfFit$new(obs_freq, categorias)
fit_exp$fit_distribution("exponencial", list(rate = rate_obs),
                         n_params_estimated = 1)
fit_exp$print_results("Bondad de Ajuste - EXPONENCIAL")
fit_exp$plot_fit(guardar = TRUE,
                 ruta = here("Resultados", "bondad_exponencial.png"))
resultados_bondad[["Exponencial"]] <- fit_exp

# --- TABLA COMPARATIVA DE RESULTADOS (Formato Tabla I del documento) ---
cat("\n================================================================\n")
cat("  TABLA COMPARATIVA - RESUMEN DE BONDAD DE AJUSTE               \n")
cat("  (Datos: dataset_prueba.csv)                                    \n")
cat("================================================================\n\n")

tabla_resumen <- tabla_comparativa_bondad(resultados_bondad, alpha = 0.05)
print(tabla_resumen, row.names = FALSE)

# Guardar tabla comparativa en CSV
write.csv(tabla_resumen,
          here("Resultados", "tabla_bondad_ajuste.csv"),
          row.names = FALSE)
cat("\n  >> Tabla guardada en: Resultados/tabla_bondad_ajuste.csv\n")

# =============================================================================
# 4. ANALISIS DE INDEPENDENCIA
#    Prueba para dimensiones 2x2 y superiores (rxc)
#    Incluye Correccion de Yates automatica y medidas de asociacion
# =============================================================================
cat("\n================================================================\n")
cat("  SECCION 2: PRUEBAS DE INDEPENDENCIA                           \n")
cat("================================================================\n")

# --- 4.1 Tabla 2x2 con Correccion de Yates ---
cat("\n--- Prueba 1: Independencia 2x2 (verificacion de Yates) ---\n")
cat("  H0: Las variables son independientes\n")
cat("  H1: Las variables NO son independientes\n\n")

tabla_yates <- as.matrix(datos_yates)
test_yates <- IndependenceTest$new(tabla_yates)
test_yates$run_test()
test_yates$print_results()

# --- 4.2 Tabla rxc (dimension mayor) ---
cat("\n\n--- Prueba 2: Independencia rxc (3x3) ---\n")
cat("  H0: Las variables son independientes\n")
cat("  H1: Las variables NO son independientes\n\n")

tabla_indep <- as.matrix(datos_indep)
test_indep <- IndependenceTest$new(tabla_indep)
test_indep$run_test()
test_indep$print_results()

# =============================================================================
# 5. EVALUACION DE HOMOGENEIDAD
#    Prueba con muestras fijas provenientes de al menos 3 poblaciones
# =============================================================================
cat("\n\n================================================================\n")
cat("  SECCION 3: PRUEBA DE HOMOGENEIDAD                             \n")
cat("================================================================\n")

cat("\n  H0: Las poblaciones comparten la misma distribucion\n")
cat("  H1: Al menos una poblacion difiere en su distribucion\n\n")

tabla_homog <- as.matrix(datos_homog)
test_homog <- HomogeneityTest$new(tabla_homog, rownames(datos_homog))
test_homog$run_test()
test_homog$print_results()

# =============================================================================
# 6. PERSISTENCIA: GUARDAR TODOS LOS RESULTADOS EN ARCHIVOS
# =============================================================================
cat("\n\n================================================================\n")
cat("  GUARDANDO RESULTADOS EN Resultados/                            \n")
cat("================================================================\n")

# Guardar reporte completo en archivo de texto
sink(here("Resultados", "reporte_completo.txt"))

cat("================================================================\n")
cat("  REPORTE COMPLETO DE PRUEBAS CHI-CUADRADA                      \n")
cat("================================================================\n")
cat(sprintf("  Fecha de ejecucion: %s\n", Sys.time()))

cat("\n\n========== BONDAD DE AJUSTE: TABLA COMPARATIVA ==========\n\n")
print(tabla_resumen, row.names = FALSE)

cat("\n\nDetalles por distribucion:\n")
for (nombre in names(resultados_bondad)) {
  res <- resultados_bondad[[nombre]]
  res$print_results(paste("Bondad de Ajuste -", nombre))
  cat(sprintf("  Esperadas: %s\n", paste(round(res$expected, 2), collapse = ", ")))
}

cat("\n\n========== INDEPENDENCIA: Tabla 2x2 (Yates) ==========\n")
test_yates$print_results()

cat("\n\n========== INDEPENDENCIA: Tabla rxc ==========\n")
test_indep$print_results()
if (!is.null(test_indep$association_measures)) {
  cat("\n  Medidas de Asociacion (rxc):\n")
  cat(sprintf("    C de Pearson: %.4f\n", test_indep$association_measures$C_pearson))
  cat(sprintf("    V de Cramer:  %.4f\n", test_indep$association_measures$V_cramer))
}

cat("\n\n========== HOMOGENEIDAD ==========\n")
test_homog$print_results()

sink()

cat("\n  Archivos generados en Resultados/:\n")
cat("  - bondad_poisson.png      (Grafico comparativo Poisson)\n")
cat("  - bondad_binomial.png     (Grafico comparativo Binomial)\n")
cat("  - bondad_normal.png       (Grafico comparativo Normal)\n")
cat("  - bondad_uniforme.png     (Grafico comparativo Uniforme)\n")
cat("  - bondad_exponencial.png  (Grafico comparativo Exponencial)\n")
cat("  - tabla_bondad_ajuste.csv (Tabla comparativa de bondad)\n")
cat("  - reporte_completo.txt    (Reporte detallado de todas las pruebas)\n")

cat("\n================================================================\n")
cat("  EJECUCION COMPLETADA EXITOSAMENTE                              \n")
cat("================================================================\n")
