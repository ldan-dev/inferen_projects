¡Hola! Sí, aunque la foto a la pantalla tiene un poco de reflejo, alcanzo a leer el texto con claridad.

Es una tabla de Excel con una rúbrica de evaluación para un proyecto en R (aparentemente sobre Modelos Lineales Generalizados o Machine Learning).

Aquí tienes la transcripción de las columnas principales (A, B, C y la primera de equipos) para que no tengas que copiarla a mano:

### Rúbrica del Proyecto

| Dimensión / Componente | Requerimiento Técnico y Actividad Obligatoria | Resultado Esperado | Eq. 1 |
| --- | --- | --- | --- |
| **Arquitectura del Proyecto** | **R Project Modular:** Carpeta raíz `Practica_GLM/` con archivo directriz `main.R` y subcarpetas `data/`, `functions/`, `plots/` y `resultados/` PDF | Proyecto ejecutable y limpio, sin scripts sueltos ni dependencias de rutas absolutas. PDF | SI |
| **Claridad del Código** | **Desacoplamiento funcional:** Scripts independientes dentro de `functions/`: `optimization.R` (gradiente), `training.R`, y `utils.R` PDF+ 1 | Funciones atómicas, parametrizadas y debidamente documentadas con comentarios técnicos. PDF | SI |
| **Análisis EDA (Univariante)** | **Auditoría de Datos:** Ajuste de tipos de variables, limpieza de duplicados/nulos y evaluación de momentos de distribución. PDF+ 1 | Identificación visual (histogramas/densidad) del sesgo y naturaleza de la variable de respuesta. PDF+ 1 |  |
| **Análisis EDA (Tratamiento)** | **Filtrado y Outliers:** Aplicación matemática del criterio de Z-Score o Rango Intercuartílico (IQR) para mitigar valores atípicos. PDF | Justificación analítica y gráfica en plots/ sobre la conservación o eliminación de extremos. PDF+ 2 |  |
| **Análisis EDA (Multivariante)** | **Selección de Predictoras:** Evaluación de multicolinealidad mediante correlación (Pearson/Spearman) y cálculo del VIF. PDF | Matriz de correlación guardada; selección óptima de variables para evitar inflación de varianza. PDF |  |
| **Módulo de Optimización** | **Descenso del Gradiente Manual:** Programación explícita del algoritmo de optimización para la estimación de parámetros ($\beta$). PDF+ 1 | Código matemáticamente consistente; convergencia del modelo verificada sin usar funciones nativas de R. PDF |  |
| **Regresión Lineal (Gaussiana)** | **Ajuste Continuo:** Modelado en dataset `trees` o `faithful` utilizando función de enlace Identidad. PDF+ 4 | Entrega de R2 Ajustado y gráficas de diagnóstico de residuos en la carpeta resultados/. PDF+ 1 |  |
| **Regresión Logística Binaria** | **Modelo Bernoulli:** Clasificación dicotómica en dataset `Titanic` o `PimaIndiansDiabetes` con enlace Logit. PDF+ 3 | Matriz de confusión y cálculo del Accuracy final guardado en la subcarpeta correspondiente. PDF+ 1 |  |
| **Regresión Logística Multi** | **Modelo Multinomial:** Clasificación multiclase en dataset `penguins` o `fgl` mediante ecuaciones de log-odds. PDF+ 1 | Matriz de confusión y métrica de rendimiento global estructurada para más de dos categorías. PDF |  |

---

> **Nota:** He mantenido la ortografía y el formato original lo más fielmente posible, incluyendo el símbolo $\beta$ en el módulo de optimización. Las columnas de los equipos 2 al 6 están en blanco en la imagen.


------

¡Hola Regina! Revisando tu documento a detalle y comparándolo con la rúbrica de Excel, te puedo confirmar que **sí cumplen con la gran mayoría de los requisitos solicitados**. De hecho, el proyecto se ve sumamente estructurado y profesional.

Aquí tienes el desglose exacto de cómo la información de tu PDF satisface cada punto de la rúbrica, además de un par de detalles menores para que los revisen antes de entregar:

### 1. Arquitectura del Proyecto y Claridad del Código

* **R Project Modular:** Cumplido. Tienen un archivo orquestador central `main.R` y las subcarpetas requeridas: `data/` , `functions/` , `plots/` y `resultados/`.


* *Nota pequeña:* La rúbrica pide que la carpeta raíz se llame `Practica_GLM/`. En tu PDF mencionas que la raíz principal es `02_practica/` , aunque también tienes una carpeta espejo llamada `Practica_GLM/` con una versión alternativa. Solo asegúrate de entregar la carpeta con el nombre exacto que pide el profesor.




* **Desacoplamiento Funcional:** Cumplido a la perfección. La carpeta `functions/` contiene exactamente los scripts independientes solicitados: `optimization.R` , `training.R` y `utils.R`. Además, el código está diseñado de forma modular.



---

### 2. Análisis Exploratorio de Datos (EDA)

* **Univariante (Auditoría):** Cumplido. Tu función `cargar_y_limpiar()` se encarga de eliminar duplicados, manejar los valores nulos (NAs) e imputar datos. Además, generan histogramas de densidad para identificar la distribución de las variables.


* **Tratamiento (Outliers):** Cumplido. Especificas explícitamente el uso de boxplots con detección de valores atípicos mediante el método de Rango Intercuartílico (IQR).


* **Multivariante:** Cumplido. Evalúan la multicolinealidad calculando el Factor de Inflación de Varianza (VIF) y generan matrices de correlación utilizando la librería `corrplot` , las cuales guardan como gráficos PNG (ej. `03_lineal_correlacion.png`).



---

### 3. Modelado y Optimización

* **Módulo de Optimización:** Cumplido. Cuentan con la función `descenso_gradiente()` que implementa manualmente el algoritmo sin usar funciones nativas. Documentas que iteran en dirección opuesta al gradiente e incluyen criterios de convergencia por tolerancia y un límite de iteraciones.


* **Regresión Lineal (Gaussiana):** Cumplido casi en su totalidad. Utilizan el dataset `trees` (con `faithful` como alternativa) y la función de enlace identidad donde $g(\mu)=\mu$. Calculan el $R^{2}$ ajustado.


* *Nota pequeña:* La rúbrica pide "gráficas de diagnóstico de residuos" guardadas en la carpeta de resultados. El PDF menciona gráficos LOESS y de correlación, pero no especifica textualmente los "residuos". Si los tienen, ¡perfecto! Si no, valdría la pena agregarlos a `plots/` o `resultados/`.




* **Regresión Logística Binaria:** Cumplido. Usan el dataset `PimaIndiansDiabetes` (y `Titanic` de alternativa) con enlace logit donde $g(\mu)=log(\mu/(1-\mu))$. Validan el modelo con Matriz de confusión, Accuracy, Sensitivity y Specificity. Exportan las métricas al archivo `03_metricas_binaria.csv`.


* **Regresión Logística Multi:** Cumplido. Implementado sobre el dataset `penguins` (con `fgl` de alternativa). Utilizan clasificación multiclase y reportan una matriz de confusión $3\times3$ junto con el Accuracy global y métricas por clase.



En resumen, analítica y técnicamente el proyecto cubre todos los algoritmos, validaciones matemáticas y datasets que exige la rúbrica. ¡Excelente trabajo estructurando todo el pipeline estadístico!


---------


# PRÁCTICA #2: MODELOS LINEALES GENERALIZADOS (GLM)





## DESCRIPCIÓN GENERAL

Este proyecto implementa un pipeline completo de **Modelos Lineales Generalizados (GLM)** en R, desarrollado como parte del curso de Inferencia y Modelado Probabilista. El proyecto abarca 4 modelos principales más 4 modelos alternativos, con Análisis Exploratorio de Datos (EDA) exhaustivo, validación de supuestos, inferencia estadística y exportación de resultados.

---

## ESTRUCTURA DEL DIRECTORIO

```
02_practica/
├── info.md                         ← Este archivo
├── main.R                          ← Orquestación principal (pipeline completo)
├── main_antiguo.R                  ← Versión anterior (código legacy)
├── verificar.R                     ← Script de verificación de integridad
├── README.md                       ← Resumen ejecutivo
├── DOCUMENTACION.md                ← Documentación técnica detallada
├── CHECKLIST_ENTREGA.txt           ← Checklist de cumplimiento de requisitos
├── ANALISIS_CAMBIOS.md             ← Análisis de cambios realizados
├── RESUMEN_CORRECCIONES.md         ← Resumen de correcciones aplicadas
├── IyM_Practica_02 (1).pdf         ← PDF con las instrucciones originales
│
├── functions/                      ← Módulos de funciones R
│   ├── optimization.R              ← Descenso de gradiente + funciones de enlace
│   ├── training.R                  ← Entrenamiento de modelos GLM
│   ├── utils.R                     ← Utilidades, limpieza e inferencia
│   └── eda_rl_rp.R                 ← Análisis exploratorio (lineal + poisson)
│
├── plots/                          ← Gráficos generados (PNG)
│   ├── 01_lineal_histograma.png    ─ 17+ archivos de gráficos de diagnóstico
│   ├── 02_lineal_loess.png
│   └── ...
│
├── resultados/                     ← Métricas exportadas (CSV)
│   ├── 00_df_lineal_limpio.csv     ─ Datos limpios de cada modelo
│   ├── 01_metricas_lineal.csv      ─ Métricas de regresión lineal
│   ├── 02_odds_ratios_binaria.csv  ─ Odds Ratios logística binaria
│   ├── 03_metricas_binaria.csv     ─ Métricas logística binaria
│   ├── 04_metricas_multiclase.csv  ─ Métricas logística multiclase
│   ├── 05_diagnostico_poisson.csv  ─ Diagnóstico de sobredispersión
│   ├── 06_faithful_metricas.csv    ─ Métricas modelo alternativo
│   ├── 07_titanic_OR.csv           ─ Odds Ratios Titanic
│   ├── 08_fgl_metricas.csv         ─ Métricas fgl
│   └── 09_insurance_disp.csv       ─ Dispersión Insurance
│
├── data/                           ← Datos (cargados dinámicamente desde librerías R)
│   └── data.md
│
└── Practica_GLM/                   ← Carpeta espejo con versión alternativa del proyecto
    ├── main.R
    ├── functions/
    ├── plots/
    └── resultados/
```

---

## ARCHIVOS PRINCIPALES

### 1. `main.R` - Orquestación Principal (435 líneas)

Archivo central que ejecuta todo el pipeline. Contiene:

- **Función `eda_exhaustivo()`**: Realiza análisis exploratorio completo automático para cualquier dataset.
- **Sección 1: Regresión Lineal** (trees): Modela el volumen de árboles (`Volume`) en función de su circunferencia (`Girth`) y altura (`Height`).
- **Sección 2: Regresión Logística Binaria** (PimaIndiansDiabetes): Predice diabetes (0/1) usando 6 predictores médicos.
- **Sección 3: Regresión Logística Multiclase** (penguins): Clasifica 3 especies de pingüinos (Adelie, Chinstrap, Gentoo).
- **Sección 4: Regresión de Poisson** (quine): Modela días de ausencia escolar como conteo.
- **4 Modelos Alternativos**: faithful (lineal), Titanic (binaria), fgl (multiclase), Insurance (Poisson).

### 2. `functions/optimization.R` - Optimización (177 líneas, 7 funciones)

**Funciones de enlace (link functions):**
- `enlace_identidad(X, B)`: g(µ) = µ, para regresión lineal. Retorna η = X·B.
- `enlace_logit(X, B)`: g(µ) = log(µ/(1-µ)), para logística. Retorna probabilidades [0,1].
- `enlace_log(X, B)`: g(µ) = log(µ), para Poisson. Retorna tasas positivas.

**Funciones de optimización:**
- `gradiente(X, Y, P)`: Calcula el gradiente del error MSE.
- `validar(X, Y, b)`: Valida dimensiones y tipos de datos antes de optimizar.
- `descenso_gradiente(X, Y, b, alpha, tolerancia, max_iter, funcion_enlace)`: Implementación manual del algoritmo de descenso de gradiente con criterio de convergencia y reporte.
- `predecir_glm(X_new, B_optimo, tipo_enlace)`: Realiza predicciones con parámetros optimizados para cualquier tipo de enlace.

### 3. `functions/training.R` - Entrenamiento (94 líneas, 5 funciones)

- `entrenar_lineal(datos, formula)`: Ajusta OLS con `lm()`.
- `entrenar_logistica_binaria(datos, formula)`: Ajusta GLM binomial con enlace logit.
- `entrenar_logistica_multiclase(datos, formula)`: Ajusta multinomial con `nnet::multinom()`.
- `entrenar_poisson(datos, formula)`: Ajusta GLM Poisson con enlace log.
- `entrenar(tipo_modelo, datos, formula)`: Dispatcher genérico que selecciona la función según el tipo.

### 4. `functions/utils.R` - Utilidades e Inferencia (230 líneas, 7 funciones)

- `cargar_y_limpiar(datos, manejo_nas)`: Elimina duplicados, columnas con >60% NAs, imputa o elimina NAs.
- `calcular_odds_ratio(modelo)`: Calcula OR, IC 95%, z-valor, p-valor para modelos logísticos.
- `diagnosticar_multicolinealidad(modelo)`: Calcula VIF con clasificación (Aceptable/Moderado/Alto).
- `diagnosticar_sobredispersion(modelo)`: Diagnóstico para Poisson (media, varianza, Chi², dispersión).
- `calcular_r2_ajustado(modelo)`: Calcula R², R² ajustado, F, p-valor, AIC, BIC.
- `tabla_inferencia(modelo, tipo_modelo)`: Genera tabla de coeficientes con significancia.
- `exportar_resultados(nombre_modelo, tabla, carpeta)`: Exporta a CSV.

### 5. `functions/eda_rl_rp.R` - EDA Original (122 líneas)

Script de análisis exploratorio original (legacy) para regresión lineal (trees) y Poisson (quine). Genera:
- Histogramas de densidad, boxplots con detección de outliers (IQR)
- Matrices de correlación con `corrplot`
- Gráficos LOESS para relaciones bivariadas
- Facets multivariantes para interacciones

### 6. `verificar.R` - Script de Validación (111 líneas)

Verifica automáticamente que:
- Todos los directorios existan
- Todos los archivos R requeridos estén presentes
- Todas las librerías necesarias estén instaladas
- Todas las funciones requeridas estén definidas
- El proyecto esté listo para ejecutar

### 7. `main_antiguo.R` - Versión Legacy (412 líneas)

Versión anterior del `main.R` que solo contenía 2 modelos (lineal y Poisson). Se mantiene como respaldo y referencia de cambios. El `main.R` actual (versión corregida) contiene los 4 modelos completos.

---

## MODELOS IMPLEMENTADOS

### Modelo 1: Regresión Lineal (Gaussiana, Enlace Identidad)
- **Dataset**: `trees` (n=32)
- **Respuesta**: Volume (volumen de árboles, continua)
- **Predictores**: Girth (circunferencia), Height (altura)
- **EDA**: Histograma + densidad, boxplots IQR, scatter LOESS, matriz de correlación
- **Validación**: R² ajustado, VIF (multicolinealidad), descenso de gradiente manual
- **Alternativo**: `faithful` (erupciones vs tiempo de espera)

### Modelo 2: Regresión Logística Binaria (Binomial, Enlace Logit)
- **Dataset**: `PimaIndiansDiabetes` (n=768)
- **Respuesta**: diabetes (0=No, 1=Sí)
- **Predictores**: glucose, pressure, triceps, mass, pedigree, age
- **EDA**: Barplot de clases, boxplots por clase, matriz de correlación
- **Split**: 80% entrenamiento / 20% prueba
- **Validación**: Matriz de confusión, Accuracy, Sensitivity, Specificity
- **Inferencia**: Odds Ratios con IC 95%
- **Alternativo**: `Titanic` (supervivencia)

### Modelo 3: Regresión Logística Multiclase (Multinomial)
- **Dataset**: `penguins` (n=344)
- **Respuesta**: species (Adelie, Chinstrap, Gentoo - 3 clases)
- **Predictores**: flipper_length_mm, bill_length_mm, bill_depth_mm, body_mass_g
- **Modelo**: `nnet::multinom()`
- **EDA**: Barplot, scatter multivariante, boxplots por especie, correlación
- **Validación**: Matriz de confusión 3x3, Accuracy global, métricas por clase
- **Alternativo**: `fgl` (vidrios forenses, 6 tipos)

### Modelo 4: Regresión de Poisson (Poisson, Enlace Log)
- **Dataset**: `quine` (n=146)
- **Respuesta**: Days (días de ausencia escolar, conteo 0-81)
- **Predictores**: Eth (etnia), Sex (sexo), Age (edad), Lrn (aprendizaje) - categóricas
- **EDA**: Histograma de conteos, boxplots por grupo, facets multivariante
- **Diagnóstico**: Media vs Varianza, Ratio Var/Media, Deviance, Estadístico de dispersión
- **Alternativo**: `Insurance` (reclamos de seguros)

---

## SALIDAS GENERADAS

### Gráficos (17+ PNGs)
- `01_lineal_histograma.png` - Histograma de Volume
- `02_lineal_loess.png` - Relación Girth vs Volume con LOESS
- `03_lineal_correlacion.png` - Matriz de correlación
- `04_binaria_correlacion.png` - Correlación predictores binaria
- `05_binaria_boxplots.png` - Boxplots por clase
- `06_binaria_distribucion.png` - Distribución de clases
- `07_multi_correlacion.png` - Correlación predictores multiclase
- `08_multi_distribucion.png` - Distribución de especies
- `09_multi_scatter.png` - Scatter multivariante
- `10_multi_boxplots.png` - Boxplots por especie
- `11_poisson_histogram.png` - Histograma de conteos
- `12_poisson_boxplots.png` - Boxplots por edad
- `13_faithful_loess.png` - Alternativa lineal
- `14_titanic_bar.png` - Supervivencia Titanic
- `15_fgl_boxplot.png` - Alternativa multiclase
- `16_insurance_hist.png` - Histograma Insurance
- `17_insurance_box.png` - Boxplot Insurance

### Tablas CSV (13 archivos)
- `00_df_*_limpio.csv` - Datos limpios de cada modelo
- `01_metricas_lineal.csv` - R², VIF
- `02_odds_ratios_binaria.csv` - OR con IC 95%
- `03_metricas_binaria.csv` - Accuracy, Sensitivity, Specificity
- `04_metricas_multiclase.csv` - Métricas por clase
- `05_diagnostico_poisson.csv` - Diagnóstico sobredispersión
- `06-09_*` - Métricas modelos alternativos

---

## LIBRERÍAS REQUERIDAS

```r
library(dplyr)         # Manipulación de datos
library(ggplot2)       # Visualización
library(car)           # VIF
library(corrplot)      # Matrices de correlación
library(MASS)          # Datasets (quine, fgl, Insurance)
library(tidyr)         # Pivot de datos
library(caret)         # Train/test split, confusion matrix
library(palmerpenguins)# Dataset penguins
library(mlbench)       # Dataset PimaIndiansDiabetes
library(nnet)          # Multinomial logit
library(gridExtra)     # Layout de gráficos
```

---

## CÓMO EJECUTAR

```r
# Opción 1: Ejecutar todo el pipeline
setwd("ruta/a/02_practica")
source("main.R")

# Opción 2: Verificar integridad primero
source("verificar.R")

# Opción 3: Ejecutar desde RStudio
# Abrir main.R y hacer click en "Source"
```

---

## PREGUNTAS FRECUENTES (FAQ)

### 1. ¿Qué hace este proyecto?
Implementa 4 modelos GLM completos con EDA exhaustivo, validación de supuestos, inferencia estadística y exportación de resultados. Sirve para comprender y aplicar Modelos Lineales Generalizados en problemas reales.

### 2. ¿Cuál es la diferencia entre main.R y main_antiguo.R?
`main_antiguo.R` es el código original que solo tenía 2 modelos (lineal y Poisson). `main.R` es la versión corregida y completa con los 4 modelos requeridos, mejor EDA, y exportación de resultados.

### 3. ¿Qué es la función de enlace (link function)?
Es una función g(µ) que transforma la media µ al predictor lineal η. Cada modelo GLM usa una diferente:
- **Identidad** (lineal): g(µ) = µ
- **Logit** (logística): g(µ) = log(µ/(1-µ))
- **Log** (Poisson): g(µ) = log(µ)

### 4. ¿Qué métricas de validación se implementan?
- **Lineal**: R² ajustado, VIF
- **Logística Binaria**: Matriz de confusión, Accuracy, Sensitivity, Specificity
- **Logística Multiclase**: Matriz de confusión 3x3, métricas por clase
- **Poisson**: Deviance, AIC, diagnóstico de sobredispersión

### 5. ¿Qué es la sobredispersión en Poisson?
Ocurre cuando la varianza es significativamente mayor que la media (Var/Media > 1.5). En los datos `quine`, el ratio es ~8.03, indicando sobredispersión severa. Solución: usar Quasi-Poisson o Binomial Negativa.

### 6. ¿Qué es un Odds Ratio?
Es exp(β), que indica cómo se multiplican los odds de la respuesta por cada unidad de aumento en el predictor. Por ejemplo, si glucose tiene OR = 1.0354, cada mg/dL de glucosa aumenta los odds de diabetes en 3.54%.

### 7. ¿Cómo se interpreta β = 0.5 en cada modelo?
- **Lineal**: Y aumenta en 0.5 unidades por unidad de X
- **Logístico**: OR = exp(0.5) = 1.649 (odds se multiplican por 1.649)
- **Poisson**: Tasa se multiplica por exp(0.5) = 1.649

### 8. ¿Qué hace el script verificar.R?
Verifica que directorios, archivos, librerías y funciones existan antes de ejecutar el pipeline. Es una herramienta de diagnóstico para asegurar que todo está correcto.

### 9. ¿Cómo se manejan los datos faltantes?
La función `cargar_y_limpiar()` elimina columnas con >60% NAs, imputa con mediana si hay entre 5-60% NAs, y elimina filas si hay <5% NAs.

### 10. ¿Qué es el VIF y para qué sirve?
El Factor de Inflación de Varianza (VIF) detecta multicolinealidad entre predictores. VIF < 5 es aceptable, 5-10 es moderado, >10 es alto y problemático.

### 11. ¿Dónde se guardan los resultados?
- **Gráficos**: `plots/` (formato PNG, 300 dpi)
- **Métricas y datos**: `resultados/` (formato CSV)
- **Documentación**: Archivos .md en la raíz

### 12. ¿Cómo está organizado el código?
De forma modular: cada tipo de funcionalidad en su propio archivo dentro de `functions/`. El archivo `main.R` orquesta todo el pipeline y `verificar.R` valida la integridad.

### 13. ¿Cuál es la diferencia entre la carpeta raíz y Practica_GLM/?
La carpeta raíz (`02_practica/`) contiene la versión final actualizada con `main.R` completo (4 modelos + alternativos). `Practica_GLM/` contiene una versión alternativa con estructura y nombres de archivos diferentes.

### 14. ¿Qué modelo alternativo se implementó para cada tipo?
- Lineal: `faithful` (geiser Old Faithful)
- Binaria: `Titanic` (supervivencia en Titanic)
- Multiclase: `fgl` (clasificación de vidrios forenses)
- Poisson: `Insurance` (reclamos de seguros)

### 15. ¿Qué hace la función `descenso_gradiente()`?
Implementa manualmente el algoritmo de optimización por descenso de gradiente: itera ajustando los parámetros en dirección opuesta al gradiente del error, con criterio de convergencia por tolerancia y límite de iteraciones.

---

## REQUISITOS CUMPLIDOS (del PDF)

- [x] 4 tipos de modelos GLM implementados
- [x] EDA exhaustivo para cada modelo (univariante, bivariante, multivariante)
- [x] Funciones de enlace diferenciadas (identidad, logit, log)
- [x] Descenso de gradiente implementado manualmente
- [x] Matrices de confusión (binaria y multiclase)
- [x] Odds Ratios con IC 95%
- [x] Diagnóstico de multicolinealidad (VIF)
- [x] Diagnóstico de sobredispersión (Poisson)
- [x] Split entrenamiento/prueba (80/20)
- [x] Exportación de resultados (CSV + PNG)
- [x] Estructura modular y reproducible
- [x] Documentación completa
