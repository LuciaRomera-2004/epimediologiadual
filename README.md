# epimediologiadual

**epimediologiadual** es una herramienta epidemiológica dual desarrollada en R y
Stata para el cálculo, evaluación y análisis estadístico de indicadores 
epidemiológicos y de rendimiento diagnóstico a partir de tablas de contingencia 2x2.

El proyecto forma parte de la 
**Práctica II de la asignatura Software para la Gestión de Bases de Datos (SGBD 2026/2027)** 
del Máster en Bioestadística de la Universidad Complutense de Madrid.

Ambas implementaciones son reproducibles, documentadas e instalables directamente 
desde un único repositorio público de GitHub.

---

## Índice de Contenidos

1. [Objetivos del Paquete](#objetivos-del-paquete)
2. [Instalación en R](#instalación-en-r)
3. [Instalación en Stata](#instalación-en-stata)
4. [Estructura del Repositorio](#estructura-del-repositorio)
5. [Sintaxis y Parámetros](#sintaxis-y-parámetros)
6. [Indicadores Calculados y Métodos Estadísticos](#indicadores-calculados-y-métodos-estadísticos)
7. [Validación de Argumentos y Casos Límite](#validación-de-argumentos-y-casos-límite)
8. [Ejemplo de Uso y Caso Clínico de Referencia](#ejemplo-de-uso-y-caso-clínico-de-referencia)
9. [Equivalencia Dual (R y Stata)](#equivalencia-dual-r-y-stata)
10. [Autores y Licencia](#autores-y-licencia)


---

## Objetivos del Paquete

* **Evaluación Diagnóstica Completa:** Obtención puntual e intervalos de confianza al 95% por defecto para Sensibilidad, Especificidad, VPP, VPN, Razones de Verosimilitud (LR+, LR-), *Odds Ratio* diagnóstico (OR). Para el Índice de Youden (J) solo se obtiene la estimación puntual.
* **Ajuste por Prevalencia Poblacional:** Corrección opcional de los Valores Predictivos (VPP y VPN) mediante el Teorema de Bayes cuando la prevalencia muestral difiere de la prevalencia real de la población objetivo.
* **Control Riguroso de Errores:** Validación de los argumentos de entrada y tratamiento de resultados no definidos mediante `NA` en R y `.` en Stata.
* **Reproducibilidad y Alta Precisión:** Presentación de resultados con cuatro decimales, evitando el redondeo de los cálculos intermedios.
---

## Instalación en R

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


## Instalación en Stata

El comando `indicadores_diagnosticos` se puede instalar directamente desde GitHub mediante el sistema nativo de instalación de paquetes de red de Stata, sin necesidad de descargar manualmente los archivos fuente.

### Requisitos previos

- Stata 16.0 o posterior.
- Conexión a Internet.
- No requiere paquetes estadísticos adicionales.

### Instalación desde GitHub

Ejecutar en la ventana de comandos de Stata:

```stata
net install indicadores_diagnosticos, from("https://raw.githubusercontent.com/LuciaRomera-2004/epimediologiadual/master/stata/")
```

### Actualización del paquete

Si el usuario dispone de una versión anterior, puede actualizarla mediante:

```stata
net install indicadores_diagnosticos, from("https://raw.githubusercontent.com/LuciaRomera-2004/epimediologiadual/master/stata/") replace
discard
```

### Comprobación de la instalación

```stata
which indicadores_diagnosticos
```

### Consulta de la documentación de ayuda

```stata
help indicadores_diagnosticos
```

### Ejemplo de ejecución

Una vez instalado, el comando puede utilizarse directamente, sin necesidad de cargar una base de datos.

```stata
indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294)
```

Los argumentos corresponden a los verdaderos positivos (VP), falsos positivos (FP), falsos negativos (FN) y verdaderos negativos (VN) del caso clínico de referencia.


## Estructura del Repositorio

El repositorio contiene las implementaciones de R y Stata, junto con sus respectivos archivos de instalación, documentación y configuración.

```text
epimediologiadual/
│
├── DESCRIPTION                     # Metadatos y dependencias del paquete R
├── NAMESPACE                       # Exportación de funciones del paquete R
├── README.md                       # Documentación principal del repositorio
├── Memoria.md                      # Memoria del proyecto
├── epimediologiadual.Rproj          # Archivo de proyecto de RStudio
│
├── R/
│   └── indicadores_diagnosticos.R  # Función principal en R
│
├── man/
│   └── indicadores_diagnosticos.Rd # Documentación de ayuda en R
│
└── stata/
    ├── indicadores_diagnosticos.ado   # Código fuente del comando de Stata
    ├── indicadores_diagnosticos.sthlp # Documentación de ayuda en Stata
    ├── indicadores_diagnosticos.pkg   # Descriptor del paquete de Stata
    └── stata.toc                      # Índice de paquetes disponibles para Stata
```

La implementación en R se organiza siguiendo la estructura estándar de un paquete de R, mientras que la implementación en Stata utiliza el sistema nativo de distribución e instalación de paquetes de red.

Ambas implementaciones se encuentran alojadas en un único repositorio público de GitHub, permitiendo su instalación directa desde sus respectivos entornos estadísticos.



## Sintaxis y Parámetros

### Implementación en R

```r
indicadores_diagnosticos(VP, FP, FN, VN,
                         prevalencia = NULL,
                         conf_level = 0.95)
```

### Implementación en Stata

```stata
indicadores_diagnosticos, vp(#) fp(#) fn(#) vn(#) [prevalencia(#) conf_level(#)]
```

Los corchetes indican opciones facultativas y no deben escribirse al ejecutar el comando.

### Argumentos de entrada

| Argumento en R | Argumento en Stata | Descripción | Valor por defecto |
|---|---|---|---|
| `VP` | `vp()` | Verdaderos positivos | Obligatorio |
| `FP` | `fp()` | Falsos positivos | Obligatorio |
| `FN` | `fn()` | Falsos negativos | Obligatorio |
| `VN` | `vn()` | Verdaderos negativos | Obligatorio |
| `prevalencia` | `prevalencia()` | Prevalencia poblacional para el ajuste bayesiano | Sin ajuste |
| `conf_level` | `conf_level()` | Nivel de confianza | 0.95 |

Los cuatro recuentos deben ser números enteros no negativos y no perdidos. El tamaño total de la muestra debe ser mayor que cero.

La prevalencia poblacional y el nivel de confianza, cuando se especifican numéricamente, deben estar estrictamente comprendidos entre 0 y 1.

Si no se especifica la prevalencia, los valores predictivos se calculan directamente a partir de los recuentos de la tabla.

### Resultados proporcionados

En R, la función devuelve un `data.frame` con los ocho indicadores, sus estimaciones puntuales y los límites de los intervalos correspondientes.

En Stata, el comando presenta una matriz de ocho filas y tres columnas:

- `Estimacion`: estimación puntual.
- `IC_Inf`: límite inferior.
- `IC_Sup`: límite superior.

Los resultados se presentan con cuatro decimales. No se aplica un redondeo explícito a los resultados intermedios.

En Stata, los resultados quedan disponibles en `r()` para su utilización posterior en otros comandos y scripts.


### Resultados almacenados en Stata

| Resultado | Descripción |
|---|---|
| `r(sensibilidad)` | Sensibilidad |
| `r(especificidad)` | Especificidad |
| `r(vpp)` | Valor predictivo positivo |
| `r(vpn)` | Valor predictivo negativo |
| `r(lr_pos)` | Razón de verosimilitud positiva |
| `r(lr_neg)` | Razón de verosimilitud negativa |
| `r(or)` | Odds ratio diagnóstico |
| `r(youden)` | Índice de Youden |
| `r(N)` | Tamaño total de la muestra |
| `r(prevalencia)` | Prevalencia poblacional; valor perdido si se omite |
| `r(conf_level)` | Nivel de confianza utilizado |
| `r(resultados)` | Matriz completa de resultados |

Para consultar los resultados almacenados:

```stata
return list
```

Para recuperar la matriz completa:

```stata
matrix resultados = r(resultados)
matlist resultados, format(%12.4f)
```



## Indicadores Calculados y Métodos Estadísticos

Ambas implementaciones calculan los siguientes ocho indicadores:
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
    - Fórmula puntual: Se + Sp - 1.
    - Rango de valores: [-1, 1].
    - Se proporciona exclusivamente la estimación puntual, tal como establece el enunciado de la práctica.

### Consideraciones sobre el ajuste por prevalencia

Los valores predictivos ajustados se obtienen mediante el teorema de Bayes, considerando la prevalencia poblacional como un valor fijo.

Sus límites se calculan propagando los límites marginales de los intervalos de Wilson de la sensibilidad y la especificidad.

Este procedimiento proporciona límites aproximados, pero no garantiza una cobertura igual al nivel de confianza nominal solicitado ni incorpora la incertidumbre de la prevalencia poblacional.

    
## Validación de Argumentos y Casos Límite

La herramienta establece los siguientes criterios de validación:

1. Los cuatro recuentos son obligatorios.
2. Los recuentos deben ser numéricos, enteros, no negativos y no perdidos.
3. El tamaño total de la muestra debe ser mayor que cero.
4. La prevalencia poblacional, si se especifica, debe estar estrictamente entre 0 y 1.
5. El nivel de confianza debe estar estrictamente entre 0 y 1.

Se permiten celdas iguales a cero, siempre que el tamaño total de la muestra sea positivo.

Cuando un denominador es cero, la estimación correspondiente se representa mediante `NA` en R y `.` en Stata.
  

## Ejemplo de Uso y Caso Clínico de Referencia

La tabla de contingencia correspondiente al caso clínico obligatorio de la práctica es:

| Resultado de la prueba | Enfermos | Sanos |
|---|---:|---:|
| Positivo | 11 | 34 |
| Negativo | 2 | 294 |

El tamaño total de la muestra es de 341 individuos.

### Ejemplo 1. Ejecución estándar

#### R

```r
library(epimediologiadual)

indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294)
```

#### Stata

```stata
indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294)
```

En ambos casos se utilizan valores predictivos muestrales y un nivel de confianza del 95%.

### Ejemplo 2. Prevalencia poblacional y nivel de confianza

Se establece una prevalencia poblacional del 5% y un nivel de confianza del 99%.

#### R

```r
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294,
                         prevalencia = 0.05, conf_level = 0.99)
```

#### Stata

```stata
indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294) prevalencia(0.05) conf_level(0.99)
```

### Ejemplo 3. Error controlado

Se introduce un recuento negativo para comprobar la validación de argumentos.

#### R

```r
indicadores_diagnosticos(VP = -11, FP = 34, FN = 2, VN = 294)
```

#### Stata

```stata
indicadores_diagnosticos, vp(-11) fp(34) fn(2) vn(294)
```

Ambas implementaciones deben rechazar esta entrada.



## Equivalencia Dual (R y Stata)

Ambas implementaciones se han desarrollado utilizando procedimientos estadísticos metodológicamente equivalentes:

- Método de Wilson para proporciones.
- Teorema de Bayes para el ajuste de los valores predictivos.
- Aproximación logarítmica para las razones de verosimilitud.
- Método de Woolf para la odds ratio diagnóstica.
- Estimación puntual del índice de Youden.

La concordancia numérica se evaluó utilizando el caso clínico obligatorio y diferentes escenarios de entrada, comparando las estimaciones puntuales y los límites de los intervalos hasta el cuarto decimal.

Asimismo, se contrastaron los resultados mediante un procedimiento de referencia independiente.

Los resultados de estas comprobaciones se incorporarán a la documentación y a la memoria del proyecto.

  
## Autores y licencia

Desarrollado por: Alba Diez Santos (Albadisan), Camilo Andrés Escobar Sarmiento (camiloescobra00), Miguel Ángel Mesas Uzal (ma01ucm), Paula Hernández Villa (paulahdezvilla), Daniel Mateos Gómez (danmateo03) y Lucía Romera Pascual (LuciaRomera-2004)

Asignatura: Software para la Gestión de Bases de Datos (SGBD) — Curso 2026/2027

Licencia: Este proyecto está bajo la Licencia MIT.
