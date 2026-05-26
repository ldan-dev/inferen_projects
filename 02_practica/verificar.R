#!/usr/bin/env Rscript
# ==============================================================================
# SCRIPT DE VERIFICACIÓN - Práctica #2
# Valida que todos los componentes estén en lugar y funcionen correctamente
# ==============================================================================

cat("\n╔════════════════════════════════════════════════════════════════╗\n")
cat("║  VERIFICACIÓN DE INTEGRIDAD - Práctica #2                     ║\n")
cat("╚════════════════════════════════════════════════════════════════╝\n\n")

# --- 1. VERIFICAR DIRECTORIOS ---
cat("✓ VERIFICANDO DIRECTORIOS...\n")

directorios_requeridos <- c("functions", "plots", "resultados", "data")
for (dir_name in directorios_requeridos) {
  if (dir.exists(dir_name)) {
    cat("  ✓", dir_name, "/\n")
  } else {
    cat("  ✗ FALTA:", dir_name, "/\n")
    dir.create(dir_name, showWarnings = FALSE)
    cat("     (Creado automáticamente)\n")
  }
}

# --- 2. VERIFICAR ARCHIVOS R ---
cat("\n✓ VERIFICANDO ARCHIVOS R...\n")

archivos_r <- c(
  "main.R",
  "functions/optimization.R",
  "functions/training.R",
  "functions/utils.R",
  "functions/eda_rl_rp.R"
)

for (archivo in archivos_r) {
  if (file.exists(archivo)) {
    tamaño <- file.size(archivo)
    cat("  ✓", archivo, "(", tamaño, "bytes )\n")
  } else {
    cat("  ✗ FALTA:", archivo, "\n")
  }
}

# --- 3. VERIFICAR LIBRERÍAS REQUERIDAS ---
cat("\n✓ VERIFICANDO LIBRERÍAS...\n")

librerias_requeridas <- c(
  "dplyr", "ggplot2", "car", "corrplot", "MASS", "tidyr",
  "caret", "nnet", "palmerpenguins", "mlbench"
)

librerias_faltantes <- c()

for (lib in librerias_requeridas) {
  if (require(lib, character.only = TRUE, quietly = TRUE)) {
    cat("  ✓", lib, "\n")
  } else {
    cat("  ✗", lib, "NO INSTALADA\n")
    librerias_faltantes <- c(librerias_faltantes, lib)
  }
}

if (length(librerias_faltantes) > 0) {
  cat("\n⚠️  Librerías faltantes:", paste(librerias_faltantes, collapse = ", "), "\n")
  cat("   Instalar con: install.packages(c(", 
      paste(sprintf('"%s"', librerias_faltantes), collapse = ", "),
      "))\n")
}

# --- 4. VERIFICAR FUNCIONES CRÍTICAS ---
cat("\n✓ VERIFICANDO FUNCIONES DEFINIDAS...\n")

source("functions/optimization.R", verbose = FALSE)
source("functions/training.R", verbose = FALSE)
source("functions/utils.R", verbose = FALSE)

funciones_requeridas <- c(
  # optimization.R
  "enlace_identidad", "enlace_logit", "enlace_log",
  "gradiente", "validar", "descenso_gradiente", "predecir_glm",
  # training.R
  "entrenar_lineal", "entrenar_logistica_binaria", 
  "entrenar_logistica_multiclase", "entrenar_poisson", "entrenar",
  # utils.R
  "cargar_y_limpiar", "calcular_odds_ratio", "diagnosticar_multicolinealidad",
  "diagnosticar_sobredispersion", "calcular_r2_ajustado", 
  "tabla_inferencia", "exportar_resultados"
)

funciones_encontradas <- 0
for (func in funciones_requeridas) {
  if (exists(func, mode = "function")) {
    cat("  ✓", func, "\n")
    funciones_encontradas <- funciones_encontradas + 1
  } else {
    cat("  ✗ NO ENCONTRADA:", func, "\n")
  }
}

cat("\n  Funciones encontradas:", funciones_encontradas, "/", 
    length(funciones_requeridas), "\n")

# --- 5. RESUMEN FINAL ---
cat("\n╔════════════════════════════════════════════════════════════════╗\n")
cat("║  RESUMEN DE VERIFICACIÓN                                       ║\n")
cat("╚════════════════════════════════════════════════════════════════╝\n\n")

if (funciones_encontradas == length(funciones_requeridas) && 
    length(librerias_faltantes) == 0) {
  cat("✓ ✓ ✓  PROYECTO LISTO PARA EJECUTAR  ✓ ✓ ✓\n\n")
  cat("Próximo paso:\n")
  cat("  Ejecutar: source('main.R')\n\n")
} else {
  cat("⚠️  FALTAN ELEMENTOS - REVISAR ARRIBA\n\n")
}

cat("═══════════════════════════════════════════════════════════════\n\n")
