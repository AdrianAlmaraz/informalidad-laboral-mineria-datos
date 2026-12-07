# 1. Instalar paquetes de modelado solo si faltan
paquetes <- c("rpart", "ranger", "pROC", "dplyr")
faltantes <- paquetes[!(paquetes %in% installed.packages()[, "Package"])]
if (length(faltantes) > 0) install.packages(faltantes)

library(rpart)
library(ranger)
library(pROC)
library(dplyr)

# 2. Cargar el dataset limpio generado en el paso anterior
datos <- readRDS("data/clean/eh2025_ocupados.rds")

df_modelo <- datos %>%
  select(
    informalidad, depto, area, sexo, edad, indigena, estado_civil,
    nivel_educativo, anios_estudio, uso_internet, categoria_ocup,
    sector_economico, grupo_ocupacional, horas_semana
  )

# 3. Partición estratificada reproducible: 70% entrenamiento / 30% prueba
set.seed(2025)
idx_inf <- which(df_modelo$informalidad == "Informal")
idx_for <- which(df_modelo$informalidad == "Formal")

train_idx <- c(
  sample(idx_inf, size = floor(0.70 * length(idx_inf))),
  sample(idx_for, size = floor(0.70 * length(idx_for)))
)

train_data <- df_modelo[train_idx, ]
test_data  <- df_modelo[-train_idx, ]

cat("Entrenamiento:", nrow(train_data), "| Prueba:", nrow(test_data), "\n")

# 4. Modelo 1: Árbol de Decisión (CART) con probabilidades a priori equilibradas
modelo_arbol <- rpart(
  informalidad ~ .,
  data = train_data,
  method = "class",
  parms = list(split = "gini", prior = c(0.5, 0.5)),
  control = rpart.control(cp = 0.004, maxdepth = 5, minbucket = 50)
)

# 5. Modelo 2: Random Forest (300 árboles)
modelo_rf <- ranger(
  informalidad ~ .,
  data = train_data,
  num.trees = 300,
  importance = "impurity",
  probability = TRUE,
  seed = 2025
)

# 6. Evaluación sobre el 30% de prueba no visto
prob_arbol <- predict(modelo_arbol, newdata = test_data, type = "prob")[, "Informal"]
prob_rf    <- predict(modelo_rf, data = test_data)$predictions[, "Informal"]

umbral <- mean(train_data$informalidad == "Informal")
pred_arbol <- factor(ifelse(prob_arbol >= 0.50, "Informal", "Formal"), levels = c("Informal", "Formal"))
pred_rf    <- factor(ifelse(prob_rf >= umbral, "Informal", "Formal"), levels = c("Informal", "Formal"))

calcular_metricas <- function(real, pred, prob, nombre) {
  cm <- table(Predicho = pred, Real = real)
  tp <- cm["Informal", "Informal"]
  tn <- cm["Formal", "Formal"]
  fp <- cm["Informal", "Formal"]
  fn <- cm["Formal", "Informal"]
  
  acc  <- (tp + tn) / sum(cm)
  sens <- tp / (tp + fn)
  spec <- tn / (tn + fp)
  bal  <- (sens + spec) / 2
  prec <- tp / (tp + fp)
  f1   <- 2 * (prec * sens) / (prec + sens)
  auc  <- as.numeric(auc(roc(real, prob, levels = c("Formal", "Informal"), direction = "<", quiet = TRUE)))
  
  data.frame(
    Modelo = nombre,
    Exactitud = round(acc * 100, 2),
    Sensibilidad_Informal = round(sens * 100, 2),
    Especificidad_Formal = round(spec * 100, 2),
    Exactitud_Balanceada = round(bal * 100, 2),
    F1_Score = round(f1 * 100, 2),
    AUC_ROC = round(auc, 4)
  )
}

tabla_metricas <- rbind(
  calcular_metricas(test_data$informalidad, pred_arbol, prob_arbol, "Árbol de Decisión (CART)"),
  calcular_metricas(test_data$informalidad, pred_rf, prob_rf, "Random Forest (300 árboles)")
)

cat("\n=== MÉTRICAS DE VALIDACIÓN EN CONJUNTO DE PRUEBA (30%) ===\n")
print(tabla_metricas, row.names = FALSE)

# 7. Importancia de variables (Random Forest)
importancia_df <- data.frame(
  Variable = names(modelo_rf$variable.importance),
  Importancia = as.numeric(modelo_rf$variable.importance)
) %>%
  arrange(desc(Importancia)) %>%
  mutate(Importancia_Relativa = round(Importancia / max(Importancia) * 100, 2))

cat("\n=== RANKING DE IMPORTANCIA DE VARIABLES ===\n")
print(importancia_df[, c("Variable", "Importancia_Relativa")], row.names = FALSE)

# 8. Reglas del Árbol de Decisión
cat("\n=== ESTRUCTURA DEL ÁRBOL DE DECISIÓN ===\n")
print(modelo_arbol)

# 9. Guardar resultados para el Dashboard y el Informe
resultados <- list(
  modelo_arbol = modelo_arbol,
  modelo_rf = modelo_rf,
  tabla_metricas = tabla_metricas,
  importancia_df = importancia_df,
  test_data = test_data,
  prob_arbol = prob_arbol,
  prob_rf = prob_rf,
  umbral_rf = umbral
)
saveRDS(resultados, "data/clean/resultados_modelos.rds")