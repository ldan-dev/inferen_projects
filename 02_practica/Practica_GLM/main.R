# script principal eda regresion logistica

# ruta
if (file.exists("Practica_GLM/functions/utils.R")) {
  source("Practica_GLM/functions/utils.R")
  out_dir <- "Practica_GLM/"
} else if (file.exists("functions/utils.R")) {
  source("functions/utils.R")
  out_dir <- ""
} else {
  stop("no se encuentra utils.R, checa tu directorio")
}

# paquetes
paquetes <- c("dplyr", "ggplot2", "car", "mlbench", "palmerpenguins", "corrplot", "tidyr")
nuevos_paquetes <- paquetes[!(paquetes %in% installed.packages()[,"Package"])]
if(length(nuevos_paquetes)) install.packages(nuevos_paquetes, repos = "http://cran.us.r-project.org")

library(dplyr)
library(ggplot2)
library(car)
library(mlbench)
library(palmerpenguins)
library(corrplot)
library(tidyr)


# =============================================================
# 1. regresion logistica binaria (pima indians)
# =============================================================
cat("\n--- iniciando eda binaria ---\n")

data("PimaIndiansDiabetes2")
df_bin <- PimaIndiansDiabetes2
df_bin$diabetes <- as.factor(df_bin$diabetes)

# inspeccion inicial
cat("\ndimensiones del dataset:\n")
print(dim(df_bin))
cat("\nestructura:\n")
str(df_bin)
cat("\nresumen estadistico:\n")
print(summary(df_bin))
cat("\nprimeras filas:\n")
print(head(df_bin))

# valores faltantes por columna
cat("\nporcentaje de NAs por columna:\n")
print(round(colMeans(is.na(df_bin)) * 100, 2))

# limpiar
df_bin_clean <- limpiar_datos(df_bin)
cat("\ndimensiones tras limpieza:", dim(df_bin_clean), "\n")

# guardar limpio
write.csv(df_bin_clean, paste0(out_dir, "resultados/PimaIndians_clean.csv"), row.names = FALSE)

# grafico desbalance
p_bin_target <- ggplot(df_bin_clean, aes(x = diabetes, fill = diabetes)) +
  geom_bar() + theme_minimal() + labs(title = "distribucion clases diabetes")
ggsave(paste0(out_dir, "plots/binaria_clases.png"), p_bin_target, width = 6, height = 4)

# densidades
df_bin_long <- df_bin_clean %>% select_if(is.numeric) %>% gather()
p_bin_hist <- ggplot(df_bin_long, aes(x = value)) +
  geom_density(fill = "blue", alpha = 0.5) + facet_wrap(~key, scales = "free") + theme_minimal()
ggsave(paste0(out_dir, "plots/binaria_distribuciones.png"), p_bin_hist, width = 8, height = 6)

# outliers: visualizacion y conteo por variable
cat("\noutliers detectados por IQR (binaria):\n")
contar_outliers(df_bin_clean)
cat("nota: los valores extremos en insulina y glucosa corresponden\n")
cat("a variaciones fisiologicas reales, no errores de medicion.\n")

p_bin_outliers <- ggplot(df_bin_long, aes(x = key, y = value)) +
  geom_boxplot(fill = "orange", outlier.color = "red") + coord_flip() + theme_minimal()
ggsave(paste0(out_dir, "plots/binaria_outliers.png"), p_bin_outliers, width = 8, height = 6)

# correlacion y vif
png(paste0(out_dir, "plots/binaria_correlacion.png"))
corrplot(cor(df_bin_clean %>% select_if(is.numeric)), method = "circle")
dev.off()

modelo_vif_bin <- glm(diabetes ~ ., data = df_bin_clean, family = binomial)
vif_bin <- vif(modelo_vif_bin)
cat("\n--- vif binaria ---\n")
print(vif_bin)
capture.output(vif_bin, file = paste0(out_dir, "resultados/vif_binaria.txt"))

# boxplots cruzados
df_bin_cross <- df_bin_clean %>% pivot_longer(cols = where(is.numeric), names_to = "Variable", values_to = "Valor")
p_bin_cross <- ggplot(df_bin_cross, aes(x = diabetes, y = Valor, fill = diabetes)) +
  geom_boxplot() + facet_wrap(~Variable, scales = "free_y") + theme_minimal()
ggsave(paste0(out_dir, "plots/binaria_cruzados.png"), p_bin_cross, width = 10, height = 8)


# =============================================================
# 2. regresion multiclase (penguins)
# =============================================================
cat("\n--- iniciando eda multiclase ---\n")

data("penguins")
df_multi <- penguins
df_multi$species <- as.factor(df_multi$species)

# inspeccion inicial
cat("\ndimensiones del dataset:\n")
print(dim(df_multi))
cat("\nestructura:\n")
str(df_multi)
cat("\nresumen estadistico:\n")
print(summary(df_multi))
cat("\nprimeras filas:\n")
print(head(df_multi))

# valores faltantes
cat("\nporcentaje de NAs por columna:\n")
print(round(colMeans(is.na(df_multi)) * 100, 2))

# limpieza
df_multi_clean <- limpiar_datos(df_multi)
cat("\ndimensiones tras limpieza:", dim(df_multi_clean), "\n")

# guardar
write.csv(df_multi_clean, paste0(out_dir, "resultados/penguins_clean.csv"), row.names = FALSE)

# grafico desbalance
p_multi_target <- ggplot(df_multi_clean, aes(x = species, fill = species)) +
  geom_bar() + theme_minimal() + labs(title = "distribucion pinguinos")
ggsave(paste0(out_dir, "plots/multiclase_clases.png"), p_multi_target, width = 6, height = 4)

# densidades
df_multi_long <- df_multi_clean %>% select_if(is.numeric) %>% gather()
p_multi_hist <- ggplot(df_multi_long, aes(x = value)) +
  geom_density(fill = "green", alpha = 0.5) + facet_wrap(~key, scales = "free") + theme_minimal()
ggsave(paste0(out_dir, "plots/multiclase_distribuciones.png"), p_multi_hist, width = 8, height = 6)

# outliers: conteo y nota
cat("\noutliers detectados por IQR (multiclase):\n")
contar_outliers(df_multi_clean)
cat("nota: los outliers en masa corporal y largo de aleta reflejan\n")
cat("variacion biologica entre especies, son utiles para la clasificacion.\n")

p_multi_outliers <- ggplot(df_multi_long, aes(x = key, y = value)) +
  geom_boxplot(fill = "purple", outlier.color = "red") + coord_flip() + theme_minimal()
ggsave(paste0(out_dir, "plots/multiclase_outliers.png"), p_multi_outliers, width = 8, height = 6)

# correlacion y vif
png(paste0(out_dir, "plots/multiclase_correlacion.png"))
corrplot(cor(df_multi_clean %>% select_if(is.numeric)), method = "circle")
dev.off()

modelo_vif_multi <- lm(as.numeric(species) ~ bill_length_mm + bill_depth_mm + flipper_length_mm + body_mass_g, data = df_multi_clean)
vif_multi <- vif(modelo_vif_multi)
cat("\n--- vif multiclase ---\n")
print(vif_multi)
capture.output(vif_multi, file = paste0(out_dir, "resultados/vif_multiclase.txt"))

# boxplots cruzados
df_multi_cross <- df_multi_clean %>% select(species, where(is.numeric)) %>% pivot_longer(cols = -species, names_to = "Variable", values_to = "Valor")
p_multi_cross <- ggplot(df_multi_cross, aes(x = species, y = Valor, fill = species)) +
  geom_boxplot() + facet_wrap(~Variable, scales = "free_y") + theme_minimal()
ggsave(paste0(out_dir, "plots/multiclase_cruzados.png"), p_multi_cross, width = 10, height = 8)

cat("\n--- fin eda ---\n")
