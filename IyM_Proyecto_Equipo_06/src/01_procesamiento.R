# Asegúrate de tener instalado el paquete: install.packages("here")
library(here)

# ------------------------------------------------------------------------------
# PASO 1: PROCESAR DON QUIJOTE
# ------------------------------------------------------------------------------
cat("Procesando limpieza...\n")

# Usamos here() para buscar el archivo en la carpeta 'src' relativa a tu proyecto
ruta_input <- here("texto.txt")
texto_para_limpiar <- readLines(ruta_input, encoding = "UTF-8")
texto_completo <- paste(texto_para_limpiar, collapse = " ")

# ------------------------------------------------------------------------------
# LIMPIAR DATOS
# ------------------------------------------------------------------------------
limpiar_texto <- function(texto) {
  texto <- toupper(texto)
  texto <- chartr("ÁÉÍÓÚÜÑ", "AEIOUUN", texto)
  texto <- gsub("[^A-Z ]", "", texto)
  texto <- gsub(" +", " ", texto)
  texto <- trimws(texto)
  
  return(texto)
}
corpus_limpio <- limpiar_texto(texto_completo)

writeLines(corpus_limpio, ruta_output)
cat("Archivo 'corpus_limpio.txt' creado en:", ruta_output, "\n")

# ------------------------------------------------------------------------------
# PASO 2: CONSTRUCCIÓN DE LA MATRIZ DE TRANSICIÓN 
# ------------------------------------------------------------------------------
alfabeto <- c(LETTERS, " ")
caracteres_validos <- alfabeto

conteos_matriz <- matrix(1, nrow = 27, ncol = 27, 
                         dimnames = list(caracteres_validos, caracteres_validos))

chars_corpus <- strsplit(corpus_limpio, "")[[1]]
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