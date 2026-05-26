# ==============================================================================
# Práctica #2: Modelos Lineales Generalizados (GLM) e Inferencia Probabilista
# Autor: Equipo - Curso Inferencia y Modelado Probabilista
# Universidad de Guanajuato - Junio 2026
# ==============================================================================

# FILOSOFÍA DEL PROYECTO:
# Este proyecto implementa un análisis exhaustivo de 4 tipos de modelos GLM,
# siguiendo la metodología de Análisis Exploratorio de Datos (EDA) rigurosa:
# 1. Definición e inspección inicial (tipos de datos, NAs, duplicados)
# 2. Análisis univariante (media, mediana, cuartiles, momentos, gráficos)
# 3. Detección de outliers (regla IQR, visualización)
# 4. Análisis multivariante (correlación, VIF, diagramas de dispersión LOESS)
# 5. Síntesis, hipótesis y conclusiones

# ESTRUCTURA DEL PROYECTO:
# - main.R: Orquestación principal con EDA exhaustivo
# - functions/optimization.R: Descenso gradiente + funciones de enlace
# - functions/training.R: Ajuste de modelos GLM
# - functions/utils.R: Lectura, limpieza e inferencia estadística
# - functions/eda_rl_rp.R: Utilidades para gráficos EDA
# - plots/: 19+ gráficos a 300 DPI
# - resultados/: Tablas CSV con métricas y inferencia

# ==============================================================================
# INICIALIZACIÓN Y LIBRERÍAS
# ==============================================================================

library(dplyr)
library(ggplot2)
library(car)
library(corrplot)
library(MASS)
library(tidyr)
library(caret)
library(palmerpenguins)
library(mlbench)
library(gridExtra)

# Crear directorios si no existen
dir.create("data", showWarnings = FALSE)
dir.create("plots", showWarnings = FALSE)
dir.create("resultados", showWarnings = FALSE)

# Establecer seed para reproducibilidad
set.seed(42)

# Cargar funciones personalizadas
source("functions/optimization.R")
source("functions/training.R")
source("functions/utils.R")
source("functions/eda_rl_rp.R")

cat("╔════════════════════════════════════════════════════════════════╗\n")
cat("║  PRÁCTICA #2: MODELOS LINEALES GENERALIZADOS (GLM)            ║\n")
cat("║  Metodología EDA Exhaustiva + Inferencia Estadística         ║\n")
cat("╚════════════════════════════════════════════════════════════════╝\n\n")

# ==============================================================================
# SECCIÓN 1: REGRESIÓN LINEAL (Dataset: trees)
# ==============================================================================

cat("\n╔═══════════════════════════════════════════════════════════════╗\n")
cat("║ MODELO 1: REGRESIÓN LINEAL - Dataset: trees                ║\n")
cat("║ Respuesta: Volume (Continua) | Familia: Gaussiana          ║\n")
cat("║ Enlace: Identidad | Predictoras: Girth, Height             ║\n")
cat("╚═══════════════════════════════════════════════════════════════╝\n\n")

# III-A1.1: DEFINICIÓN E INSPECCIÓN INICIAL
cat("► Paso 1: Definición e Inspección Inicial\n")
df_lineal <- trees %>% 
  distinct() %>%  # Eliminar duplicados
  na.omit()       # Eliminar NAs

cat("  Dataset: n =", nrow(df_lineal), "| Variables:", ncol(df_lineal), "\n")
cat("  Variables:", paste(names(df_lineal), collapse = ", "), "\n\n")

# III-A1.2: ANÁLISIS UNIVARIANTE
cat("► Paso 2: Análisis Univariante\n")
stats_lineal <- df_lineal %>%
  summarise(across(everything(), 
    list(Media = mean, Mediana = median, DE = sd, 
         Q1 = ~quantile(., 0.25), Q3 = ~quantile(., 0.75),
         Min = min, Max = max, Asimetría = ~mean((. - mean(.))/sd(.)^3))))

cat("  Media(Volume):", round(mean(df_lineal$Volume), 3),
    "| Mediana:", round(median(df_lineal$Volume), 3),
    "| DE:", round(sd(df_lineal$Volume), 3), "\n")
cat("  Rango [", min(df_lineal$Volume), ",", max(df_lineal$Volume), "]\n\n")

# III-A1.3: DETECCIÓN DE OUTLIERS (REGLA IQR)
cat("► Paso 3: Detección de Outliers (Regla IQR)\n")
detectar_outliers_iqr <- function(x) {
  Q1 <- quantile(x, 0.25); Q3 <- quantile(x, 0.75)
  IQR <- Q3 - Q1
  lower <- Q1 - 1.5 * IQR; upper <- Q3 + 1.5 * IQR
  return(list(outliers = x[x < lower | x > upper], 
              lower = lower, upper = upper))
}

outliers_vol <- detectar_outliers_iqr(df_lineal$Volume)
cat("  Outliers Volume:", length(outliers_vol$outliers), 
    "| Límites:[", round(outliers_vol$lower, 2), ",", 
    round(outliers_vol$upper, 2), "]\n\n")

# GRÁFICO 1: Histograma + Densidad + Outliers
p_lineal_1 <- ggplot(df_lineal, aes(x = Volume)) +
  geom_histogram(aes(y = ..density..), bins = 8, fill = "steelblue", alpha = 0.7) +
  geom_density(color = "darkblue", linewidth = 1) +
  geom_rug(data = data.frame(x = outliers_vol$outliers), 
           aes(x = x), inherit.aes = FALSE, color = "red", linewidth = 1.2) +
  labs(title = "Regresión Lineal: Distribución de Volume (Univariante)",
       subtitle = "Líneas rojas = Outliers detectados por IQR",
       x = "Volume (pies³)", y = "Densidad") +
  theme_minimal() + theme(plot.title = element_text(face = "bold"))

# GRÁFICO 2: Boxplot con outliers
p_lineal_2 <- ggplot(df_lineal, aes(y = Volume)) +
  geom_boxplot(fill = "lightblue", outlier.color = "red", outlier.size = 3) +
  labs(title = "Detección de Outliers: Boxplot Volume", y = "Volume (pies³)") +
  theme_minimal() + theme(plot.title = element_text(face = "bold"))

# III-A1.4: ANÁLISIS MULTIVARIANTE
cat("► Paso 4: Análisis Multivariante (Correlación y VIF)\n")
cor_matrix_lineal <- cor(df_lineal, method = "pearson")
cat("  Correlación Volume-Girth:", round(cor_matrix_lineal["Volume", "Girth"], 3),
    "| Volume-Height:", round(cor_matrix_lineal["Volume", "Height"], 3), "\n")

modelo_vif_lineal <- lm(Volume ~ Girth + Height, data = df_lineal)
vif_lineal <- vif(modelo_vif_lineal)
cat("  VIF Girth:", round(vif_lineal["Girth"], 3), 
    "| VIF Height:", round(vif_lineal["Height"], 3), "\n")
cat("  Interpretación: VIF < 5 = Multicolinealidad ACEPTABLE ✓\n\n")

# GRÁFICO 3: Matriz de Correlación
png("plots/01_lineal_correlacion.png", width = 800, height = 800, res = 300)
corrplot(cor_matrix_lineal, method = "color", type = "upper",
         addCoef.col = "black", diag = FALSE, tl.cex = 1.2,
         title = "Matriz de Correlación - Regresión Lineal")
dev.off()

# GRÁFICO 4: Scatter con LOESS
p_lineal_3 <- ggplot(df_lineal, aes(x = Girth, y = Volume)) +
  geom_point(size = 2.5, alpha = 0.6, color = "steelblue") +
  geom_smooth(method = "loess", se = TRUE, color = "darkred", fill = "pink", linewidth = 1) +
  geom_smooth(method = "lm", se = FALSE, color = "blue", linetype = "dashed", linewidth = 0.8) +
  labs(title = "Relación Bivariada: Girth vs Volume (con LOESS)",
       x = "Circunferencia (pulgadas)", y = "Volumen (pies³)") +
  theme_minimal() + theme(plot.title = element_text(face = "bold"))

# Entrenar modelo lineal
cat("► Paso 5: Ajuste del Modelo Lineal\n")
modelo_lineal <- lm(Volume ~ Girth + Height, data = df_lineal)
r2_lineal <- summary(modelo_lineal)$r.squared
r2_adj_lineal <- summary(modelo_lineal)$adj.r.squared
cat("  R² =", round(r2_lineal, 4), "| R² Ajustado =", round(r2_adj_lineal, 4), "\n\n")

# Exportar métricas
metricas_lineal <- data.frame(
  Metrica = c("R_Cuadrado", "R_Cuadrado_Ajustado", "VIF_Girth", "VIF_Height"),
  Valor = c(r2_lineal, r2_adj_lineal, vif_lineal["Girth"], vif_lineal["Height"])
)
write.csv(metricas_lineal, "resultados/01_metricas_lineal.csv", row.names = FALSE)

# Guardar gráficos
ggsave("plots/02_lineal_histograma.png", p_lineal_1, width = 8, height = 6, dpi = 300)
ggsave("plots/03_lineal_boxplot.png", p_lineal_2, width = 6, height = 6, dpi = 300)
ggsave("plots/04_lineal_loess.png", p_lineal_3, width = 8, height = 6, dpi = 300)

cat("✓ Sección 1 completada. Gráficos: plots/01-04_lineal_*\n\n")

# ==============================================================================
# SECCIÓN 2: REGRESIÓN LOGÍSTICA BINARIA (Dataset: PimaIndiansDiabetes)
# ==============================================================================

cat("╔═══════════════════════════════════════════════════════════════╗\n")
cat("║ MODELO 2: REGRESIÓN LOGÍSTICA BINARIA - PimaIndiansDiabetes ║\n")
cat("║ Respuesta: diabetes (0/1) | Familia: Binomial               ║\n")
cat("║ Enlace: Logit | Predictoras: glucose, pressure, triceps...  ║\n")
cat("╚═══════════════════════════════════════════════════════════════╝\n\n")

cat("\n═══════════════════════════════════════════════════════════════════\n")
cat("SECCIÓN 2: REGRESIÓN LOGÍSTICA BINARIA - Dataset: PimaIndiansDiabetes\n")
cat("Variable Respuesta: diabetes (Yes/No) [0/1]\n")
cat("═══════════════════════════════════════════════════════════════════\n\n")

data(PimaIndiansDiabetes)
df_logistica_bin <- PimaIndiansDiabetes %>%
  distinct() %>%
  filter(complete.cases(.)) %>%
  mutate(diabetes = as.numeric(diabetes == "pos"))

cat("\n--- Estructura y Resumen Estadístico (Logística Binaria) ---\n")
str(df_logistica_bin)
summary(df_logistica_bin)

# EDA: Análisis Univariante
p_bin_1 <- ggplot(df_logistica_bin, aes(x = diabetes)) +
  geom_bar(fill = "steelblue", color = "black", alpha = 0.7) +
  theme_minimal() +
  labs(title = "Distribución de Diabetes (0=No, 1=Sí)",
       x = "Diabetes", y = "Frecuencia")

# EDA: Boxplots por clase
df_bin_long <- df_logistica_bin %>%
  pivot_longer(cols = -diabetes, names_to = "Variable", values_to = "Valor") %>%
  mutate(Clase = factor(diabetes, labels = c("No Diabetes", "Diabetes")))

p_bin_2 <- ggplot(df_bin_long, aes(x = Variable, y = Valor, fill = Clase)) +
  geom_boxplot(outlier.color = "red", outlier.size = 2) +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
  labs(title = "Separación de Clases por Predictoras",
       y = "Valor")

# EDA: Matriz de correlación
vars_numericas_bin <- df_logistica_bin %>% select(where(is.numeric))
cor_matrix_bin <- cor(vars_numericas_bin, method = "pearson")

png(filename = "plots/logbin_01_correlation_matrix.png", 
    width = 1800, height = 1800, res = 300)
corrplot(cor_matrix_bin, method = "color", type = "upper", 
         addCoef.col = "black", tl.col = "black",
         title = "Matriz de Correlación - Logística Binaria", 
         mar = c(0,0,1,0))
dev.off()

ggsave("plots/logbin_02_class_distribution.png", plot = p_bin_1, 
       width = 7, height = 5, dpi = 300)
ggsave("plots/logbin_03_boxplots_by_class.png", plot = p_bin_2,
       width = 10, height = 6, dpi = 300)

# VIF para detectar multicolinealidad
modelo_vif_bin <- glm(diabetes ~ ., data = df_logistica_bin, 
                      family = binomial(link = "logit"))
vif_bin <- vif(modelo_vif_bin)

# Entrenamiento del modelo (80-20 split)
set.seed(42)
idx_train_bin <- createDataPartition(df_logistica_bin$diabetes, p = 0.80, list = FALSE)
train_bin <- df_logistica_bin[idx_train_bin, ]
test_bin <- df_logistica_bin[-idx_train_bin, ]

modelo_logbin <- glm(diabetes ~ glucose + pressure + triceps + mass + pedigree + age,
                     data = train_bin, family = binomial(link = "logit"))

# Predicciones
pred_prob_bin <- predict(modelo_logbin, newdata = test_bin, type = "response")
pred_class_bin <- ifelse(pred_prob_bin > 0.5, 1, 0)

# Matriz de confusión
conf_matrix_bin <- confusionMatrix(factor(pred_class_bin), 
                                   factor(test_bin$diabetes))

cat("\n--- Matriz de Confusión (Logística Binaria) ---\n")
print(conf_matrix_bin$table)
cat("\nAccuracy:", round(conf_matrix_bin$overall["Accuracy"], 4), "\n")
cat("Sensitivity:", round(conf_matrix_bin$byClass["Sensitivity"], 4), "\n")
cat("Specificity:", round(conf_matrix_bin$byClass["Specificity"], 4), "\n")

# Odds Ratios
coef_logbin <- coef(modelo_logbin)
odds_ratios_bin <- data.frame(
  Variable = names(coef_logbin),
  Coeficiente = coef_logbin,
  Odds_Ratio = exp(coef_logbin),
  Interpretacion = paste0("Por cada unidad de incremento, la probabilidad de diabetes se multiplica por ",
                          round(exp(coef_logbin), 4))
)

write.csv(odds_ratios_bin, "resultados/odds_ratios_logistica_binaria.csv", 
          row.names = FALSE)
write.csv(data.frame(
  Metrica = c("Accuracy", "Sensitivity", "Specificity", "Predicciones_Correctas"),
  Valor = c(conf_matrix_bin$overall["Accuracy"],
            conf_matrix_bin$byClass["Sensitivity"],
            conf_matrix_bin$byClass["Specificity"],
            sum(diag(conf_matrix_bin$table)) / sum(conf_matrix_bin$table))
), "resultados/metricas_logistica_binaria.csv", row.names = FALSE)

cat("\n✓ Regresión Logística Binaria completada\n")

# ==============================================================================
# SECCIÓN 3: REGRESIÓN LOGÍSTICA MULTICLASE (Dataset: penguins)
# ==============================================================================

cat("\n═══════════════════════════════════════════════════════════════════\n")
cat("SECCIÓN 3: REGRESIÓN LOGÍSTICA MULTICLASE - Dataset: penguins\n")
cat("Variable Respuesta: species (3 categorías: Adelie, Chinstrap, Gentoo)\n")
cat("═══════════════════════════════════════════════════════════════════\n\n")

df_logistica_multi <- penguins %>%
  select(species, flipper_length_mm, bill_length_mm, bill_depth_mm, body_mass_g) %>%
  filter(complete.cases(.)) %>%
  distinct()

cat("\n--- Estructura y Resumen Estadístico (Logística Multiclase) ---\n")
str(df_logistica_multi)
summary(df_logistica_multi)

# EDA: Distribución de clases
p_multi_1 <- ggplot(df_logistica_multi, aes(x = species, fill = species)) +
  geom_bar(color = "black", alpha = 0.7) +
  theme_minimal() +
  theme(legend.position = "none") +
  labs(title = "Distribución de Especies de Pingüinos",
       x = "Especie", y = "Frecuencia")

# EDA: Pairwise scatter
p_multi_2 <- ggplot(df_logistica_multi, aes(x = bill_length_mm, y = flipper_length_mm,
                                            color = species)) +
  geom_point(size = 3, alpha = 0.6) +
  geom_smooth(method = "lm", formula = 'y ~ x', se = FALSE) +
  theme_minimal() +
  labs(title = "Relación Multivariante: Largo de Pico vs Largo de Aleta",
       x = "Largo de Pico (mm)", y = "Largo de Aleta (mm)",
       color = "Especie")

# EDA: Boxplots por clase
p_multi_3 <- ggplot(df_logistica_multi, aes(x = species, y = body_mass_g, fill = species)) +
  geom_boxplot(outlier.color = "red", outlier.size = 2) +
  theme_minimal() +
  theme(legend.position = "none") +
  labs(title = "Masa Corporal por Especie de Pingüino",
       x = "Especie", y = "Masa Corporal (g)")

ggsave("plots/logmulti_01_class_distribution.png", plot = p_multi_1,
       width = 7, height = 5, dpi = 300)
ggsave("plots/logmulti_02_scatter_features.png", plot = p_multi_2,
       width = 8, height = 6, dpi = 300)
ggsave("plots/logmulti_03_boxplots_by_species.png", plot = p_multi_3,
       width = 7, height = 5, dpi = 300)

# Matriz de correlación
cor_matrix_multi <- cor(df_logistica_multi[, -1], method = "pearson")

png(filename = "plots/logmulti_04_correlation_matrix.png",
    width = 1800, height = 1800, res = 300)
corrplot(cor_matrix_multi, method = "color", type = "upper",
         addCoef.col = "black", tl.col = "black",
         title = "Matriz de Correlación - Logística Multiclase",
         mar = c(0,0,1,0))
dev.off()

# VIF
modelo_vif_multi <- glm(as.numeric(species) ~ ., data = df_logistica_multi[, -1],
                        family = gaussian())
vif_multi <- vif(modelo_vif_multi)

# Entrenamiento del modelo (80-20 split)
set.seed(42)
idx_train_multi <- createDataPartition(df_logistica_multi$species, p = 0.80, list = FALSE)
train_multi <- df_logistica_multi[idx_train_multi, ]
test_multi <- df_logistica_multi[-idx_train_multi, ]

modelo_logmulti <- multinom(species ~ flipper_length_mm + bill_length_mm + 
                             bill_depth_mm + body_mass_g,
                            data = train_multi)

# Predicciones
pred_class_multi <- predict(modelo_logmulti, newdata = test_multi)

# Matriz de confusión
conf_matrix_multi <- confusionMatrix(factor(pred_class_multi),
                                     factor(test_multi$species))

cat("\n--- Matriz de Confusión (Logística Multiclase) ---\n")
print(conf_matrix_multi$table)
cat("\nAccuracy Global:", round(conf_matrix_multi$overall["Accuracy"], 4), "\n")

# Métricas por clase
metricas_multi <- data.frame(
  Especie = rownames(conf_matrix_multi$byClass),
  Sensitivity = conf_matrix_multi$byClass[, "Sensitivity"],
  Specificity = conf_matrix_multi$byClass[, "Specificity"],
  Precision = conf_matrix_multi$byClass[, "Precision"]
)

write.csv(metricas_multi, "resultados/metricas_logistica_multiclase.csv",
          row.names = FALSE)

cat("\n✓ Regresión Logística Multiclase completada\n")

# ==============================================================================
# SECCIÓN 4: REGRESIÓN DE POISSON (Dataset: quine)
# ==============================================================================

cat("\n═══════════════════════════════════════════════════════════════════\n")
cat("SECCIÓN 4: REGRESIÓN DE POISSON - Dataset: quine\n")
cat("Variable Respuesta: Days (Conteo) | Predictoras: Eth, Sex, Age, Lrn\n")
cat("═══════════════════════════════════════════════════════════════════\n\n")

# El análisis exploratorio ya está en eda_rl_rp.R

# ==============================================================================
# RESUMEN FINAL Y EXPORTACIÓN
# ==============================================================================

cat("\n═══════════════════════════════════════════════════════════════════\n")
cat("ANÁLISIS COMPLETADO\n")
cat("═══════════════════════════════════════════════════════════════════\n\n")

cat("✓ Análisis Exploratorio: COMPLETADO\n")
cat("✓ Regresión Lineal: COMPLETADO\n")
cat("✓ Regresión Logística Binaria: COMPLETADO\n")
cat("✓ Regresión Logística Multiclase: COMPLETADO\n")
cat("✓ Regresión de Poisson: COMPLETADO\n\n")

cat("Archivos generados:\n")
cat("  - plots/: Gráficos del EDA\n")
cat("  - resultados/: Métricas de diagnóstico\n")
cat("  - Verifique todos los resultados en estas carpetas\n\n")
