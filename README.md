# epimediologiadual

**epimediologiadual** es un paquete de R desarrollado para el cálculo, evaluación y análisis estadístico de **indicadores epidemiológicos y de rendimiento diagnóstico** a partir de tablas de contingencia 2x2.

El proyecto forma parte de la **Práctica II de la asignatura Software para la Gestión de Bases de Datos (SGBD 2026/2027)** y proporciona una herramienta dual (R + Stata) reproducible, documentada e instalable directamente desde un repositorio público de GitHub.

---

## Índice de Contenidos

1. [Objetivos del Paquete](#-objetivos-del-paquete)
2. [Instalación](#-instalación)
3. [Estructura del Repositorio](#-estructura-del-repositorio)
4. [Sintaxis y Parámetros](#-sintaxis-y-parámetros)
5. [Indicadores Calculados y Métodos Estadísticos](#-indicadores-calculados-y-métodos-estadísticos)
6. [Validación de Argumentos y Casos Límite](#-validación-de-argumentos-y-casos-límite)
7. [Ejemplo de Uso y Caso Clínico de Referencia](#-ejemplo-de-uso-y-caso-clínico-de-referencia)
8. [Equivalencia Dual (R y Stata)](#-equivalencia-dual-r-y-stata)
9. [Autores y Licencia](#-autores-y-licencia)

---

## Objetivos del Paquete

* **Evaluación Diagnóstica Completa:** Obtención puntual e intervalos de confianza al 95% para Sensibilidad, Especificidad, VPP, VPN, Razones de Verosimilitud (LR+, LR-), *Odds Ratio* diagnóstico (OR) e Índice de Youden (J).
* **Ajuste por Prevalencia Poblacional:** Corrección opcional de los Valores Predictivos (VPP y VPN) mediante el Teorema de Bayes cuando la prevalencia muestral difiere de la prevalencia real de la población objetivo.
* **Control Riguroso de Errores:** Validación activa de entradas (recuentos no negativos, tipos de datos correctos) y prevención computacional de divisiones por cero mediante la devolución controlada de valores no disponibles (`NA`).
* **Reproducibilidad y Alta Precisión:** Redondeo final exacto a 4 decimales manteniendo máxima precisión interna en cálculos intermedios para garantizar la concordancia con Stata y referencias externas.

---

## Instalación

El paquete se puede instalar directamente desde GitHub en cualquier sesión limpia de RStudio sin necesidad de descargar fuentes manuales.

### Requisitos previos
Es necesario disponer del paquete `remotes` o `devtools`:

```R
if (!requireNamespace("remotes", quietly = TRUE)) {
  install.packages("remotes")
}
```

### Instalación desde GitHub

```R
remotes::install_github("LuciaRomera-2004/epimediologiadual")
```
Para forzar la actualización a la última versión disponible en el repositorio:

```R
remotes::install_github("LuciaRomera-2004/epimediologiadual", force = TRUE)
```

## Estructura del Repositorio

epimediologiadual/

├── DESCRIPTION                   # Metadatos del paquete y dependencias

├── NAMESPACE                     # Exportación de funciones y manuales (roxygen2)

├── README.md                     # Documentación principal del repositorio

├── R/

│   └── indicadores_diagnosticos.R # Función principal y validaciones

├── man/

│   └── indicadores_diagnosticos.Rd# Manual de ayuda (?indicadores_diagnosticos)

└── stata/                        # Código y comandos equivalentes para Stata

## Sintaxis y Parámetros

Función Principal: indicadores_diagnosticos()

```R
indicadores_diagnosticos(VP, FP, FN, VN, prevalencia = NULL, conf_level = 0.95)
```
Parámetros:
  - VP (numeric, Obligatorio): Verdaderos Positivos (enfermos con prueba positiva).
  - FP (numeric, Obligatorio): Falsos Positivos (sanos con prueba positiva).
  - FN (numeric, Obligatorio): Falsos Negativos (enfermos con prueba negativa).
  - VN (numeric, Obligatorio): Verdaderos Negativos (sanos con prueba negativa).
  - prevalencia (numeric, Opcional, por defecto NULL): Prevalencia poblacional en proporción (0 a 1) para el ajuste Bayesiano de VPP y VPN.
  - conf_level (numeric, Opcional, por defecto 0.95): Nivel de confianza para los intervalos de confianza (0 a 1).

## Indicadores Calculados y Métodos Estadísticos

La función devuelve un data.frame ordenado con los 8 indicadores requeridos, sus estimaciones puntuales y sus correspondientes límites de intervalo de confianza redondeados a 4 decimales:
  - Sensibilidad (Se)
    - Fórmula Puntual: VP / (VP + FN)
    - Método de IC: Método de Wilson (Score Test) para proporciones
  - Especificidad (Sp)
    - Fórmula Puntual: VN / (VN + FP)
    - Método de IC: Método de Wilson (Score Test) para proporciones
  - Valor Predictivo Positivo (VPP)
    - Fórmula Puntual: Muestral VP / (VP + FP) o Bayesiano (Se * prevalencia) / ((Se * prevalencia) + ((1 - Sp) * (1 - prevalencia)))
    - Método de IC: Método de Wilson (muestral) o propagación Bayesiana combinando IC de Wilson de Se y Sp (con prevalencia, acotado entre 0 y 1)
  - Valor Predictivo Negativo (VPN)
    - Fórmula Puntual: Muestral VN / (VN + FN) o Bayesiano (Sp * (1 - prevalencia)) / (((1 - Se) * prevalencia) + (Sp * (1 - prevalencia)))
    - Método de IC: Método de Wilson (muestral) o propagación Bayesiana combinando IC de Wilson de Se y Sp (con prevalencia, acotado entre 0 y 1)
  - Razón de Verosimilitud Positiva (LR+)
    - Fórmula Puntual: Se / (1 - Sp)
    - Método de IC: Transformación logarítmica con error estándar SE = sqrt((1 / VP) - (1 / total_enfermos) + (1 / FP) - (1 / total_sanos))
  - Razón de Verosimilitud Negativa (LR-)
    - Fórmula Puntual: (1 - Se) / Sp
    - Método de IC: Transformación logarítmica con error estándar SE = sqrt((1 / FN) - (1 / total_enfermos) + (1 / VN) - (1 / total_sanos))
  - Odds Ratio Diagnóstico (OR)
    - Fórmula Puntual: (VP * VN) / (FP * FN)
    - Método de IC: Transformación logarítmica (Woolf / Logit) con error estándar SE = sqrt((1 / VP) + (1 / FP) + (1 / FN) + (1 / VN))
  - Índice de Youden (J)
    - Fórmula Puntual: Se + Sp - 1
    - Método de IC: Combinación de límites de IC de Wilson (Sensibilidad_IC + Especificidad_IC - 1), acotado en [-1, 1]
    
## Validación de Argumentos y Casos Límite

El paquete incluye controles automáticos que impiden la ejecución ante datos incoherentes:
  1. Recuentos enteros no negativos: Comprobación de que VP, FP, FN, VN sean números mayores o iguales a cero.
  2. Prevalencia en rango válido: La prevalencia introducida debe estar entre 0 y 1.
  3. Manejo de denominadores nulos: Si alguna celda o suma marginal es cero (ej. VP + FN = 0 o FP * FN = 0), el sistema asigna automáticamente NA a la estimación puntual y al intervalo de confianza afectado.
  
## Ejemplo de Uso y Caso Clínico de Referencia

Con los datos de referencia obligatorios (VP = 11, FP = 34, FN = 2, VN = 294):

```R
library(epimediologiadual)

# Ejecución estándar
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294)
```

## Equivalencia Dual (R y Stata)

Tanto el paquete de R (epimediologiadual) como el comando correspondiente de Stata comparten exactamente la misma metodología estadística:
  - Las estimaciones puntuales e intervalos de confianza coinciden al 4º decimal.
  - Ambas herramientas se prueban contra el mismo caso clínico común y escenarios límite.
  
## Autores y licencia

Desarrollado por: Alba Diez Santos (Albadisan), Camilo Andrés Escobar Sarmiento (camiloescobra00), Miguel Ángel Mesas Uzal (ma01ucm), Paula Hernández Villa (paulahdezvilla), Daniel Mateos Gómez (danmateo03) y Lucía Romera Pascual (LuciaRomera-2004)

Asignatura: Software para la Gestión de Bases de Datos (SGBD) — Curso 2026/2027

Licencia: Este proyecto está bajo la Licencia MIT.
