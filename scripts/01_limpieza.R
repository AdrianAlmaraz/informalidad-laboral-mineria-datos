library(haven)
library(dplyr)

# 1. Cargar base original de Personas EH 2025
datos_raw <- read_sav("data/raw/EH2025_Persona.sav")

# 2. Filtrar población ocupada (condact == 1) y construir variables limpias
datos_limpios <- datos_raw %>%
  filter(as.numeric(condact) == 1) %>%
  mutate(
    # Variable objetivo: Informalidad laboral (1 = Informal, 0 = Formal)
    # Formal: afiliado y aportando actualmente a la Gestora Pública (s04f_36 == 1)
    informalidad = factor(
      ifelse(!is.na(s04f_36) & as.numeric(s04f_36) == 1, "Formal", "Informal"),
      levels = c("Informal", "Formal")
    ),
    
    # Variables geográficas y demográficas
    depto = factor(as.numeric(depto), levels = 1:9,
                   labels = c("Chuquisaca", "La Paz", "Cochabamba", "Oruro", 
                              "Potosí", "Tarija", "Santa Cruz", "Beni", "Pando")),
    area = factor(as.numeric(area), levels = c(1, 2), labels = c("Urbana", "Rural")),
    sexo = factor(as.numeric(s01a_02), levels = c(1, 2), labels = c("Hombre", "Mujer")),
    edad = as.numeric(s01a_03),
    grupo_edad = factor(case_when(
      edad < 25 ~ "14-24 años (Joven)",
      edad < 45 ~ "25-44 años (Adulto joven)",
      edad < 60 ~ "45-59 años (Adulto)",
      TRUE      ~ "60+ años (Adulto mayor)"
    )),
    indigena = factor(as.numeric(s01a_09), levels = c(1, 2), labels = c("Sí", "No")),
    
    # Estado civil (imputación por moda en los 191 NA, <1% de los casos)
    estado_civil_num = ifelse(is.na(s01a_10), 1, as.numeric(s01a_10)),
    estado_civil = factor(case_when(
      estado_civil_num %in% c(1, 2) ~ "Con pareja",
      estado_civil_num == 6         ~ "Soltera(o)",
      TRUE                          ~ "Separada(o)/Viuda(o)"
    )),
    
    # Capital humano y brecha digital
    nivel_educativo = factor(
      ifelse(is.na(niv_ed_g) | as.numeric(niv_ed_g) == 4, 2, as.numeric(niv_ed_g)),
      levels = c(0, 1, 2, 3),
      labels = c("Ninguno", "Primaria", "Secundaria", "Superior")
    ),
    anios_estudio = ifelse(is.na(aestudio), median(as.numeric(aestudio), na.rm = TRUE), as.numeric(aestudio)),
    uso_internet = factor(as.numeric(s03c_15a), levels = c(1, 2), labels = c("Sí", "No")),
    
    # Características estructurales del empleo
    categoria_ocup = factor(case_when(
      as.numeric(s04b_12) %in% c(1, 2) ~ "Asalariado/Empleador formal",
      as.numeric(s04b_12) == 3         ~ "Cuenta propia",
      as.numeric(s04b_12) %in% c(6, 7) ~ "Familiar/Aprendiz sin pago",
      TRUE                             ~ "Otros (Hogar/Coop/Soc)"
    )),
    
    sector_economico = factor(case_when(
      as.numeric(caeb_op) == 0             ~ "Agricultura y Ganadería",
      as.numeric(caeb_op) %in% c(1, 2, 3, 4) ~ "Industria y Minería",
      as.numeric(caeb_op) == 5             ~ "Construcción",
      as.numeric(caeb_op) %in% c(6, 8)     ~ "Comercio y Comidas",
      as.numeric(caeb_op) == 7             ~ "Transporte",
      as.numeric(caeb_op) %in% c(14, 15, 16) ~ "Adm. Pública, Educ. y Salud",
      TRUE                                 ~ "Otros Servicios"
    )),
    
    grupo_ocupacional = factor(case_when(
      as.numeric(cob_op) %in% c(0, 1, 2, 3, 4) ~ "Directivos, Prof. y Oficina",
      as.numeric(cob_op) == 5                  ~ "Servicios y Vendedores",
      as.numeric(cob_op) == 6                  ~ "Trabajadores Agropecuarios",
      as.numeric(cob_op) %in% c(7, 8)          ~ "Construcción, Ind. y Operadores",
      TRUE                                     ~ "Trabajadores No Calificados"
    )),
    
    # Variables auxiliares para análisis descriptivo y dashboard
    horas_semana = ifelse(is.na(phrs), median(as.numeric(phrs), na.rm = TRUE), as.numeric(phrs)),
    ingreso_laboral = as.numeric(ylab),
    factor_expansion = as.numeric(factor)
  ) %>%
  select(
    informalidad, depto, area, sexo, edad, grupo_edad, indigena, estado_civil,
    nivel_educativo, anios_estudio, uso_internet, categoria_ocup,
    sector_economico, grupo_ocupacional, horas_semana, ingreso_laboral, factor_expansion
  )

# 3. Verificación de calidad: dimensiones, balance de clases y ausencia de NA
cat("\nDimensiones del dataset limpio:", dim(datos_limpios), "\n")
cat("\nDistribución de la variable objetivo:\n")
print(prop.table(table(datos_limpios$informalidad)) * 100)
cat("\nValores perdidos por columna:\n")
print(colSums(is.na(datos_limpios)))

# 4. Guardar dataset procesado en data/clean
dir.create("data/clean", showWarnings = FALSE, recursive = TRUE)
saveRDS(datos_limpios, "data/clean/eh2025_ocupados.rds")
write.csv(datos_limpios, "data/clean/eh2025_ocupados.csv", row.names = FALSE)