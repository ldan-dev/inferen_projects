library(dplyr)
library(ggplot2)
library(car)
library(corrplot)
library(MASS)
library(tidyr)

# ==============================================================================
# CASO 1: REGRESIÓN LINEAL (Dataset: trees)
# Variable Respuesta: Volume | Predictoras: Girth, Height
# ==============================================================================

# --- PASO 1: Ingesta, Limpieza y Descriptivos ---
data(trees)
df_lineal <- distinct(trees) 

cat("\n--- Estructura y Resumen Estadístico (Lineal) ---\n")
str(df_lineal)
summary(df_lineal)

# Lógica estricta de NAs
porcentaje_nas_lin <- colMeans(is.na(df_lineal))
col_drop_lin <- names(porcentaje_nas_lin[porcentaje_nas_lin > 0.60])

if(length(col_drop_lin) > 0) {
  df_lineal <- df_lineal %>% select(-any_of(col_drop_lin))
}

if(any(porcentaje_nas_lin > 0 & porcentaje_nas_lin <= 0.05)) {
  df_lineal <- na.omit(df_lineal)
} else if(any(porcentaje_nas_lin > 0.05 & porcentaje_nas_lin <= 0.60)) {
  df_lineal <- df_lineal %>% 
    mutate(across(where(is.numeric), ~ifelse(is.na(.), median(., na.rm = TRUE), .)))
}

# --- PASO 2 y 3: Análisis Univariante y Boxplots ---
p1 <- ggplot(df_lineal, aes(x = Volume)) +
  geom_histogram(aes(y = after_stat(density)), bins = 10, fill = "steelblue", color = "black", alpha = 0.7) +
  geom_density(color = "red", linewidth = 1) +
  theme_minimal() +
  labs(title = "Distribución del Volumen (trees)", x = "Volumen", y = "Densidad")

df_lineal_long <- pivot_longer(df_lineal, cols = everything(), names_to = "Variable", values_to = "Valor")
p2 <- ggplot(df_lineal_long, aes(x = Variable, y = Valor, fill = Variable)) +
  geom_boxplot(outlier.color = "red", outlier.shape = 16, outlier.size = 3) +
  theme_minimal() +
  labs(title = "Detección de Outliers (IQR) - trees", y = "Valor")

# --- PASO 4: Análisis Multivariante ---
cor_matrix_lineal <- cor(df_lineal, method = "pearson")

p3 <- ggplot(df_lineal, aes(x = Girth, y = Volume)) +
  geom_point(size = 3, alpha = 0.6) +
  geom_smooth(method = "loess", formula = 'y ~ x', color = "blue", se = FALSE) +
  geom_smooth(method = "lm", formula = 'y ~ x', color = "red", linetype = "dashed", se = FALSE) +
  theme_minimal() +
  labs(title = "Relación Girth vs Volume con LOESS y Ajuste Lineal")

modelo_dummy_lin <- lm(Volume ~ Girth + Height, data = df_lineal)
vif_valores <- vif(modelo_dummy_lin)

# --- PASO 5: Exportación Automatizada de Resultados ---
# Asegúrate de tener creadas las carpetas "plots" y "resultados" en tu R Project
ggsave("plots/trees_01_volume_density.png", plot = p1, width = 7, height = 5, dpi = 300)
ggsave("plots/trees_02_outliers_boxplots.png", plot = p2, width = 7, height = 5, dpi = 300)
ggsave("plots/trees_04_linearity_loess.png", plot = p3, width = 7, height = 5, dpi = 300)

png(filename = "plots/trees_03_correlation_matrix.png", width = 1800, height = 1800, res = 300)
corrplot(cor_matrix_lineal, method = "color", type = "upper", addCoef.col = "black", 
         tl.col = "black", title = "Correlación de Pearson", mar=c(0,0,1,0))
dev.off()

resumen_lineal <- data.frame(
  Variable_Predictora = names(vif_valores),
  VIF = as.numeric(vif_valores)
)
write.csv(resumen_lineal, "resultados/metricas_diagnostico_lineal.csv", row.names = FALSE)


# ==============================================================================
# CASO 2: REGRESIÓN DE POISSON (Dataset: quine)
# Variable Respuesta: Days (Conteo) | Predictoras: Eth, Sex, Age, Lrn
# ==============================================================================

# --- PASO 1: Ingesta, Limpieza y Descriptivos ---
data(quine)
df_poisson <- distinct(quine)

cat("\n--- Estructura y Resumen Estadístico (Poisson) ---\n")
str(df_poisson)
summary(df_poisson)

porcentaje_nas_poi <- colMeans(is.na(df_poisson))
col_drop_poi <- names(porcentaje_nas_poi[porcentaje_nas_poi > 0.60])

if(length(col_drop_poi) > 0) {
  df_poisson <- df_poisson %>% select(-any_of(col_drop_poi))
}

if(any(porcentaje_nas_poi > 0 & porcentaje_nas_poi <= 0.05)) {
  df_poisson <- na.omit(df_poisson)
} else if(any(porcentaje_nas_poi > 0.05 & porcentaje_nas_poi <= 0.60)) {
  df_poisson <- df_poisson %>% 
    mutate(across(where(is.numeric), ~ifelse(is.na(.), median(., na.rm = TRUE), .)))
}

# --- PASO 2 y 3: Análisis Univariante y Atípicos ---
p4 <- ggplot(df_poisson, aes(x = Days)) +
  geom_histogram(binwidth = 2, fill = "darkgreen", color = "black", alpha = 0.7) +
  theme_minimal() +
  labs(title = "Distribución de Días de Ausencia (Conteo)", x = "Días", y = "Frecuencia")

p5 <- ggplot(df_poisson, aes(x = Age, y = Days, fill = Age)) +
  geom_boxplot(outlier.color = "red", outlier.size = 2) +
  theme_minimal() +
  labs(title = "Ausencias por Grupo de Edad (Detección de Atípicos)")

# --- PASO 4: Análisis Multivariante ---
p6 <- ggplot(df_poisson, aes(x = Eth, y = Days, fill = Sex)) +
  geom_boxplot() +
  facet_wrap(~Lrn) +
  theme_minimal() +
  labs(title = "Interacción Multivariante: Etnia, Sexo, Aprendizaje y Ausencias")

# --- PASO 5: Diagnóstico Estadístico de Sobredispersión y Exportación ---
media_ausencias <- mean(df_poisson$Days)
varianza_ausencias <- var(df_poisson$Days)

ggsave("plots/quine_01_days_histogram.png", plot = p4, width = 7, height = 5, dpi = 300)
ggsave("plots/quine_02_age_outliers.png", plot = p5, width = 7, height = 5, dpi = 300)
ggsave("plots/quine_03_multivariate_facets.png", plot = p6, width = 9, height = 6, dpi = 300)

resumen_poisson <- data.frame(
  Metrica = c("Media Muestral (y_bar)", "Varianza Muestral (s^2)", "Presencia_Sobredispersión"),
  Valor = c(round(media_ausencias, 2), round(varianza_ausencias, 2), 
            as.character(varianza_ausencias > media_ausencias))
)
write.csv(resumen_poisson, "resultados/diagnostico_sobredispersion_poisson.csv", row.names = FALSE)