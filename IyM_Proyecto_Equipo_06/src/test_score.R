# Verificar la clave correcta manualmente
# El texto cifrado del equipo 06:
cifrado <- "RHUTRDPHUXKURHURXYJDHUSXRUHRPHUMDHRXKUCDXEXYURGKUMGYMXTAGKUWDXUXYUXRRHUKXUXYJXYSEHEXY"

# La frase correcta (cita de Don Quijote, Parte II, Cap. XVI):
# "LA PLUMA ES LA LENGUA DEL ALMA CUALES FUEREN LOS CONCEPTOS QUE EN ELLA SE ENGENDRAREN"
correcto <- "LA PLUMA ES LA LENGUA DEL ALMA CUALES FUEREN LOS CONCEPTOS QUE EN ELLA SE ENGENDRAREN"

cat("Longitud cifrado:", nchar(cifrado), "\n")
cat("Longitud correcto:", nchar(correcto), "\n")

# Derivar el mapeo letra por letra
chars_cif <- strsplit(cifrado, "")[[1]]
chars_cor <- strsplit(correcto, "")[[1]]

# Construir la tabla de mapeo
mapeo <- data.frame(cifrado = chars_cif, plano = chars_cor)
mapeo_unico <- unique(mapeo)
mapeo_unico <- mapeo_unico[order(mapeo_unico$cifrado), ]

cat("\nMapeo derivado (cifrado -> plano):\n")
for (i in 1:nrow(mapeo_unico)) {
  c <- mapeo_unico$cifrado[i]
  p <- mapeo_unico$plano[i]
  if (c == " ") c <- "SPC"
  if (p == " ") p <- "SPC"
  cat(sprintf("  %s -> %s\n", c, p))
}

# Verificar consistencia (que no haya conflictos)
cat("\n¿Conflictos?\n")
for (ch in unique(chars_cif)) {
  valores <- unique(chars_cor[chars_cif == ch])
  if (length(valores) > 1) {
    cat("CONFLICTO:", ch, "->", paste(valores, collapse=", "), "\n")
  }
}
cat("Verificación completa.\n")
