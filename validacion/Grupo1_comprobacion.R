# Miembros del grupo y usuarios de GitHub: Alba Diez Santos (Albadisan), Camilo Andrés Escobar Sarmiento (camiloescobra00), Miguel Ángel Mesas Uzal (ma01ucm), Paula Hernández Villa (paulahdezvilla), Daniel Mateos Gómez (danmateo03) y Lucía Romera Pascual (LuciaRomera-2004)

# Instalación 
if (!requireNamespace("remotes", quietly = TRUE)) {
  install.packages("remotes")
}
remotes::install_github("LuciaRomera-2004/epimediologiadual")
library(epimediologiadual)

# Prueba obligatoria
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294)

# Otra prueba sacada de un artículo (Hoyer, A., & Zapf, A. (2021). Studies for the Evaluation of Diagnostic Tests–Part 28 of a Series on Evaluation of Scientific Publications. Deutsches Arzteblatt international, 118(33-34), 555–560. https://doi.org/10.3238/arztebl.m2021.0224)
indicadores_diagnosticos(VP = 78, FP = 24, FN = 34, VN = 465) # Los resultados coindicen con los del artículo original

# Falta de un parámetro de entrada (error)
indicadores_diagnosticos(VP = 5, FP = 17, FN = 10)

# Indicando una prevalencia (campo opcional)
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, prevalencia=0.2)

# Indicando una prevalencia de forma incorrecta (error)
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, prevalencia=2)

# Parámetro de entrada negativo <0 (error)
indicadores_diagnosticos(VP = 11, FP = -34, FN = 2, VN = 294)

# Indicando un nivel de confianza, para que no se ponga 5% por defecto (campo opcional)
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, conf_level=0.90)

# Indicando un nivel de confianza de forma incorrecta (error)
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, conf_level=90)

# Parámetros de entrada que hacen 0 algún denominador (NA en las estimaciones y sus IC correspondientes donde el denominador es 0)
indicadores_diagnosticos(VP = 0, FP = 20, FN = 0, VN = 80)

# Parámetro de entrada no válido, en este caso caracter (error)
indicadores_diagnosticos(VP = "rojo", FP = 20, FN = 5, VN = 80)






