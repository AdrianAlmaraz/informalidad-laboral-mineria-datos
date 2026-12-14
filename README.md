# Factores Asociados a la Informalidad Laboral en Bolivia (EH 2025)

Proyecto final de **Minería de Datos 1** desarrollado bajo las seis fases de la metodología **CRISP-DM** utilizando los microdatos oficiales de la **Encuesta de Hogares 2025** del Instituto Nacional de Estadística (INE) de Bolivia.

## Enlaces Principales
* **Dashboard interactivo en vivo (GitHub Pages):** https://adrianalmaraz.github.io/informalidad-laboral-mineria-datos/
* **Informe técnico:** `informe/informe.qmd` (compilado en `informe/informe.html`)
* **Bibliografía:** `informe/referencias.bib`

## Resumen Metodológico
* **Muestra analizada:** 19.769 personas ocupadas (`condact == 1`) del módulo de Personas de la EH 2025.
* **Definición operacional:** Empleo Formal (`!is.na(s04f_36) & s04f_36 == 1`, aporte vigente a la Gestora Pública) = **16,16 %**; Empleo Informal = **83,84 %** en la muestra no ponderada (**85,6 %** ponderado con `factor_expansion`).
* **Modelos aplicados (partición 70/30, `set.seed(2025)`):**
  * **Árbol de Decisión (CART, `rpart`):** Exactitud = `90,90 %`, Sensibilidad = `91,43 %`, Especificidad = `88,11 %`, Exactitud balanceada = `89,77 %`, F1-Score = `94,39 %`, AUC-ROC = `0,9321`.
  * **Random Forest (300 árboles, `ranger`, umbral por prevalencia `0,8384`):** Exactitud = `89,35 %`, Sensibilidad = `88,34 %`, Especificidad = `94,58 %`, Exactitud balanceada = `91,46 %`, F1-Score = `93,29 %`, AUC-ROC = `0,9692`.

## Instrucciones de Reproducibilidad
1. **Abrir el proyecto:** Ejecutar `informalidad-laboral-mineria-datos.Rproj` en RStudio para mantener rutas relativas.
2. **Paquetes requeridos:** `haven`, `dplyr`, `rpart`, `rpart.plot`, `ranger`, `caret`, `pROC`, `flexdashboard`, `plotly`, `ggplot2`, `knitr`.
3. **Datos originales (`data/raw/`):** Por límite de tamaño de GitHub, `EH2025_Persona.sav` no se versiona; puede descargarse desde el portal oficial del INE (`https://www.ine.gob.bo`) y ubicarse en `data/raw/EH2025_Persona.sav` si se desea reejecutar desde cero. Los archivos procesados en `data/clean/` ya están incluidos.
4. **Orden de ejecución:**
   1. `scripts/01_limpieza.R` (genera `data/clean/eh2025_ocupados.rds` y `.csv`)
   2. `scripts/02_modelado.R` (genera `data/clean/resultados_modelos.rds`)
   3. `dashboard.Rmd` vía **Knit** (actualiza `docs/index.html`)
   4. `informe/informe.qmd` vía **Render** (actualiza `informe/informe.html`)

## Declaración de Uso de IA Generativa
Se emplearon herramientas de IA generativa (Gemini y Claude) como asistencia técnica para depuración de código en R, estructuración de plantillas Quarto/`flexdashboard` y revisión metodológica; la formulación del problema, procesamiento de datos oficiales y validación empírica fueron realizados por el autor.