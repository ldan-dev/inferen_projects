library(MASS); library(dplyr); library(ggplot2); library(car); library(corrplot)
library(tidyr); library(caret); library(palmerpenguins)
library(mlbench); library(nnet); library(gridExtra)

if (file.exists("functions/utils.R")) {
  base_dir <- ""
} else if (file.exists("02_practica/functions/utils.R")) {
  base_dir <- "02_practica/"
} else {
  stop("No se encuentra la carpeta 'functions'. Asegúrate de que el 'Working Directory' sea la carpeta del proyecto.")
}

dir.create(paste0(base_dir, "plots"), showWarnings = FALSE)
dir.create(paste0(base_dir, "resultados"), showWarnings = FALSE)
set.seed(42)

source(paste0(base_dir, "functions/optimization.R"))
source(paste0(base_dir, "functions/training.R"))
source(paste0(base_dir, "functions/utils.R"))
source(paste0(base_dir, "functions/eda_rl_rp.R"))

cat("  PRACTICA #2: MODELOS LINEALES GENERALIZADOS\n")

eda_exhaustivo <- function(datos, nombre_dataset, var_respuesta) {
  cat(sprintf("\n>>> %s\n", nombre_dataset))
  cat(sprintf("  Variable respuesta: %s\n\n", var_respuesta))

  datos_limpio <- datos %>% distinct() %>% na.omit()
  cat(sprintf("  n = %d | Variables: %d\n", nrow(datos_limpio), ncol(datos_limpio)))
  cat(sprintf("  Duplicados removidos: %d\n\n", nrow(datos) - nrow(datos_limpio)))

  cat("  [Analisis Univariante]\n")
  vars_num <- datos_limpio %>% select(where(is.numeric)) %>% colnames()
  for (var in vars_num[1:min(5, length(vars_num))]) {
    x <- datos_limpio[[var]]
    n_val <- length(x)
    m <- mean(x)
    s <- sd(x)
    skew <- ifelse(s > 0, sum((x - m)^3) / (n_val * s^3), 0)
    kurt <- ifelse(s > 0, sum((x - m)^4) / (n_val * s^4) - 3, 0)
    cat(sprintf("    %s: Media=%.2f | Mediana=%.2f | DE=%.2f | Asimetria=%.2f | Curtosis=%.2f\n",
                var, m, median(x), s, skew, kurt))
  }

  cat("  [Outliers IQR]\n")
  outlier_count <- 0
  for (var in vars_num) {
    x <- datos_limpio[[var]]
    Q1 <- quantile(x, 0.25); Q3 <- quantile(x, 0.75); IQR_val <- Q3 - Q1
    outliers <- sum(x < Q1 - 1.5*IQR_val | x > Q3 + 1.5*IQR_val)
    outlier_count <- outlier_count + outliers
  }
  cat(sprintf("    Total outliers: %d\n\n", outlier_count))

  cat("  [Analisis Multivariante]\n")
  numeric_vars <- datos_limpio %>% select(where(is.numeric))
  if (ncol(numeric_vars) > 1) {
    cor_mat <- cor(numeric_vars)
    cat(sprintf("    Correlacion maxima: r = %.3f\n\n", max(cor_mat[upper.tri(cor_mat)])))
  }

  return(datos_limpio)
}

# ======================================================================
# MODELO 1: REGRESION LINEAL (trees)
# ======================================================================

cat("------------------------------------------\n")
cat("  MODELO 1: REGRESION LINEAL\n")
cat("  trees | Gaussiana | Enlace: Identidad\n")
cat("------------------------------------------\n")

df_lineal <- eda_exhaustivo(trees, "Dataset: trees (Regresion Lineal)", "Volume")

p1 <- ggplot(df_lineal, aes(x = Volume)) +
  geom_histogram(aes(y = after_stat(density)), bins = 8, fill = "steelblue", alpha = 0.7) +
  geom_density(color = "darkblue", linewidth = 1) +
  labs(title = "Distribucion de Volume", x = "Volume (pies)") +
  theme_minimal() + theme(plot.title = element_text(face = "bold"))

p2 <- ggplot(df_lineal, aes(x = Girth, y = Volume)) +
  geom_point(size = 3, alpha = 0.6, color = "steelblue") +
  geom_smooth(method = "loess", se = TRUE, color = "red", fill = "pink") +
  geom_smooth(method = "lm", se = FALSE, color = "blue", linetype = "dashed") +
  labs(title = "Relacion Bivariada: Girth vs Volume (con LOESS)",
       x = "Circunferencia (in)", y = "Volumen (ft)") +
  theme_minimal() + theme(plot.title = element_text(face = "bold"))

write.csv(df_lineal, paste0(base_dir, "resultados/00_df_lineal_limpio.csv"), row.names = FALSE)

png(paste0(base_dir, "plots/01_lineal_histograma.png"), width = 800, height = 600, res = 300)
print(p1)
dev.off()
print(p1)

png(paste0(base_dir, "plots/02_lineal_loess.png"), width = 800, height = 600, res = 300)
print(p2)
dev.off()
print(p2)

cor_lineal <- cor(df_lineal)
corrplot(cor_lineal, method = "color", addCoef.col = "black", diag = FALSE,
         tl.cex = 0.8, number.cex = 0.8, tl.col = "black", tl.srt = 45)
png(paste0(base_dir, "plots/03_lineal_correlacion.png"), width = 1800, height = 1800, res = 300)
corrplot(cor_lineal, method = "color", addCoef.col = "black", diag = FALSE,
         tl.cex = 0.8, number.cex = 0.8, tl.col = "black", tl.srt = 45)
dev.off()

modelo_lineal <- lm(Volume ~ Girth + Height, data = df_lineal)
r2_adj <- summary(modelo_lineal)$adj.r.squared
vif_lineal <- vif(modelo_lineal)

metricas_1 <- data.frame(
  Metrica = c("R2_Ajustado", "VIF_Girth", "VIF_Height"),
  Valor = c(r2_adj, vif_lineal[1], vif_lineal[2])
)
write.csv(metricas_1, paste0(base_dir, "resultados/01_metricas_lineal.csv"), row.names = FALSE)

cat("\n  [Metricas]\n")
cat(sprintf("    %-25s %.4f\n", "R2 Ajustado", r2_adj))
cat(sprintf("    %-25s %.4f\n", "VIF (Girth)", vif_lineal[1]))
cat(sprintf("    %-25s %.4f\n\n", "VIF (Height)", vif_lineal[2]))

cat("  [Descenso de Gradiente Manual]\n")
X_lin <- cbind(Intercepto = 1, Girth = df_lineal$Girth, Height = df_lineal$Height)
Y_lin <- df_lineal$Volume
B_init <- c(0, 0, 0)
B_opt <- descenso_gradiente(X_lin, Y_lin, B_init, alpha = 0.0001,
                            tolerancia = 1e-4, max_iter = 50000,
                            funcion_enlace = enlace_identidad)
cat(sprintf("    Parametros LM:  %s\n", paste(round(coef(modelo_lineal), 4), collapse = ", ")))
cat(sprintf("    Parametros GD:  %s\n\n", paste(round(B_opt, 4), collapse = ", ")))

cat("  Listo.\n\n")


cat("------------------------------------------\n")
cat("  MODELO 2: REGRESION LOGISTICA BINARIA\n")
cat("  PimaIndiansDiabetes | Binomial | Logit\n")
cat("------------------------------------------\n")

data(PimaIndiansDiabetes, package = "mlbench")
df_bin <- PimaIndiansDiabetes %>% distinct() %>% na.omit() %>%
  mutate(diabetes = as.numeric(diabetes) - 1)

df_bin <- eda_exhaustivo(df_bin, "Dataset: PimaIndiansDiabetes (Logistica Binaria)", "diabetes")

write.csv(df_bin, paste0(base_dir, "resultados/00_df_binaria_limpio.csv"), row.names = FALSE)

p3 <- df_bin %>% pivot_longer(-diabetes, names_to = "Variable", values_to = "Valor") %>%
  ggplot(aes(x = Variable, y = Valor, fill = factor(diabetes))) +
  geom_boxplot(outlier.color = "red", outlier.size = 2, alpha = 0.7) +
  facet_wrap(~Variable, scales = "free") +
  labs(title = "Separacion de Clases por Predictoras",
       fill = "Diabetes (0=No, 1=Si)") +
  theme_minimal() + theme(plot.title = element_text(face = "bold"),
                          axis.text.x = element_blank())

p4 <- ggplot(df_bin, aes(x = factor(diabetes))) +
  geom_bar(fill = c("steelblue", "salmon"), alpha = 0.7, color = "black") +
  labs(title = "Distribucion de Clases", x = "Diabetes", y = "Frecuencia") +
  theme_minimal() + theme(plot.title = element_text(face = "bold"))

cor_bin <- cor(df_bin %>% select(-diabetes))
corrplot(cor_bin, method = "color", addCoef.col = "black", diag = FALSE,
         tl.cex = 0.8, number.cex = 0.8, tl.col = "black", tl.srt = 45)
png(paste0(base_dir, "plots/04_binaria_correlacion.png"), width = 1800, height = 1800, res = 300)
corrplot(cor_bin, method = "color", addCoef.col = "black", diag = FALSE,
         tl.cex = 0.8, number.cex = 0.8, tl.col = "black", tl.srt = 45)
dev.off()

ggsave(paste0(base_dir, "plots/05_binaria_boxplots.png"), p3, width = 12, height = 8, dpi = 300)
print(p3)
ggsave(paste0(base_dir, "plots/06_binaria_distribucion.png"), p4, width = 6, height = 5, dpi = 300)
print(p4)

idx_train <- createDataPartition(df_bin$diabetes, p = 0.80, list = FALSE)
train_bin <- df_bin[idx_train, ]
test_bin <- df_bin[-idx_train, ]

modelo_bin <- glm(diabetes ~ glucose + pressure + triceps + mass + pedigree + age,
                  data = train_bin, family = binomial(link = "logit"))

pred_prob <- predict(modelo_bin, newdata = test_bin, type = "response")
pred_class <- ifelse(pred_prob > 0.5, 1, 0)
conf_bin <- confusionMatrix(factor(pred_class), factor(test_bin$diabetes), positive = "1")

or_bin <- data.frame(
  Variable = names(coef(modelo_bin)),
  Coef = coef(modelo_bin),
  OR = exp(coef(modelo_bin)),
  p_valor = summary(modelo_bin)$coef[, 4]
)
write.csv(or_bin, paste0(base_dir, "resultados/02_odds_ratios_binaria.csv"), row.names = FALSE)

metricas_2 <- data.frame(
  Metrica = c("Accuracy", "Sensitivity", "Specificity"),
  Valor = c(conf_bin$overall["Accuracy"], conf_bin$byClass["Sensitivity"],
            conf_bin$byClass["Specificity"])
)
write.csv(metricas_2, paste0(base_dir, "resultados/03_metricas_binaria.csv"), row.names = FALSE)

cat("\n  [Metricas]\n")
cat(sprintf("    %-15s %.4f\n", "Accuracy", conf_bin$overall["Accuracy"]))
cat(sprintf("    %-15s %.4f\n", "Sensitivity", conf_bin$byClass["Sensitivity"]))
cat(sprintf("    %-15s %.4f\n\n", "Specificity", conf_bin$byClass["Specificity"]))

cat("  Listo.\n\n")


cat("------------------------------------------\n")
cat("  MODELO 3: REGRESION LOGISTICA MULTICLASE\n")
cat("  penguins | Multinomial | Logit\n")
cat("  Clases: Adelie, Chinstrap, Gentoo\n")
cat("------------------------------------------\n")

df_multi <- penguins %>% select(species, flipper_length_mm, bill_length_mm,
                                bill_depth_mm, body_mass_g) %>%
  filter(complete.cases(.)) %>% distinct()

df_multi <- eda_exhaustivo(df_multi, "Dataset: penguins (Logistica Multiclase)", "species")

write.csv(df_multi, paste0(base_dir, "resultados/00_df_multi_limpio.csv"), row.names = FALSE)

p5 <- ggplot(df_multi, aes(x = species, fill = species)) +
  geom_bar(alpha = 0.7, color = "black") +
  labs(title = "Distribucion de Especies", x = "Especie", y = "Frecuencia") +
  theme_minimal() + theme(plot.title = element_text(face = "bold"), legend.position = "none")

p6 <- ggplot(df_multi, aes(x = bill_length_mm, y = flipper_length_mm, color = species)) +
  geom_point(size = 3, alpha = 0.6) +
  geom_smooth(method = "lm", se = FALSE) +
  labs(title = "Relacion Multivariante: Pico vs Aleta",
       x = "Largo de Pico (mm)", y = "Largo de Aleta (mm)", color = "Especie") +
  theme_minimal() + theme(plot.title = element_text(face = "bold"))

p7 <- ggplot(df_multi, aes(x = species, y = body_mass_g, fill = species)) +
  geom_boxplot(alpha = 0.7, outlier.color = "red") +
  labs(title = "Masa Corporal por Especie", x = "Especie", y = "Masa (g)") +
  theme_minimal() + theme(plot.title = element_text(face = "bold"), legend.position = "none")

cor_multi <- cor(df_multi[, -1])
corrplot(cor_multi, method = "color", addCoef.col = "black", diag = FALSE,
         tl.cex = 0.8, number.cex = 0.8, tl.col = "black", tl.srt = 45)
png(paste0(base_dir, "plots/07_multi_correlacion.png"), width = 1800, height = 1800, res = 300)
corrplot(cor_multi, method = "color", addCoef.col = "black", diag = FALSE,
         tl.cex = 0.8, number.cex = 0.8, tl.col = "black", tl.srt = 45)
dev.off()

ggsave(paste0(base_dir, "plots/08_multi_distribucion.png"), p5, width = 6, height = 5, dpi = 300)
print(p5)
ggsave(paste0(base_dir, "plots/09_multi_scatter.png"), p6, width = 8, height = 6, dpi = 300)
print(p6)
ggsave(paste0(base_dir, "plots/10_multi_boxplots.png"), p7, width = 6, height = 5, dpi = 300)
print(p7)

idx_train_m <- createDataPartition(df_multi$species, p = 0.80, list = FALSE)
train_multi <- df_multi[idx_train_m, ]
test_multi <- df_multi[-idx_train_m, ]

modelo_multi <- multinom(species ~ flipper_length_mm + bill_length_mm +
                         bill_depth_mm + body_mass_g, data = train_multi)

pred_multi <- predict(modelo_multi, newdata = test_multi)
conf_multi <- confusionMatrix(factor(pred_multi), factor(test_multi$species))

metricas_3 <- data.frame(
  Clase = rownames(conf_multi$byClass),
  Sensitivity = conf_multi$byClass[, 1],
  Specificity = conf_multi$byClass[, 2],
  Precision = conf_multi$byClass[, 5]
)
write.csv(metricas_3, paste0(base_dir, "resultados/04_metricas_multiclase.csv"), row.names = FALSE)

cat("\n  [Metricas por Clase]\n")
cat(sprintf("    %-20s %-12s %-12s %s\n", "Clase", "Sensitivity", "Specificity", "Precision"))
for (i in 1:nrow(metricas_3)) {
  cat(sprintf("    %-20s %-12.4f %-12.4f %.4f\n",
              metricas_3$Clase[i],
              metricas_3$Sensitivity[i],
              metricas_3$Specificity[i],
              metricas_3$Precision[i]))
}
cat("\n")

cat("  Listo.\n\n")


cat("------------------------------------------\n")
cat("  MODELO 4: REGRESION DE POISSON\n")
cat("  quine | Poisson | Enlace: Log\n")
cat("------------------------------------------\n")

df_poisson <- quine %>% distinct() %>% na.omit()

df_poisson <- eda_exhaustivo(df_poisson, "Dataset: quine (Regresion Poisson)", "Days")

write.csv(df_poisson, paste0(base_dir, "resultados/00_df_poisson_limpio.csv"), row.names = FALSE)

p8 <- ggplot(df_poisson, aes(x = Days)) +
  geom_histogram(bins = 20, fill = "steelblue", alpha = 0.7, color = "black") +
  geom_vline(aes(xintercept = mean(Days)), color = "red", linetype = "dashed", linewidth = 1) +
  geom_vline(aes(xintercept = var(Days)), color = "blue", linetype = "dashed", linewidth = 1) +
  labs(title = "Distribucion de Days (Conteos)",
       x = "Dias de Ausencia", y = "Frecuencia",
       subtitle = "Rojo = Media | Azul = Varianza") +
  theme_minimal() + theme(plot.title = element_text(face = "bold"))

p9 <- ggplot(df_poisson, aes(x = Age, y = Days, fill = Age)) +
  geom_boxplot(alpha = 0.7, outlier.color = "red") +
  labs(title = "Distribucion de Days por Edad", x = "Edad", y = "Dias") +
  theme_minimal() + theme(plot.title = element_text(face = "bold"), legend.position = "none")

ggsave(paste0(base_dir, "plots/11_poisson_histogram.png"), p8, width = 8, height = 6, dpi = 300)
print(p8)
ggsave(paste0(base_dir, "plots/12_poisson_boxplots.png"), p9, width = 8, height = 6, dpi = 300)
print(p9)

modelo_poisson <- glm(Days ~ Eth + Sex + Age + Lrn, data = df_poisson,
                      family = poisson(link = "log"))

deviance_poisson <- deviance(modelo_poisson)
df_poisson_model <- df.residual(modelo_poisson)
dispersion_stat <- deviance_poisson / df_poisson_model
media_days <- mean(df_poisson$Days)
var_days <- var(df_poisson$Days)

diag_poisson <- data.frame(
  Metrica = c("Media", "Varianza", "Ratio_Var_Media", "Deviance", "DF_Residual", "Dispersion_Stat"),
  Valor = c(media_days, var_days, var_days / media_days, deviance_poisson, df_poisson_model, dispersion_stat)
)
write.csv(diag_poisson, paste0(base_dir, "resultados/05_diagnostico_poisson.csv"), row.names = FALSE)

cat("\n  [Diagnostico de Sobredispersion]\n")
cat(sprintf("    %-25s %.2f\n", "Media", media_days))
cat(sprintf("    %-25s %.2f\n", "Varianza", var_days))
cat(sprintf("    %-25s %.2f\n", "Ratio Var/Media", var_days / media_days))
cat(sprintf("    %-25s %.2f\n", "Deviance", deviance_poisson))
cat(sprintf("    %-25s %.2f\n", "Dispersion Stat", dispersion_stat))
cat(sprintf("    %s\n\n", ifelse(var_days > media_days,
    "    ! Sobredispersion detectada",
    "    Sin sobredispersion")))

cat("  Listo.\n\n")


cat("------------------------------------------\n")
cat("  MODELOS ALTERNATIVOS\n")
cat("  faithful, Titanic, fgl, Insurance\n")
cat("------------------------------------------\n\n")

# 1. Alternativa Lineal: faithful
cat("  [Alternativa 1] faithful - Regresion Lineal\n")
df_faithful <- eda_exhaustivo(faithful, "Dataset Alternativo: faithful", "eruptions")
p10 <- ggplot(df_faithful, aes(x = waiting, y = eruptions)) +
  geom_point(color = "darkgreen", alpha = 0.6) +
  geom_smooth(method = "loess", color = "red") +
  geom_smooth(method = "lm", color = "blue", linetype = "dashed") +
  labs(title = "Alternativa Lineal: faithful (LOESS)") + theme_minimal()
ggsave(paste0(base_dir, "plots/13_faithful_loess.png"), p10, width = 6, height = 5)
print(p10)

mod_faithful <- lm(eruptions ~ waiting, data = df_faithful)
r2_faithful <- summary(mod_faithful)$r.squared
write.csv(data.frame(R2 = r2_faithful),
          paste0(base_dir, "resultados/06_faithful_metricas.csv"), row.names = FALSE)
cat(sprintf("    R2 = %.4f\n\n", r2_faithful))

# 2. Alternativa Binaria: Titanic
cat("  [Alternativa 2] Titanic - Regresion Logistica Binaria\n")
df_titanic <- as.data.frame(Titanic) %>% uncount(Freq) %>%
  mutate(Survived = ifelse(Survived == "Yes", 1, 0))
df_titanic_eda <- eda_exhaustivo(df_titanic, "Dataset Alternativo: Titanic", "Survived")
p11 <- ggplot(df_titanic, aes(x = Class, fill = factor(Survived))) +
  geom_bar(position = "fill") +
  labs(title = "Supervivencia por Clase (Titanic)", y = "Proporcion") + theme_minimal()
ggsave(paste0(base_dir, "plots/14_titanic_bar.png"), p11, width = 6, height = 5)
print(p11)

mod_titanic <- glm(Survived ~ Class + Sex + Age, data = df_titanic,
                   family = binomial(link = "logit"))
or_titanic <- data.frame(Var = names(coef(mod_titanic)), OR = exp(coef(mod_titanic)))
write.csv(or_titanic,
          paste0(base_dir, "resultados/07_titanic_OR.csv"), row.names = FALSE)
cat("    Odds Ratios:\n")
for (i in 1:nrow(or_titanic)) {
  cat(sprintf("      %-20s %.4f\n", or_titanic$Var[i], or_titanic$OR[i]))
}
cat("\n")

# 3. Alternativa Multiclase: fgl (MASS)
cat("  [Alternativa 3] fgl - Regresion Logistica Multiclase\n")
df_fgl <- eda_exhaustivo(fgl, "Dataset Alternativo: fgl", "type")
p12 <- ggplot(df_fgl, aes(x = type, y = RI, fill = type)) + geom_boxplot() + theme_minimal()
ggsave(paste0(base_dir, "plots/15_fgl_boxplot.png"), p12, width = 6, height = 5)
print(p12)

mod_fgl <- multinom(type ~ RI + Na + Mg + Al, data = df_fgl, trace = FALSE)
pred_fgl <- predict(mod_fgl, df_fgl)
acc_fgl <- sum(pred_fgl == df_fgl$type) / nrow(df_fgl)
write.csv(data.frame(Metrica = "Accuracy", Valor = acc_fgl),
          paste0(base_dir, "resultados/08_fgl_metricas.csv"), row.names = FALSE)
cat(sprintf("    Accuracy: %.4f\n\n", acc_fgl))

# 4. Alternativa Poisson: Insurance (MASS)
cat("  [Alternativa 4] Insurance - Regresion Poisson\n")
df_ins <- eda_exhaustivo(Insurance, "Dataset Alternativo: Insurance", "Claims")
p13 <- ggplot(df_ins, aes(x = Claims)) +
  geom_histogram(bins = 15, fill = "purple", alpha = 0.7) + theme_minimal()
p14 <- ggplot(df_ins, aes(x = Group, y = Claims, fill = Group)) + geom_boxplot() + theme_minimal()
ggsave(paste0(base_dir, "plots/16_insurance_hist.png"), p13, width = 6, height = 5)
print(p13)
ggsave(paste0(base_dir, "plots/17_insurance_box.png"), p14, width = 6, height = 5)
print(p14)

mod_ins <- glm(Claims ~ District + Group + Age + Holders, data = df_ins,
               family = poisson(link = "log"))
diag_ins <- deviance(mod_ins) / df.residual(mod_ins)
write.csv(data.frame(Metrica = "Dispersion_Stat", Valor = diag_ins),
          paste0(base_dir, "resultados/09_insurance_disp.csv"), row.names = FALSE)
cat(sprintf("    Dispersion Stat: %.4f\n\n", diag_ins))

cat("  Listo.\n\n")

# RESUMEN FINAL
cat("============================================\n")
cat("  PROYECTO COMPLETADO\n")
cat("============================================\n")
cat(sprintf("  Graficos: 17 PNG en %splots/\n", base_dir))
cat(sprintf("  Metricas: 13 CSV en %sresultados/\n", base_dir))
cat("  Modelos: Lineal, Binaria, Multiclase, Poisson + 4 alternativos\n")
cat("============================================\n")
