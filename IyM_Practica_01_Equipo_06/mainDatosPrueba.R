=
# Practica #1: Implementacion de Pruebas Chi-Cuadrada (Chi^2)
#              mediante Programacion en R
#
# Archivo de prueba con datos de Excel (mainDatosPrueba.R)
# Prueba con archivos Bondad.xlsx e independencia.xlsx
=


# 1. CONFIGURACION DEL ENTORNO Y GESTION DE RECURSOS


# Librerias fundamentales (requeridas por la practica)
library(ggplot2)  # Visualizacion con graficos de calidad
library(here)     # Gestion de rutas relativas al proyecto
library(readxl)   # Lectura de archivos Excel

# Libreria adicional justificada:
# R6: Diseno orientado a objetos con clases R6, facilitando encapsulacion
#     modular de la logica estadistica y reutilizacion entre pruebas Chi^2.
library(R6)

# Modularidad: Importacion de funciones desde Funciones/
source(here("IyM_Practica_01_Equipo_06", "Funciones", "ChiSquareClasses.R"))

# Crear directorio de Resultados si no existe
dir.create(here("IyM_Practica_01_Equipo_06", "Resultados"), showWarnings = FALSE)

print("================================================================\n")
print("  PRACTICA #1: PRUEBAS CHI-CUADRADA (Chi^2)                    \n")
print("  Pruebas con Datos de Excel                                    \n")
print("================================================================\n")


# 2. CARGA DE DATOS DESDE ARCHIVOS EXCEL (SIN CABECERAS, MULTIPLES HOJAS)

print("\n>> Cargando datasets desde archivos Excel...\n")

# Obtener nombres de hojas
bondad_sheets <- excel_sheets(here("IyM_Practica_01_Equipo_06", "Datos", "Bondad.xlsx"))
independencia_sheets <- excel_sheets(here("IyM_Practica_01_Equipo_06", "Datos", "independencia.xlsx"))

print(sprintf("  Bondad.xlsx: %d hojas encontradas\n", length(bondad_sheets)))
print(sprintf("  independencia.xlsx: %d hojas encontradas\n", length(independencia_sheets)))

# Leer todas las hojas de Bondad (no tienen cabecera)
bondad_lista <- list()
for (i in seq_along(bondad_sheets)) {
  bondad_lista[[i]] <- read_excel(
    here("IyM_Practica_01_Equipo_06", "Datos", "Bondad.xlsx"),
    sheet = i,
    col_names = FALSE
  )
}
names(bondad_lista) <- bondad_sheets

# Leer todas las hojas de Independencia (no tenen cabecera)
independencia_lista <- list()
for (i in seq_along(independencia_sheets)) {
  independencia_lista[[i]] <- read_excel(
    here("IyM_Practica_01_Equipo_06", "Datos", "independencia.xlsx"),
    sheet = i,
    col_names = FALSE
  )
}
names(independencia_lista) <- independencia_sheets

print("  [OK] Archivos Excel cargados correctamente\n")



# 3. PRUEBAS DE BONDAD DE AJUSTE (10 HOJAS)

print("\n\n################################################################\n")
print("  SECCION I: PRUEBAS DE BONDAD DE AJUSTE                        \n")
print("################################################################\n")

resultados_bondad_excel <- list()

# Procesar cada hoja de Bondad
for (i in seq_along(bondad_lista)) {
  print(sprintf("\n================================================================\n"))
  print(sprintf("  Hoja %d: %s\n", i, bondad_sheets[i]))
  print(sprintf("================================================================\n"))
  
  datos <- bondad_lista[[i]]
  print("\n>> Datos de la hoja:\n")
  print(datos)
  
  # Asumiendo que la primera columna son categorías y la segunda son frecuencias
  if (ncol(datos) >= 2) {
    cat_bondad <- datos[[1]]
    obs_bondad <- datos[[2]]
    
    print(sprintf("\n  Categorias: %s\n", paste(cat_bondad, collapse = ", ")))
    print(sprintf("  Frecuencias: %s\n", paste(obs_bondad, collapse = ", ")))
    
    fit_test <- GoodnessOfFit$new(obs_bondad, cat_bondad)
    
    # Intentar ajuste uniforme por defecto (ajustar según necesidad)
    fit_test$fit_distribution("uniforme")
    fit_test$print_detail_table()
    fit_test$print_results(sprintf("Bondad de Ajuste - Hoja %d", i))
    
    # Guardar gráfico
    fit_test$plot_fit(
      guardar = TRUE, 
      ruta = here("IyM_Practica_01_Equipo_06", "Resultados", 
                  sprintf("bondad_hoja_%02d.png", i))
    )
    
    resultados_bondad_excel[[i]] <- fit_test
  } else {
    print("  [ADVERTENCIA] Formato de datos no reconocido\n")
  }
}



# 4. PRUEBAS DE INDEPENDENCIA (5 HOJAS)

print("  SECCION II: PRUEBAS DE INDEPENDENCIA                          \n")

resultados_independencia_excel <- list()

# Procesar cada hoja de Independencia
for (i in seq_along(independencia_lista)) {
  print(sprintf("\n================================================================\n"))
  print(sprintf("  Hoja %d: %s\n", i, independencia_sheets[i]))
  print(sprintf("================================================================\n"))
  
  datos <- independencia_lista[[i]]
  print("\n>> Datos de la hoja:\n")
  print(datos)
  
  # Convertir a matriz de contingencia
  # Asumiendo que todos los datos son la tabla de contingencia
  tabla_contingencia <- as.matrix(datos)
  
  print(sprintf("\n  Dimensiones de la tabla: %d x %d\n", 
              nrow(tabla_contingencia), ncol(tabla_contingencia)))
  
  test_indep <- IndependenceTest$new(tabla_contingencia)
  test_indep$run_test()
  test_indep$print_results()
  
  resultados_independencia_excel[[i]] <- test_indep
}


# 5. RESUMEN Y GUARDADO DE RESULTADOS

print("\n\n================================================================\n")
print("  GUARDANDO RESULTADOS EN Resultados/                            \n")
print("================================================================\n")

# Reporte completo en archivo de texto
sink(here("IyM_Practica_01_Equipo_06", "Resultados", "reporte_datos_prueba.txt"))

print("================================================================\n")
print("  REPORTE DE PRUEBAS CHI-CUADRADA - DATOS DE EXCEL              \n")
print(sprintf("  Fecha de ejecucion: %s\n", Sys.time()))
print("================================================================\n")

print("\n\n################################################################\n")
print("  RESUMEN - PRUEBAS DE BONDAD DE AJUSTE                         \n")
print("################################################################\n")
for (i in seq_along(resultados_bondad_excel)) {
  print(sprintf("\n--- Hoja %d: %s ---\n", i, bondad_sheets[i]))
  if (!is.null(resultados_bondad_excel[[i]])) {
    resultados_bondad_excel[[i]]$print_results(sprintf("Bondad - Hoja %d", i))
  }
}

print("\n\n################################################################\n")
print("  RESUMEN - PRUEBAS DE INDEPENDENCIA                            \n")
print("################################################################\n")
for (i in seq_along(resultados_independencia_excel)) {
  print(sprintf("\n--- Hoja %d: %s ---\n", i, independencia_sheets[i]))
  if (!is.null(resultados_independencia_excel[[i]])) {
    resultados_independencia_excel[[i]]$print_results()
  }
}

sink()

print("\n  >> Reporte guardado en: Resultados/reporte_datos_prueba.txt\n")
print("\n================================================================\n")
print("  EJECUCION COMPLETADA                                           \n")
print(sprintf("  - %d pruebas de bondad de ajuste realizadas\n", length(bondad_sheets)))
print(sprintf("  - %d pruebas de independencia realizadas\n", length(independencia_sheets)))
print("================================================================\n")


