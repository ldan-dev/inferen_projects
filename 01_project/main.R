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
library(ggplot2)  # Visualizacion con graficos de calidad
library(here)     # Gestion de rutas relativas al proyecto

# Libreria adicional justificada:
# R6: Diseno orientado a objetos con clases R6, facilitando encapsulacion
#     modular de la logica estadistica y reutilizacion entre pruebas Chi^2.
library(R6)

# Modularidad: Importacion de funciones desde Funciones/
# source(here("Funciones", "ChiSquareClasses.R"))        # <- RStudio / Positron
source(here("01_project", "Funciones", "ChiSquareClasses.R"))

# Crear directorio de Resultados si no existe
# dir.create(here("Resultados"), showWarnings = FALSE)    # <- RStudio / Positron
dir.create(here("01_project", "Resultados"), showWarnings = FALSE)

cat("================================================================\n")
cat("  PRACTICA #1: PRUEBAS CHI-CUADRADA (Chi^2)                    \n")
cat("  Implementacion mediante Programacion en R                     \n")
cat("================================================================\n")

# =============================================================================
# 2. CARGA DE DATOS DESDE Datos/
# =============================================================================
cat("\n>> Cargando datasets desde Datos/...\n")

# --- Bondad de ajuste ---
# ej1 <- read.csv(here("Datos", "ej1_uniforme.csv"))       # <- RStudio / Positron
ej1 <- read.csv(here("01_project", "Datos", "ej1_uniforme.csv"))
# ej2 <- read.csv(here("Datos", "ej2_binomial.csv"))       # <- RStudio / Positron
ej2 <- read.csv(here("01_project", "Datos", "ej2_binomial.csv"))
# ej3 <- read.csv(here("Datos", "ej3_poisson.csv"))        # <- RStudio / Positron
ej3 <- read.csv(here("01_project", "Datos", "ej3_poisson.csv"))
# ej4 <- read.csv(here("Datos", "ej4_normal.csv"))         # <- RStudio / Positron
ej4 <- read.csv(here("01_project", "Datos", "ej4_normal.csv"))
# ej5 <- read.csv(here("Datos", "ej5_exponencial.csv"))    # <- RStudio / Positron
ej5 <- read.csv(here("01_project", "Datos", "ej5_exponencial.csv"))

# --- Independencia ---
# ej6 <- read.csv(here("Datos", "ej6_mercadotecnia.csv"), row.names = 1)  # <- RStudio / Positron
ej6 <- read.csv(here("01_project", "Datos", "ej6_mercadotecnia.csv"), row.names = 1)
# ej7 <- read.csv(here("Datos", "ej7_sociologia.csv"), row.names = 1)     # <- RStudio / Positron
ej7 <- read.csv(here("01_project", "Datos", "ej7_sociologia.csv"), row.names = 1)
# ej8 <- read.csv(here("Datos", "ej8_medicina.csv"), row.names = 1)       # <- RStudio / Positron
ej8 <- read.csv(here("01_project", "Datos", "ej8_medicina.csv"), row.names = 1)

# --- Homogeneidad ---
# ej9  <- read.csv(here("Datos", "ej9_opinion.csv"), row.names = 1)       # <- RStudio / Positron
ej9  <- read.csv(here("01_project", "Datos", "ej9_opinion.csv"), row.names = 1)
# ej10 <- read.csv(here("Datos", "ej10_streaming.csv"), row.names = 1)    # <- RStudio / Positron
ej10 <- read.csv(here("01_project", "Datos", "ej10_streaming.csv"), row.names = 1)
# ej11 <- read.csv(here("Datos", "ej11_ensenanza.csv"), row.names = 1)    # <- RStudio / Positron
ej11 <- read.csv(here("01_project", "Datos", "ej11_ensenanza.csv"), row.names = 1)

cat("  [OK] 11 datasets cargados correctamente\n")

# =============================================================================
# =============================================================================
#
#   SECCION I: PRUEBAS DE BONDAD DE AJUSTE (Ejercicios 1-5)
#   Cada ejercicio evalua una distribucion distinta
#   Se genera tabla comparativa al final de cada ejercicio
#
# =============================================================================
# =============================================================================
cat("\n\n################################################################\n")
cat("  SECCION I: PRUEBAS DE BONDAD DE AJUSTE                        \n")
cat("################################################################\n")


# =============================================================================
# EJERCICIO 1: DISTRIBUCION UNIFORME
# Casino - Imparcialidad de un dado electronico (600 lanzamientos)
# H0: El dado es justo (distribucion uniforme p_i = 1/6)
# =============================================================================
cat("\n================================================================\n")
cat("  Ej. 1: DISTRIBUCION UNIFORME - Dado de casino (n=600)\n")
cat("================================================================\n")
cat("  H0: Las frecuencias siguen una distribucion uniforme\n")
cat("  H1: Las frecuencias NO siguen una distribucion uniforme\n")

obs1 <- ej1$frecuencia
cat1 <- ej1$categoria

fit1 <- GoodnessOfFit$new(obs1, cat1)
fit1$fit_distribution("uniforme")
fit1$print_detail_table()
fit1$print_results("Bondad de Ajuste - UNIFORME (Dado)")
# fit1$plot_fit(guardar = TRUE, ruta = here("Resultados", "ej1_uniforme.png"))  # <- RStudio / Positron
fit1$plot_fit(guardar = TRUE, ruta = here("01_project", "Resultados", "ej1_uniforme.png"))


# =============================================================================
# EJERCICIO 2: DISTRIBUCION BINOMIAL
# Genetica - Crias albinas en camadas de ratones
# B(n=4, p=0.25), 100 camadas
# H0: Los datos siguen B(4, 0.25)
# =============================================================================
cat("\n\n================================================================\n")
cat("  Ej. 2: DISTRIBUCION BINOMIAL - Crias albinas B(4, 0.25)\n")
cat("================================================================\n")
cat("  H0: Los datos siguen una distribucion Binomial(4, 0.25)\n")
cat("  H1: Los datos NO siguen una distribucion Binomial(4, 0.25)\n")

obs2 <- ej2$frecuencia
cat2 <- ej2$categoria

fit2 <- GoodnessOfFit$new(obs2, cat2)
# Parametros dados en el problema: n=4, p=0.25
fit2$fit_distribution("binomial",
                      list(size = 4, prob = 0.25),
                      n_params_estimated = 0)
fit2$print_detail_table()
fit2$print_results("Bondad de Ajuste - BINOMIAL (Ratones)")
# fit2$plot_fit(guardar = TRUE, ruta = here("Resultados", "ej2_binomial.png"))  # <- RStudio / Positron
fit2$plot_fit(guardar = TRUE, ruta = here("01_project", "Resultados", "ej2_binomial.png"))


# =============================================================================
# EJERCICIO 3: DISTRIBUCION POISSON
# TI - Correos de phishing por minuto (200 minutos, lambda=1.2)
# Ultima categoria: "3 o mas" -> acumular_ultimo = TRUE
# H0: Los datos siguen Poisson(lambda=1.2)
# =============================================================================
cat("\n\n================================================================\n")
cat("  Ej. 3: DISTRIBUCION POISSON - Phishing Pois(1.2)\n")
cat("================================================================\n")
cat("  H0: Los datos siguen una distribucion Poisson(lambda=1.2)\n")
cat("  H1: Los datos NO siguen una distribucion Poisson(lambda=1.2)\n")

obs3 <- ej3$frecuencia
cat3 <- ej3$categoria  # 0, 1, 2, 3 (donde 3 = "3 o mas")

fit3 <- GoodnessOfFit$new(obs3, cat3)
# Lambda dado en el problema = 1.2; ultima categoria acumula P(X>=3)
fit3$fit_distribution("poisson",
                      list(lambda = 1.2),
                      n_params_estimated = 0,
                      acumular_ultimo = TRUE)
fit3$print_detail_table()
fit3$print_results("Bondad de Ajuste - POISSON (Phishing)")
# fit3$plot_fit(guardar = TRUE, ruta = here("Resultados", "ej3_poisson.png"))  # <- RStudio / Positron
fit3$plot_fit(guardar = TRUE, ruta = here("01_project", "Resultados", "ej3_poisson.png"))


# =============================================================================
# EJERCICIO 4: DISTRIBUCION NORMAL
# Embotelladora - Contenido de 150 botellas agrupado en intervalos
# Intervalos: x<495, 495<=x<500, 500<=x<505, x>=505
# Puntos medios: 492.5, 497.5, 502.5, 507.5
# Breaks exactos: -Inf, 495, 500, 505, Inf
# Parametros se estiman de los datos (media y desviacion)
# =============================================================================
cat("\n\n================================================================\n")
cat("  Ej. 4: DISTRIBUCION NORMAL - Botellas (n=150, intervalos)\n")
cat("================================================================\n")
cat("  H0: El contenido sigue una distribucion Normal\n")
cat("  H1: El contenido NO sigue una distribucion Normal\n")

obs4 <- ej4$frecuencia
cat4 <- ej4$punto_medio  # 492.5, 497.5, 502.5, 507.5
breaks_normal <- c(-Inf, 495, 500, 505, Inf)

fit4 <- GoodnessOfFit$new(obs4, cat4)
# Parametros se auto-estiman; breaks explicitos por intervalos
fit4$fit_distribution("normal", breaks = breaks_normal)
fit4$print_detail_table()
fit4$print_results("Bondad de Ajuste - NORMAL (Botellas)")
# fit4$plot_fit(guardar = TRUE, ruta = here("Resultados", "ej4_normal.png"))  # <- RStudio / Positron
fit4$plot_fit(guardar = TRUE, ruta = here("01_project", "Resultados", "ej4_normal.png"))


# =============================================================================
# EJERCICIO 5: DISTRIBUCION EXPONENCIAL
# Ingenieria - Tiempo hasta falla de 100 componentes (lambda=0.1)
# Intervalos: [0,5), [5,10), [10,20), [20,+Inf)
# Puntos medios representativos: 2.5, 7.5, 15, 25
# Breaks exactos: 0, 5, 10, 20, Inf
# =============================================================================
cat("\n\n================================================================\n")
cat("  Ej. 5: DISTRIBUCION EXPONENCIAL - Falla Exp(0.1)\n")
cat("================================================================\n")
cat("  H0: Los datos siguen una distribucion Exponencial(lambda=0.1)\n")
cat("  H1: Los datos NO siguen una distribucion Exponencial(lambda=0.1)\n")

obs5 <- ej5$frecuencia
cat5 <- ej5$punto_medio  # 2.5, 7.5, 15, 25
breaks_exp <- c(0, 5, 10, 20, Inf)

fit5 <- GoodnessOfFit$new(obs5, cat5)
# Lambda dado en el problema = 0.1; breaks explicitos
fit5$fit_distribution("exponencial",
                      list(rate = 0.1),
                      n_params_estimated = 0,
                      breaks = breaks_exp)
fit5$print_detail_table()
fit5$print_results("Bondad de Ajuste - EXPONENCIAL (Falla)")
# fit5$plot_fit(guardar = TRUE, ruta = here("Resultados", "ej5_exponencial.png"))  # <- RStudio / Positron
fit5$plot_fit(guardar = TRUE, ruta = here("01_project", "Resultados", "ej5_exponencial.png"))


# =============================================================================
# TABLA COMPARATIVA DE BONDAD DE AJUSTE (Formato Tabla I)
# =============================================================================
cat("\n\n================================================================\n")
cat("  TABLA COMPARATIVA - RESUMEN DE BONDAD DE AJUSTE               \n")
cat("================================================================\n\n")

resultados_bondad <- list(
  "Uniforme"     = fit1,
  "Binomial"     = fit2,
  "Poisson"      = fit3,
  "Normal"       = fit4,
  "Exponencial"  = fit5
)

tabla_resumen <- tabla_comparativa_bondad(resultados_bondad, alpha = 0.05)
print(tabla_resumen, row.names = FALSE)

# write.csv(tabla_resumen, here("Resultados", "tabla_bondad_ajuste.csv"), row.names = FALSE)  # <- RStudio / Positron
write.csv(tabla_resumen,
          here("01_project", "Resultados", "tabla_bondad_ajuste.csv"),
          row.names = FALSE)
cat("\n  >> Tabla guardada en: Resultados/tabla_bondad_ajuste.csv\n")


# =============================================================================
# =============================================================================
#
#   SECCION II: PRUEBAS DE INDEPENDENCIA (Ejercicios 6-8)
#   Evalua si dos variables cualitativas estan relacionadas
#   Incluye tablas 2x2 (con Yates) y rxc
#   Calcula medidas de asociacion (Phi, C Pearson, V de Cramer)
#
# =============================================================================
# =============================================================================
cat("\n\n################################################################\n")
cat("  SECCION II: PRUEBAS DE INDEPENDENCIA                          \n")
cat("################################################################\n")


# =============================================================================
# EJERCICIO 6: MERCADOTECNIA (2x2)
# Preferencia de bebida energetica segun genero (n=200)
# Tabla 2x2: Hombres/Mujeres vs Le gusta/No le gusta
# =============================================================================
cat("\n================================================================\n")
cat("  Ej. 6: INDEPENDENCIA 2x2 - Mercadotecnia (n=200)\n")
cat("================================================================\n")
cat("  H0: La preferencia es independiente del genero\n")
cat("  H1: La preferencia depende del genero\n\n")

tabla6 <- as.matrix(ej6)
test6 <- IndependenceTest$new(tabla6)
test6$run_test()
test6$print_results()


# =============================================================================
# EJERCICIO 7: SOCIOLOGIA (4x3)
# Nivel educativo vs Medio de informacion
# Tabla 4x3: Primaria/Secundaria/Grado/Posgrado vs Redes/TV/Prensa
# =============================================================================
cat("\n\n================================================================\n")
cat("  Ej. 7: INDEPENDENCIA 4x3 - Sociologia\n")
cat("================================================================\n")
cat("  H0: El nivel educativo y el medio son independientes\n")
cat("  H1: Existe relacion entre nivel educativo y medio\n\n")

tabla7 <- as.matrix(ej7)
test7 <- IndependenceTest$new(tabla7)
test7$run_test()
test7$print_results()


# =============================================================================
# EJERCICIO 8: MEDICINA (2x2) - Grupo pequeno (n=30)
# Farmaco vs Recuperacion - Se espera Correccion de Yates
# Tabla 2x2: Tratamiento/Control vs Recuperado/No recuperado
# =============================================================================
cat("\n\n================================================================\n")
cat("  Ej. 8: INDEPENDENCIA 2x2 - Medicina (Yates, n=30)\n")
cat("================================================================\n")
cat("  H0: El farmaco y la recuperacion son independientes\n")
cat("  H1: Existe relacion entre farmaco y recuperacion\n\n")

tabla8 <- as.matrix(ej8)
test8 <- IndependenceTest$new(tabla8)
test8$run_test()
test8$print_results()


# =============================================================================
# =============================================================================
#
#   SECCION III: PRUEBAS DE HOMOGENEIDAD (Ejercicios 9-11)
#   Compara si poblaciones distintas comparten la misma distribucion
#   Muestras fijas de al menos 3 poblaciones
#
# =============================================================================
# =============================================================================
cat("\n\n################################################################\n")
cat("  SECCION III: PRUEBAS DE HOMOGENEIDAD                          \n")
cat("################################################################\n")


# =============================================================================
# EJERCICIO 9: OPINION PUBLICA (3x3)
# Ley de transporte en 3 ciudades
# Tabla 3x3: Ciudad A/B/C vs A favor/En contra/Indiferente
# =============================================================================
cat("\n================================================================\n")
cat("  Ej. 9: HOMOGENEIDAD 3x3 - Opinion publica\n")
cat("================================================================\n")
cat("  H0: La opinion es la misma en las tres ciudades\n")
cat("  H1: Al menos una ciudad difiere en su opinion\n\n")

tabla9 <- as.matrix(ej9)
test9 <- HomogeneityTest$new(tabla9, rownames(ej9))
test9$run_test()
test9$print_results()


# =============================================================================
# EJERCICIO 10: CONSUMO DE STREAMING (3x4)
# Generos cinematograficos en 3 grupos de edad
# Tabla 3x4: Jovenes/Adultos/Mayores vs Accion/Comedia/Drama/Documentales
# =============================================================================
cat("\n\n================================================================\n")
cat("  Ej. 10: HOMOGENEIDAD 3x4 - Consumo de Streaming\n")
cat("================================================================\n")
cat("  H0: Las preferencias de genero son iguales entre grupos\n")
cat("  H1: Al menos un grupo difiere en sus preferencias\n\n")

tabla10 <- as.matrix(ej10)
test10 <- HomogeneityTest$new(tabla10, rownames(ej10))
test10$run_test()
test10$print_results()


# =============================================================================
# EJERCICIO 11: METODOS DE ENSENANZA (3x3)
# Rendimiento academico segun metodo de ensenanza
# Tabla 3x3: Metodo A/B/C vs Sobresaliente/Suficiente/Insuficiente
# =============================================================================
cat("\n\n================================================================\n")
cat("  Ej. 11: HOMOGENEIDAD 3x3 - Metodos de ensenanza\n")
cat("================================================================\n")
cat("  H0: El rendimiento es homogeneo entre metodos\n")
cat("  H1: Al menos un metodo produce resultados diferentes\n\n")

tabla11 <- as.matrix(ej11)
test11 <- HomogeneityTest$new(tabla11, rownames(ej11))
test11$run_test()
test11$print_results()


# =============================================================================
# PERSISTENCIA: GUARDAR TODOS LOS RESULTADOS EN ARCHIVOS
# =============================================================================
cat("\n\n================================================================\n")
cat("  GUARDANDO RESULTADOS EN Resultados/                            \n")
cat("================================================================\n")

# Reporte completo en archivo de texto
# sink(here("Resultados", "reporte_completo.txt"))  # <- RStudio / Positron
sink(here("01_project", "Resultados", "reporte_completo.txt"))

cat("================================================================\n")
cat("  REPORTE COMPLETO DE PRUEBAS CHI-CUADRADA                      \n")
cat(sprintf("  Fecha de ejecucion: %s\n", Sys.time()))
cat("================================================================\n")

# --- Bondad de ajuste ---
cat("\n\n========== BONDAD DE AJUSTE: TABLA COMPARATIVA ==========\n\n")
print(tabla_resumen, row.names = FALSE)

cat("\n\nDetalle por ejercicio:\n")
fit1$print_detail_table(); fit1$print_results("Ej.1 Uniforme - Dado")
fit2$print_detail_table(); fit2$print_results("Ej.2 Binomial - Ratones")
fit3$print_detail_table(); fit3$print_results("Ej.3 Poisson - Phishing")
fit4$print_detail_table(); fit4$print_results("Ej.4 Normal - Botellas")
fit5$print_detail_table(); fit5$print_results("Ej.5 Exponencial - Falla")

# --- Independencia ---
cat("\n\n========== INDEPENDENCIA ==========\n")
test6$print_results()
test7$print_results()
test8$print_results()

# --- Homogeneidad ---
cat("\n\n========== HOMOGENEIDAD ==========\n")
test9$print_results()
test10$print_results()
test11$print_results()

sink()

cat("\n  Archivos generados en Resultados/:\n")
cat("  - ej1_uniforme.png       (Grafico Uniforme - Dado)\n")
cat("  - ej2_binomial.png       (Grafico Binomial - Ratones)\n")
cat("  - ej3_poisson.png        (Grafico Poisson - Phishing)\n")
cat("  - ej4_normal.png         (Grafico Normal - Botellas)\n")
cat("  - ej5_exponencial.png    (Grafico Exponencial - Falla)\n")
cat("  - tabla_bondad_ajuste.csv (Tabla comparativa)\n")
cat("  - reporte_completo.txt   (Reporte detallado)\n")

cat("\n================================================================\n")
cat("  EJECUCION COMPLETADA EXITOSAMENTE                              \n")
cat("================================================================\n")

