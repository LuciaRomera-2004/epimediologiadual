# epimediologiadual

**`epimediologiadual`** es un paquete de R desarrollado para el cálculo, evaluación y análisis estadístico de **indicadores epidemiológicos y de rendimiento diagnóstico** a partir de tablas de contingencia 2x2.

El proyecto forma parte de la **Práctica II de la asignatura Sistemas de Gestión de Bases de Datos (SGBD 2026/2027)** y proporciona una herramienta dual (R + Stata) reproducible, documentada e instalable directamente desde un repositorio público de GitHub.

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
9. [Autora y Licencia](#-autora-y-licencia)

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
