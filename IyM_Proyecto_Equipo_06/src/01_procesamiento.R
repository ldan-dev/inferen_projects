library(here)

ruta_quijote <- here("IyM_Proyecto_Equipo_06","src", "quijote")

# Archivos
ruta_input  <- file.path(ruta_quijote, "texto.txt")
ruta_output <- file.path(ruta_quijote, "limpio.txt")

# Verificar si la carpeta existe
if (!dir.exists(ruta_quijote)) {
  stop("Error: La carpeta 'src/quijote/' no existe. Por favor, créala.")
}

# ------------------------------------------------------------------------------
# PASO 1: LIMPIEZA
# ------------------------------------------------------------------------------
cat("Procesando limpieza desde:", ruta_input, "\n")
texto_para_limpiar <- readLines(ruta_input, encoding = "UTF-8")
texto_completo <- paste(texto_para_limpiar, collapse = " ")

limpiar_texto <- function(texto) {
  texto <- toupper(texto)
  texto <- chartr("ÁÉÍÓÚÜÑ", "AEIOUUN", texto)
  texto <- gsub("[^A-Z ]", "", texto)
  texto <- gsub(" +", " ", texto)
  texto <- trimws(texto)
  return(texto)
}

limpio <- limpiar_texto(texto_completo)
writeLines(limpio, ruta_output)
cat("Archivo guardado en:", ruta_output, "\n")

# ------------------------------------------------------------------------------
# PASO 2: CONSTRUCCIÓN DE LA MATRIZ DE TRANSICIÓN
# ------------------------------------------------------------------------------
cat("Construyendo matriz de transición...\n")

alfabeto <- c(LETTERS, " ")
caracteres_validos <- alfabeto

conteos_matriz <- matrix(0.01, nrow = 27, ncol = 27, 
                         dimnames = list(caracteres_validos, caracteres_validos))

chars_corpus <- strsplit(limpio, "")[[1]]
n_corpus <- length(chars_corpus)

for(i in 1:(n_corpus - 1)) {
  c1 <- chars_corpus[i]
  c2 <- chars_corpus[i+1]
  if(c1 %in% caracteres_validos && c2 %in% caracteres_validos) {
    conteos_matriz[c1, c2] <- conteos_matriz[c1, c2] + 1
  }
}

prob_matriz <- conteos_matriz / rowSums(conteos_matriz)
log_matriz <- log(prob_matriz)

cat("Matriz de log-probabilidades construida correctamente.\n")
