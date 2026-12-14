---
title: "Memoria epimediologiadual"
output: html_document
---
# Memoria epimediologiadual

**`epimediologiadual`** es un paquete de R desarrollado para el cálculo, evaluación y análisis estadístico de **indicadores epidemiológicos y de rendimiento diagnóstico** a partir de tablas de contingencia 2x2.

El proyecto forma parte de la **Práctica II de la asignatura Software para la Gestión de Bases de Datos (SGBD 2026/2027)** y proporciona una herramienta dual (R + Stata) reproducible, documentada e instalable directamente desde un repositorio público de GitHub.

## Miembros del grupo y usuarios de GitHub
Alba Diez Santos (Albadisan), Camilo Andrés Escobar Sarmiento (camiloescobra00), Miguel Ángel Mesas Uzal (ma01ucm), Paula Hernández Villa (paulahdezvilla), Daniel Mateos Gómez (danmateo03) y Lucía Romera Pascual (LuciaRomera-2004)

## Fundamentos estadísticos

Una prueba diagnóstica clasifica a los sujetos en dos grupos, unos con prueba positiva que diagnostica enfermos y otros con prueba negativa que diagnostica como no enfermos. La prueba se considera válida cuando realiza esta clasificación con pocos errores, comparándola con una prueba de referencia o 'patrón oro' (gold standard) que es un criterio aceptado como medida válida de la enfermedad.

Los resultados de las pruebas diagnósticas se presentan en forma de tabla (denominada de contingencia) que enfrenta los resultados obtenidos por la prueba diagnóstica contra los resultados de referencia.

La nueva prueba tiene dos posibles resultados: positivo (+) o negativo (−). Los sujetos con la condición de interés se indican como estándar de referencia (+), y los sujetos sin la condición de interés se indican como estándar de referencia (−).

| Prueba diagnóstica | Estándar de referencia: Condición presente (+) | Estándar de referencia: Condición ausente (−) |
|:--------------------|:------------------------:|:------------------------:|
| **+** | VP | FP |
| **−** | FN | VN |
| **Total** | VP+FN | FP+VN |

Donde:

- **VP** = número de sujetos con resultado verdadero positivo
  - La prueba da **positivo (+)** y el sujeto **realmente tiene** la condición de interés (estándar de referencia `+`).
- **FP** = número de sujetos con resultado falso positivo
  - La prueba da **positivo (+)**, pero el sujeto **no tiene** la condición de interés (estándar de referencia `−`).
- **VN** = número de sujetos con resultado verdadero negativo
  - La prueba da **negativo (−)** y el sujeto **realmente no tiene** la condición de interés (estándar de referencia `−`).
- **FN** = número de sujetos con resultado falso negativo
  - La prueba da **negativo (−)**, pero el sujeto **sí tiene** la condición de interés (estándar de referencia `+`).

### Validez de una prueba diagnóstica: Sensibilidad y Especificidad

Una prueba diagnóstica es más válida cuanto menos errores (individuos FP y FN) obtenga. La capacidad diagnóstica de la prueba se evalúa con los índices de sensibilidad y especificidad, que son dos probabilidades condicionadas.

- La Sensibilidad (Se) es la proporción de enfermos que presentan prueba positiva, es decir, proporción de VP en los enfermos `Se = VP/(VP+FN)`. Indica la capacidad de la prueba para detectar la enfermedad en sujetos enfermos.

- Su complementario 1-Sensibilidad (1-Se) es la proporción de enfermos con prueba negativa. Indica la proporción de FN en los enfermos `1-Se = FN/ (VP+FN)`.

- La Especificidad (Sp) es la proporción de no enfermos que presentan prueba negativa, o proporción de VN en los no enfermos `Sp = VN/(VN+FP)`. Indica la capacidad de la prueba para clasificar correctamente a un sujeto sano.

- Su complementario 1- Especificidad (1-Sp) es la proporción de no enfermos con prueba positiva. Indica la proporción de FP en los no enfermos. `1-Sp = FP/(VN+FP)`

### Comportamiento de una prueba diagnóstica: valores predictivos

Cuando una prueba diagnóstica se usa en diferentes contextos clínicos, es común que al conocer el resultado de la prueba (positiva o negativa), se desee conocer las posibilidades que tiene el sujeto de presentar o no la enfermedad. Para ello, es necesario conocer los valores predictivos de una prueba diagnóstica.

- El valor predictivo positivo (VPP) es la proporción de enfermos en el total de resultados positivos `VPP = VP/(VP+FP)`. Indica la probabilidad de que una persona con un resultado positivo tenga en realidad la enfermedad.

- El valor predictivo negativo (VPN) es la proporción de no enfermos en el total de resultados negativos `VPN = VN/(VN+FN)`. Indica la probablidad de que una persona con un resultado negativo no tenga en realidad la enfermedad.

- La prevalencia (P) es la proporción total de enfermos respecto al total de la población examinada. En un estudio de casos y controles, se fija en el diseño una proporción fija de sanos y enfermos, por lo que la "prevalencia" de la muestra no refleja la prevalencia real de la población. Por este motivo, y a diferencia de los estudios de cohortes, la prevalencia toma un papel en el cálculo de los valores predictivos. A más prevalencia, mayor valor de VPP y menor de VPN. En cualquier caso, esta información se tiene en cuenta en la implementación.

### Razones de verosimilitud

Las razones de verosimilitud (Likelihood ratios, LR) para positivos (LR_pos) y para negativos (LR_neg) también valoran la validez o exactitud diagnóstica de una prueba, con la ventaja de relacionar en una sola medida la sensibilidad y la especificidad.

- Razón de verosimilitud para positivos (LR_pos) o de un resultado positivo es la razón de proporciones de prueba positiva entre los enfermos y los no enfermos.

- Razón de verosimilitud para negativos (LR_neg) o de un resultado negativo es la razón de proporciones de prueba negativa entre los enfermos y los no enfermos.

### Asociación diagnóstica: Odds ratio diagnóstico (DOR)

El odds ratio diagnóstico (*Diagnostic Odds Ratio*, DOR) mide la potencia global de discriminación de la prueba, es decir, es el cociente entre el odds de resultado positivo en enfermos y el odds de resultado positivo en sanos (o, de forma equivalente, el producto de las razones de verosimilitud LRP / LRN).

### Índice de Youden (J)

El índice de Youden (o estadístico J de Youden, 1950) es una medida resumen unidimensional que combina la sensibilidad y la especificidad.

La fórmula es `J = Se + Sp -1`, ofreciendo un resultado ideal cuando J = 1 como una prueba perfecta y J= 0 como una prueba inútil.

## Métodos para los intervalos de confianza

Para obtener los límites de los intervalos de confianza de los valores de sensibilidad (Se) y especificidad (Sp) se utiliza el método de Wilson, método para construir IC a partir de la distribución binomial. Se ha elegido este método porque suele tener mejores resultados con muestras pequeñas [2].

La fórmula para el cálculo de IC a través del método de Wilson es

$$IC = \frac{\hat{p} + \frac{z^2}{2n} \pm z \sqrt{\frac{\hat{p}(1 - \hat{p})}{n} + \frac{z^2}{4n^2}}}{1 + \frac{z^2}{n}}$$

Por otro lado, el método de Wilson también se emplea para obtener el intervalo de confianza de los valores predictivos VPP y VPN en el caso de un estudio de cohortes. En el caso de un estudio de casos y controles, el intervalo de confianza se realiza a través de la propagación bayesana de los IC de la sensibilidad y especificidad [3]. En este último caso, sí que se comprueba que los límites inferior y superior del intervalo no sean menores que 0 o mayores que 1.

Para los intervalos de confianza de las razones de verosimiltud tanto positivas como negativas se ha utilizado el método de IC logarítmico [4]. La elección de este método se basa en que la distribución de las razones de verosimilitud son asimétricas y, al transformar la distribución a escala logarítmica, la distribución tiende a ser más simétrica y aproximada a la normal. Tras esto, se calcula el error estándar y se vuelve a convertir a la escala original.

$$
\text{IC}_{1-\alpha}(\text{LR}^-) =
\left[
\exp\left(\ln(\text{LR}^-) - z_{1-\alpha/2} \cdot SE_{\log}\right),
\exp\left(\ln(\text{LR}^-) + z_{1-\alpha/2} \cdot SE_{\log}\right)
\right]
$$

donde

$$SE_{\log} = \sqrt{\frac{1}{FN} - \frac{1}{N_{\text{enfermos}}} + \frac{1}{VN} - \frac{1}{N_{\text{sanos}}}}$$

Respecto al intervalo de confianza de los Odds Ratio Diagnósticos, el método utilizado es el método de transformación logaítmica de Woolf. 
Este proceso es bastante parecido metódicamente al explicado para las razones de verosimilitud. Al ser la distribución del OR asimétrica, se transforma a su logaritmo natural, donde la distribución es aproximadamente normal, se calcula el error estándar en esa escala logarítmica y finalmente aplica la función exponencial (exp) para volver a la escala original. Se ha utilizado este método frente a otros por su simplicidad computacional y aplicación directa.

$$
\text{IC}_{1-\alpha}(OR) = \left[ \exp\left(\log(OR) - z_{1-\alpha/2} \cdot SE_{\log OR}\right),\ \exp\left(\log(OR) + z_{1-\alpha/2} \cdot SE_{\log OR}\right) \right]
$$

donde $z$ es el valor crítico de la normal estándar para el nivel de confianza elegido ($z = 1{.}96$ para el 95%).

Por último, en el Índice de Youden no se calcula el intervalo de confianza (se proporcionan valores NA tanto en el límite inferior como en el superior) al no especificarlo directamente en el enunciado. Además, dado que el Youden depende de sensibilidad y especificidad, su IC requiere propagar la incertidumbre conjunta de ambos parámetros, no combinar simplemente sus intervalos individuales.

## Validación de argumentos y decisiones de implementación

### Mecanismos de validación de los argumentos

Antes de calcular cualquier indicador, la función desarrollada indicadores_diagnosticos() aplica dos controles: uno sobre los **argumentos obligatorios**, es decir, los cuatro recuentos de la tabla 2×2 , y otro sobre los **argumentos opcionales** (prevalencia y conf_level).

Los dos controles siguen la misma estrategia: detenerse en cuanto se detecta un error. Si una entrada no es válida, la ejecución se detiene con **stop**() y un mensaje que empieza por Error: y explica qué falla. Así se evita que una entrada inválida dé un resultado numérico aparentemente correcto o que el error aparezca más adelante como un fallo interno de R.

#### Control 1: los recuentos de la tabla 2×2

Este control comprueba que VP, FP, FN y VN pueden representar las frecuencias absolutas de una tabla de contingencia. Las comprobaciones se hacen en un orden fijo, de modo que cada una puede dar por correctas las anteriores.

**1.1. Que estén los cuatro recuentos.** Con missing() se comprueba que se han indicado los cuatro argumentos.

- Justificación estadística: una tabla 2×2 tiene cuatro celdas independientes. Sin totales marginales conocidos (totales bien por filas, o bien por columnas), ninguna se puede deducir de las demás, así que sin las cuatro no se puede estimar ningún indicador.

- Justificación computacional: en R, un argumento sin valor por defecto solo da error cuando se usa. Comprobarlo al principio evita que el fallo aparezca más adelante, en mitad de un cálculo, con un mensaje que no explica la causa.

**1.2. Que sean numéricos.** Los recuentos se agrupan en un vector y se comprueba que son numéricos.

- Justificación estadística: un recuento es una frecuencia de observaciones. Un valor de texto como "11" indica que los datos no se han preparado correctamente (por ejemplo, que se han leído de un fichero sin convertirlos), y no debe interpretarse como un número.

- Justificación computacional: la función rechaza el texto en lugar de convertirlo. Hacer la conversión ocultaría el problema y supondría decidir por el usuario cómo interpretar un dato que no ha llegado en el formato esperado. Los enteros de R (11L) son numéricos y se aceptan.

**1.3. Que no falten valores ni haya negativos.** Se rechazan los valores NA y los negativos.

- Justificación estadística: una celda con valor desconocido deja la tabla incompleta. Decidir qué hacer con ella (excluirla, imputarla…) corresponde al análisis previo, no a esta función. Un recuento negativo no tiene sentido, porque una frecuencia absoluta como mínimo vale 0.

- Justificación computacional: is.na() también detecta NaN, así que la misma comprobación cubre los valores perdidos y los resultados de operaciones indefinidas (por ejemplo, 0/0 al construir la tabla). Además, se comprueba antes que la condición de no negatividad: si no se hiciera así, la comparación NA \< 0 devolvería NA y if() fallaría con un error interno.

**1.4. Que sean enteros.** Se comprueba que el resto de dividir cada recuento entre 1 (%% 1) es 0.

- Justificación estadística: las celdas muestran frecuencias absolutas, así que deben ser números enteros. Un valor como 2,5 suele indicar que se ha pasado una proporción, un porcentaje o una media en lugar de un recuento. Si se aceptara, los intervalos de Wilson, que se basan en la distribución binomial y por tanto en un número entero de éxitos sobre n ensayos, se calcularían sobre una base que no tiene sentido.

- Justificación computacional: %% 1 funciona igual con los enteros de R y con los números decimales (double). Esta comprobación va después de la de tipo numérico porque %% no se puede aplicar a texto.

**1.5. Que la tabla no esté vacía (N \> 0).**

- Justificación estadística: sin observaciones no se puede estimar ningún indicador.

- Justificación computacional: con N = 0 todos los denominadores son 0 y la función devolvería solo NA o NaN. Se prefiere un error explícito a una tabla de resultados vacía.

**Qué se acepta a propósito: las celdas con valor 0 y las tablas sin enfermos.** El control rechaza las entradas que **no pueden ser** una tabla de contingencia, pero no las que son válidas y aportan poca información.

- Justificación estadística: un 0 en una celda es un resultado legítimo; por ejemplo, FP = 0 significa que no hubo falsos positivos. El intervalo de Wilson sigue estando definido con 0 éxitos, y esa es una de las razones para haberlo elegido frente al método de Wald. Una tabla sin enfermos también es válida: la especificidad se puede estimar aunque la sensibilidad no.

- Justificación computacional: rechazar estas tablas haría perder lo que sí se puede calcular. En su lugar, los bloques de cálculo comprueban cada denominador (por ejemplo, ic_wilson() devuelve NA si n = 0) y marcan como NA solo los indicadores que no se pueden estimar.

#### Control 2: los argumentos opcionales

**2.1. Prevalencia.** Si vale NULL (el valor por defecto), no se comprueba nada y la función calcula los valores predictivos directamente a partir de la tabla. Si se indica un valor, debe ser un único número, no ausente y en el intervalo abierto (0, 1).

- Justificación estadística: la prevalencia es una probabilidad, así que tiene que estar entre 0 y 1. Los extremos se excluyen porque harían que el ajuste por Bayes no tuviera sentido: con P = 0 el VPP es siempre 0, y con P = 1 es siempre 1, sea cual sea la sensibilidad y la especificidad de la prueba. Se exige un solo valor porque la función calcula los indicadores para una tabla y una población de destino. Un valor como 5 se rechaza porque probablemente sea un porcentaje, y el mensaje incluye un ejemplo del formato correcto (0,05).

- Justificación computacional: las condiciones se unen con \|\|, que deja de evaluar en cuanto una se cumple. El orden es: tipo, longitud, NA y rango. Así, la comparación de rango solo se hace con un único valor numérico ya comprobado. Con un vector, prevalencia \<= 0 daría varios valores lógicos y if() fallaría; con NA, daría NA y el error sería interno. Gracias al orden, los dos casos se detienen con el mensaje de la función.

**2.2. Nivel de confianza.** Si se pasa NULL de forma explícita, se usa 0,95. Después se exige un único valor numérico, no ausente y en el intervalo abierto (0, 1).

- Justificación estadística: el nivel de confianza es una probabilidad, la probabilidad de cobertura del intervalo. Los extremos se excluyen porque dan intervalos sin sentido: con 0 el intervalo tendría anchura nula y con 1 sería infinito.

- Justificación computacional: el valor crítico se calcula como qnorm(1 - (1 - conf_level) / 2). Con conf_level = 1 da qnorm(1) = Inf, y con conf_level = 0 da qnorm(0.5) = 0. Ninguno de los dos produce un intervalo útil, así que se rechazan antes de llegar a este cálculo. Sustituir NULL por 0,95 hace que pasar NULL equivalga a "usar el valor por defecto".

### Decisión de implementación.

#### Interpretación del parámetro de prevalencia

El parámetro clave para interpretar la tabla de contingencia 2×2 es la prevalencia, porque los datos introducidos reflejan el diseño del estudio del que proceden.

En un **estudio de cohortes**, los sujetos se reclutan sin saber si están enfermos. Por eso, la proporción de enfermos de la muestra es un estimador de la prevalencia real de la población.

En un **estudio de casos y controles**, en cambio, el investigador selecciona por separado a los enfermos y a los no enfermos. La proporción de enfermos de la muestra es entonces una decisión del diseño, no una característica de la población estudiada. Las medidas que dependen de la prevalencia, como el valor predictivo positivo (VPP) y el negativo (VPN), no pueden calcularse directamente a partir de la tabla y necesitan una prevalencia poblacional externa.

Por este motivo, que se indique o no el argumento prevalencia es lo que permite al algoritmo saber de qué tipo de estudio proceden los datos y, en consecuencia, cómo calcular los valores predictivos. La sensibilidad y la especificidad se calculan siempre igual, porque cada una se obtiene dentro de un solo grupo (enfermos o sanos) y no depende del diseño.

El pseudocódigo del algoritmo es el siguiente:

```         
Si la prevalencia no está informada como parámetro de la función

    entonces se supone que los datos proceden de un diseño de cohortes y

    la proporción muestral de enfermos se utiliza como estimador de la prevalencia

en caso contrario, sí está informada la prevalencia como parámetro de la función

    entonces se supone que los datos corresponden a un estudio de casos y controles con

    una prevalencia poblacional conocida.
```

## Pruebas realizadas y resultados obtenidos en R y Stata

Se han generado diferentes pruebas y comparado los resultados bajo ambas implementaciones, R y Stata y contrastado con un artículo científico con resultados publicados.

### Resultados con tabla dada por la práctica

La primera prueba es la prueba obligatoria encontrada en la propia práctica

Tabla de resultados entre R y Stata (IC 95%; VP = 11, FP = 34, FN = 2, VN = 294)

| Indicador | Estimación (R) | IC inf (R) | IC sup (R) | Estimación (Stata) | IC inf (Stata) | IC sup (Stata) |
|:----------|----------:|----------:|----------:|----------:|----------:|----------:|
| Sensibilidad (Se) | 0.8462 | 0.5777 | 0.9567 | 0.8462 | 0.5777 | 0.9567 |
| Especificidad (Sp) | 0.8963 | 0.8586 | 0.9249 | 0.8963 | 0.8586 | 0.9249 |
| VPP | 0.2444 | 0.1424 | 0.3867 | 0.2444 | 0.1424 | 0.3867 |
| VPN | 0.9932 | 0.9757 | 0.9981 | 0.9932 | 0.9757 | 0.9981 |
| Razón de verosimilitud positiva (LR+) | 8.1629 | 5.5063 | 12.1011 | 8.1629 | 5.5063 | 12.1011 |
| Razón de verosimilitud negativa (LR−) | 0.1716 | 0.0479 | 0.6145 | 0.1716 | 0.0479 | 0.6145 |
| Odds ratio (OR) | 47.5588 | 10.1155 | 223.6026 | 47.5588 | 10.1155 | 223.6026 |
| Índice de Youden (J) | 0.7425 | — | — | 0.7425 | — | — |

Ejecución en R

``` r
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294)
```

Ejecución en Stata

``` stata
 indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294)
```

### Resultados según artículo Studies for the evaluation of diagnostic tests

Los resultados obtenidos son los descritos en Hoyer, A., & Zapf, A. (2021) [1], quienes, al evaluar la capacidad diagnóstica de la HbA1c para detectar diabetes tipo 2, obtuvieron una sensibilidad del 69,6 % (IC del 95 %: 60,5–77,4 %) y una especificidad del 95,1 % (IC del 95 %: 92,8–96,7 %). Asimismo, los valores predictivos positivo y negativo fueron del 76,5 % (IC del 95 %: 67,3–83,7 %) y del 93,2 % (IC del 95 %: 90,6–95,1 %), respectivamente. Esta segunda prueba permite comprobar que los resultados coinciden con los esperados.

Tabla de resultados entre R y Stata (IC 95%; VP = 78, FP = 24, FN = 34, VN = 465)

| Indicador | Estimación (R) | IC inf (R) | IC sup (R) | Estimación (Stata) | IC inf (Stata) | IC sup (Stata) |
|:----------|----------:|----------:|----------:|----------:|----------:|----------:|
| Sensibilidad (Se) | 0.6964 | 0.6059 | 0.7739 | 0.6964 | 0.6059 | 0.7739 |
| Especificidad (Sp) | 0.9509 | 0.9280 | 0.9668 | 0.9509 | 0.9280 | 0.9668 |
| VPP | 0.7647 | 0.6737 | 0.8365 | 0.7647 | 0.6737 | 0.8365 |
| VPN | 0.9319 | 0.9063 | 0.9508 | 0.9319 | 0.9063 | 0.9508 |
| Razón de verosimilitud positiva (LR+) | 14.1897 | 9.4279 | 21.3567 | 14.1897 | 9.4279 | 21.3567 |
| Razón de verosimilitud negativa (LR−) | 0.3192 | 0.2410 | 0.4229 | 0.3192 | 0.2410 | 0.4229 |
| Odds ratio (OR) | 44.4485 | 25.0129 | 78.9861 | 44.4485 | 25.0129 | 78.9861 |
| Índice de Youden (J) | 0.6473 | — | — | 0.6473 | — | — |

Ejecución en R

``` r
indicadores_diagnosticos(VP = 78, FP = 24, FN = 34, VN = 465)
```

Ejecución en Stata

``` stata
 indicadores_diagnosticos, vp(78) fp(24) fn(34) vn(465)
```

### Resultados con valores de frecuencia o conteo 0

La tercera prueba presenta un comportamiento diferente. En este caso, se introducen valores de entrada iguales a 0, que son válidos, pero que provocan divisiones por cero al calcular determinadas métricas. Como consecuencia, el programa devuelve valores `NA` tanto para las estimaciones puntuales como para los límites de sus correspondientes intervalos de confianza.

Tabla de resultados entre R y Stata (IC 95%; VP = 0, FP = 20, FN = 0, VN = 80)

| Indicador | Estimación (R) | IC inf (R) | IC sup (R) | Estimación (Stata) | IC inf (Stata) | IC sup (Stata) |
|:----------|----------:|----------:|----------:|----------:|----------:|----------:|
| Sensibilidad (Se) | — | — | — | — | — | — |
| Especificidad (Sp) | 0.8000 | 0.7112 | 0.8666 | 0.8000 | 0.7112 | 0.8666 |
| VPP | 0.0000 | 0.0000 | 0.1611 | 0.0000 | 0.0000 | 0.1611 |
| VPN | 1.0000 | 0.9542 | 1.0000 | 1.0000 | 0.9542 | 1.0000 |
| Razón de verosimilitud positiva (LR+) | — | — | — | — | — | — |
| Razón de verosimilitud negativa (LR−) | — | — | — | — | — | — |
| Odds ratio (OR) | — | — | — | — | — | — |
| Índice de Youden (J) | — | — | — | — | — | — |

Ejecución en R

``` r
indicadores_diagnosticos(VP = 0, FP = 20, FN = 0, VN = 80)
```

``` stata
indicadores_diagnosticos, vp(0) fp(20) fn(0) vn(80)
```

### Resultados con validación de parámetros

Se hacen varias comprobaciones para evaluar el comportamiento del programa en los casos límite. Algunos de estos ejemplos son la falta de un parámetro de entrada, indicar un parámetro no válido (no numérico positivo) o indicar una prevalencia o un nivel de confianza incorrecta (valor menos que 0 o mayor que 1).

| Comando en R | Resultado en R | Comando en Stata | Resultado en Stata |
|:-----------------|:------------------|:-----------------|:-----------------|
| `indicadores_diagnosticos(VP = 5, FP = 17, FN = 10)` | Error: Se deben proporcionar los 4 recuentos de la tabla 2x2 (VP, FP, FN, VN). | `indicadores_diagnosticos, vp(5) fp(17) fn(10)` | option vn() required |
| `indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, prevalencia = 2)` | Error: La prevalencia debe ser un valor numérico entre 0 y 1 (ejemplo: 0.05 para un 5%). | `indicadores_diagnosticos, vp(5) fp(34) fn(2) vn(294) prevalencia(2)` | Error: La prevalencia debe ser numerica y estar estrictamente entre 0 y 1. |
| `indicadores_diagnosticos(VP = 11, FP = -34, FN = 2, VN = 294)` | Error: Los recuentos no pueden contener valores nulos (NA) ni números negativos. | `indicadores_diagnosticos, vp(11) fp(-34) fn(2) vn(294)` | Error: Los recuentos no pueden ser negativos. r(198); |
| `indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, conf_level = 90)` | Error: El nivel de confianza (conf_level) debe ser un valor numérico entre 0 y 1 (ejemplo: 0.95 para un 95%). | `indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294) conf_level(90)` | Error: El nivel de confianza debe estar entre 0 y 1. |
| `indicadores_diagnosticos(VP = "rojo", FP = 20, FN = 5, VN = 80)` | Error: Todos los argumentos (VP, FP, FN, VN) deben ser valores numéricos individuales. | `indicadores_diagnosticos, vp("rojo") fp(20) fn(5) vn(80)` | option vp() invalid |

Ejecución en R

``` r
indicadores_diagnosticos(VP = 5, FP = 17, FN = 10)
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, prevalencia=2)
indicadores_diagnosticos(VP = 11, FP = -34, FN = 2, VN = 294)
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, conf_level=90)
indicadores_diagnosticos(VP = "rojo", FP = 20, FN = 5, VN = 80)
```

Ejecución en Stata

``` stata
indicadores_diagnosticos, vp(5) fp(17) fn(10)
indicadores_diagnosticos, vp(5) fp(34) fn(2) vn(294) prevalencia(2)
indicadores_diagnosticos, vp(11) fp(-34) fn(2) vn(294)
indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294) conf_level(90)
indicadores_diagnosticos, vp("rojo") fp(20) fn(5) vn(80)
```

### Resultados con uso de parámetros opcionales

Por último, se hacen otras pruebas para demostrar el correcto funcionamiento del programa al insertar los parámetros opcionales. Estos parámetros pueden ser la prevalencia (si estamos ante un estudio de casos y controles) o un nivel de confianza distinto al 95% (parámetro por defecto).

#### Prevalencia de 20%

Tabla de resultados entre R y Stata (IC 95%; VP = 11, FP = 34, FN = 2, VN = 294, prevalencia = 0.2)

| Indicador | Estimación (R) | IC inf (R) | IC sup (R) | Estimación (Stata) | IC inf (Stata) | IC sup (Stata) |
|:----------|----------:|----------:|----------:|----------:|----------:|----------:|
| Sensibilidad (Se) | 0.8462 | 0.5777 | 0.9567 | 0.8462 | 0.5777 | 0.9567 |
| Especificidad (Sp) | 0.8963 | 0.8586 | 0.9249 | 0.8963 | 0.8586 | 0.9249 |
| VPP (ajustado por Bayes) | 0.6711 | 0.5053 | 0.7610 | 0.6711 | 0.5053 | 0.7610 |
| VPN (ajustado por Bayes) | 0.9589 | 0.8905 | 0.9884 | 0.9589 | 0.8905 | 0.9884 |
| Razón de verosimilitud positiva (LR+) | 8.1629 | 5.5063 | 12.1011 | 8.1629 | 5.5063 | 12.1011 |
| Razón de verosimilitud negativa (LR−) | 0.1716 | 0.0479 | 0.6145 | 0.1716 | 0.0479 | 0.6145 |
| Odds ratio (OR) | 47.5588 | 10.1155 | 223.6026 | 47.5588 | 10.1155 | 223.6026 |
| Índice de Youden (J) | 0.7425 | — | — | 0.7425 | — | — |

Ejecución en R

``` r
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, prevalencia=0.2)
```

Ejecución en Stata

``` stata
indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294) prevalencia(0.2)
```

#### IC al 90%

Tabla de resultados entre R y Stata (IC 90%; VP = 11, FP = 34, FN = 2, VN = 294)

| Indicador | Estimación (R) | IC inf (R) | IC sup (R) | Estimación (Stata) | IC inf (Stata) | IC sup (Stata) |
|:----------|----------:|----------:|----------:|----------:|----------:|----------:|
| Sensibilidad (Se) | 0.8462 | 0.6253 | 0.9477 | 0.8462 | 0.6253 | 0.9477 |
| Especificidad (Sp) | 0.8963 | 0.8653 | 0.9209 | 0.8963 | 0.8653 | 0.9209 |
| VPP | 0.2444 | 0.1556 | 0.3623 | 0.2444 | 0.1556 | 0.3623 |
| VPN | 0.9932 | 0.9798 | 0.9978 | 0.9932 | 0.9798 | 0.9978 |
| Razón de verosimilitud positiva (LR+) | 8.1629 | 5.8661 | 11.3589 | 8.1629 | 5.8661 | 11.3589 |
| Razón de verosimilitud negativa (LR−) | 0.1716 | 0.0589 | 0.5006 | 0.1716 | 0.0589 | 0.5006 |
| Odds ratio (OR) | 47.5588 | 12.9737 | 174.3402 | 47.5588 | 12.9737 | 174.3402 |
| Índice de Youden (J) | 0.7425 | — | — | 0.7425 | — | — |

Ejecución en R

``` r
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, conf_level=0.90)
```

Ejecución en Stata

``` stata
indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294) conf_level(0.90)
```

## Referencias externas para la validación de resultados

Prueba del artículo: [1] Hoyer, A., & Zapf, A. (2021). Studies for the evaluation of diagnostic tests: part 28 of a series on evaluation of scientific publications. Deutsches Ärzteblatt International, 118(33-34), 555.

## Incidencias técnicas

Las incidencias técnicas durante el desarrollo del proyecto han sido escasas.

Por un lado, en la parte de programación de R contábamos con el apoyo de la guía para la creación de paquetes de R proporcionada en clase y los posibles problemas a la hora de crear el paquete, pudieron ser resueltos en clase presencialmente.

Por otro lado, la parte de Stata sí nos resultó más difícil debido a que es un lenguaje de programación algo desconocido. Así, hubo partes del proceso en la que tuvimos que recurrir al apoyo de herramientas de inteligencia artificial para resolver aquellos aspectos técnicos que impedían el avance.

## Organización del trabajo

El trabajo se ha realizado en grupo y conjuntamente en todos sus apartados.

Se optó por una organización en bloques con revisiones por el resto de miembros del grupo. Es decir, cada miembro asumió inicialmente una parte del desarrollo pero todas las partes fueron revisadas y contrastadas por el resto del grupo antes de integrarse. De este modo, todos los miembros participaron en el conjunto del trabajo, aunque el desarrollo inicial de cada bloque estuviera repartido.

Para coordinar el desarrollo se utilizó GitHub como repositorio remoto compartido. El flujo de trabajo consistía en realizar *commits* ante un nuevo avance para subir los cambios y la posterior revisión del *commit* del resto de miembros del grupo.

## Referencias para la redacción de la memoria

[2] Pepe, M. S. (2003). The statistical evaluation of medical tests for classification and prediction. Oxford university press.

[3] Brown, L. D., Cai, T. T., & DasGupta, A. (2001). Interval estimation for a binomial proportion. Statistical science, 101-117.

[4] Simel, D. L., Samsa, G. P., & Matchar, D. B. (1991). Likelihood ratios with confidence: sample size estimation for diagnostic test studies. Journal of clinical epidemiology, 44(8), 763-770.
