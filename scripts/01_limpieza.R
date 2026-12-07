library(haven)
library(dplyr)

datos <- read_sav("data/raw/EH2025_Persona.sav")

# Revisar las etiquetas numéricas de las variables clave de empleo e informalidad
vars_clave <- c("condact", "s04b_12", "s04b_13", "s04b_14", 
                "s05a_01a", "s05a_01b", "s04c_21b", "area", "depto", "niv_ed_g")

for (v in vars_clave) {
  cat("\n--- VARIABLE:", v, "---\n")
  print(attr(datos[[v]], "labels"))
  print(table(datos[[v]], useNA = "ifany"))
}