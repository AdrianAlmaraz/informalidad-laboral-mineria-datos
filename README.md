# Determinantes de la Informalidad Laboral en Bolivia (EH 2025)

Proyecto final de **Minería de Datos 1** desarrollado bajo la metodología **CRISP-DM** utilizando los microdatos oficiales de la **Encuesta de Hogares 2025** del Instituto Nacional de Estadística (INE) de Bolivia.

## Enlace al Dashboard Interactivo
* **Dashboard en vivo (GitHub Pages):** https://adrianalmaraz.github.io/informalidad-laboral-mineria-datos/

## Resumen Metodológico (CRISP-DM)
* **Población analizada:** $n = 19.769$ personas ocupadas extraídas del módulo de Personas de la Encuesta de Hogares 2025 (`condact == 1`).
* **Definición de informalidad:** Trabajadores ocupados sin afiliación ni aporte vigente a la Gestora Pública de Seguridad Social (`s04f_36 != 1`), alcanzando una tasa nacional de **83,84 %** frente a **16,16 %** de empleo formal.
* **Modelos aplicados:** Partición estratificada reproducible (`set.seed(2025)`, 70 % entrenamiento / 30 % prueba) con **Árbol de Decisión (CART)** (`Exactitud = 90,90 %`, `F1-Score = 94,39 %`) y **Random Forest (300 árboles)** (`AUC-ROC = 0,9692`, `Exactitud balanceada = 91,46 %`).

## Estructura del Repositorio y Reproducibilidad
1. `scripts/01_limpieza.R`: Limpieza, recodificación e imputación controlada de la EH 2025; exporta `data/clean/eh2025_ocupados.rds`.
2. `scripts/02_modelado.R`: Entrenamiento y validación de CART y Random Forest sobre el 30 % de prueba; exporta `data/clean/resultados_modelos.rds`.
3. `dashboard.Rmd`: Tablero interactivo en `flexdashboard` compilado automáticamente en `docs/index.html`.
4. `informe/informe.qmd` y `informe/referencias.bib`: Informe técnico del proyecto (compilado en `informe/informe.html`) con bibliografía en formato BibTeX.