if (!require(here)) install.packages("here")
library(here)

# ------------------------------------------------------------------------------
# PASO 1: LECTURA Y PROCESAMIENTO DEL TEXTO
# ------------------------------------------------------------------------------
# Definir rutas relativas al proyecto
ruta_input  <- here("texto.txt")
ruta_output <- here("limpio.txt")

# Verificar existencia del archivo
if (!file.exists(ruta_input)) {
  stop("Error: No se encontró 'texto.txt' en la raíz del proyecto.")
}

cat("Procesando limpieza de datos...\n")
texto_para_limpiar <- readLines(ruta_input, encoding = "UTF-8")
texto_completo <- paste(texto_para_limpiar, collapse = " ")

# Función de limpieza estricta
limpiar_texto <- function(texto) {
  texto <- toupper(texto)
  texto <- chartr("ÁÉÍÓÚÜÑ", "AEIOUUN", texto)
  texto <- gsub("[^A-Z ]", "", texto)
  texto <- gsub(" +", " ", texto)
  texto <- trimws(texto)
  return(texto)
}

# Ejecutar limpieza
limpio <- limpiar_texto(texto_completo)

# Guardar copia limpia
writeLines(limpio, ruta_output)
cat("Archivo 'limpio.txt' creado exitosamente.\n")

# ------------------------------------------------------------------------------
# PASO 2: CONSTRUCCIÓN DE LA MATRIZ DE TRANSICIÓN
# ------------------------------------------------------------------------------
cat("Construyendo matriz de transición...\n")

alfabeto <- c(LETTERS, " ")
caracteres_validos <- alfabeto

# Inicializar matriz con 1 (Suavizado de Laplace)
conteos_matriz <- matrix(1, nrow = 27, ncol = 27, 
                         dimnames = list(caracteres_validos, caracteres_validos))

# Contar transiciones
chars_corpus <- strsplit(limpio, "")[[1]]
n_corpus <- length(chars_corpus)

for(i in 1:(n_corpus - 1)) {
  c1 <- chars_corpus[i]
  c2 <- chars_corpus[i+1]
  if(c1 %in% caracteres_validos && c2 %in% caracteres_validos) {
    conteos_matriz[c1, c2] <- conteos_matriz[c1, c2] + 1
  }
}

# Calcular log-probabilidades para el modelo
prob_matriz <- conteos_matriz / rowSums(conteos_matriz)
log_matriz <- log(prob_matriz)

cat("Matriz de log-probabilidades construida correctamente.\n")