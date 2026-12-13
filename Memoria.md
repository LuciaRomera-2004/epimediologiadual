---
---
---

# Memoria epimediologiadual

**`epimediologiadual`** es un paquete de R desarrollado para el cálculo, evaluación y análisis estadístico de **indicadores epidemiológicos y de rendimiento diagnóstico** a partir de tablas de contingencia 2x2.

El proyecto forma parte de la **Práctica II de la asignatura Software para la Gestión de Bases de Datos (SGBD 2026/2027)** y proporciona una herramienta dual (R + Stata) reproducible, documentada e instalable directamente desde un repositorio público de GitHub.

## Fundamentos estadísticos [2]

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

Para los intervalos de confianza de las razones de verosimiltud tanto positivas como negativas se ha utilizado el método de IC logarítmico [4]. La elección de este método se basa en que la distribución de las razones de verosimilitud son asimétricas y, al transformar la distribución a escala logarítimca, la distribución tiende a ser más simétrica y aproximada a la normal. Tras esto, se calcula el error estándar y se vuelve a convertir a la escala original.

$$
\text{IC}_{95\%}(\text{LR}^-) =
\left[
\exp\left(\ln(\text{LR}^-) - z \cdot SE_{\log}\right),
\exp\left(\ln(\text{LR}^-) + z \cdot SE_{\log}\right)
\right]
$$

donde

$$SE_{\log} = \sqrt{\frac{1}{FN} - \frac{1}{N_{\text{enfermos}}} + \frac{1}{VN} - \frac{1}{N_{\text{sanos}}}}$$

Respecto al intervalo de confianza de los Odds Ratio Diagnósticos, el método utilizado es el método de transformación logaítmica de Woolf. Este proceso es bastante parecido metódicamente al explicado para las razones de verosimilitud. Al ser la distribución del OR asimétrica, se transforma a su logaritmo natural, donde la distribución es aproximadamente normal, se calcula el error estándar en esa escala logarítmica y finalmente aplica la función exponencial (exp) para volver a la escala original. Se ha utilizado este método frente a otros por su simplicidad computacional y aplicación directa.

$$IC_{95\%}(OR) = \left[ \exp\left(\log(OR) - z \cdot SE_{\log OR}\right),\ \exp\left(\log(OR) + z \cdot SE_{\log OR}\right) \right]$$

donde $z$ es el valor crítico de la normal estándar para el nivel de confianza elegido ($z = 1{.}96$ para el 95%).

Por último, en el Índice de Youden no se calcula el intervalo de confianza (se proporcionan valores NA tanto en el límite inferior como en el superior) al no especificarlo directamente en el enunciado. Además, dado que el Youden depende de sensibilidad y especificidad, su IC requiere propagar la incertidumbre conjunta de ambos parámetros, no combinar simplemente sus intervalos individuales.


## Decisiones de implementación

A partir de los datos introducidos para la formación de la tabla de contingencia 2x2, el parámetro clave es la prevalencia de tal forma que los datos deben reflejar el diseño del estudio. En un estudio de cohortes, se recluta a los sujetos sin saber si están enfermos, y la propia proporción de enfermos de la muestra se convierte en estimador de la prevalencia real. En cambio, en un estudio de casos y controles, la proporción de enfermos de la muestra es una decisión del diseño y no una característica de la población de estudio. En base a esta consideración, la introducción de la prevalencia en el uso del algoritmo es la que determina si el algoritmo puede inferir que se encuentra con los datos procedentes de un estudio de cohortes o de un estudio de casos y controles.

La decisión principal se ajusta a este pseudo-código

Si la **prevalencia no está informada como parámetro** de la función

entonces se supone que los datos proceden de un diseño de cohortes y

la proporción muestral de enfermos se utiliza como estimador de la prevalencia

en caso contrario, **sí está informada la prevalencia como parámetro** de la función

entonces se supone que los datos corresponden a un estudio de casos y controles con

una prevalencia poblacional conocida.

## Pruebas realizadas

HE COGIDO ESTO DE GRUPO1_COMPROBACION.R, IMAGINO QUE EN STATA ESTA IGUAL PERO NO LO HE MIRADO

En ambas implementaciones se han realizado varias pruebas para comprobar que los métodos estadísticos utilizados son correctos y válidos.

NOTA: Se adjunta el código de cada prueba implementado en R.

La primera prueba es la prueba obligatoria encontrada en la práctica:

```r
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294)
```

La segunda es una prueba sacada de un artículo científico, con la que podemos comprobar que los resultados son los correctos:

```r
indicadores_diagnosticos(VP = 78, FP = 24, FN = 34, VN = 465)
```

Los resultados obtenidos son los descritos en Hoyer, A., & Zapf, A. (2021) [1], quienes, al evaluar la capacidad diagnóstica de la HbA1c para detectar diabetes tipo 2, obtuvieron una sensibilidad del 69,6 % (IC del 95 %: 60,5–77,4 %) y una especificidad del 95,1 % (IC del 95 %: 92,8–96,7 %). Asimismo, los valores predictivos positivo y negativo fueron del 76,5 % (IC del 95 %: 67,3–83,7 %) y del 93,2 % (IC del 95 %: 90,6–95,1 %), respectivamente.

La tercera prueba presenta un comportamiento diferente. En este caso, se introducen valores de entrada iguales a 0, que son válidos, pero que provocan divisiones por cero al calcular determinadas métricas. Como consecuencia, el programa devuelve valores `NA` tanto para las estimaciones puntuales como para los límites de sus correspondientes intervalos de confianza.

```r
indicadores_diagnosticos(VP = 0, FP = 20, FN = 0, VN = 80)
```

Además, se hacen varias comprobaciones para evaluar el comportamiento del programa en los casos límite. Algunos de estos ejemplos son la falta de un parámetro de entrada, indicar un parámetro no válido (no numérico positivo) o indicar una prevalencia o un nivel de confianza incorrecta (valor menos que 0 o mayor que 1).

```r
indicadores_diagnosticos(VP = 5, FP = 17, FN = 10)
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, prevalencia=2)
indicadores_diagnosticos(VP = 11, FP = -34, FN = 2, VN = 294)
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, conf_level=90)
indicadores_diagnosticos(VP = "rojo", FP = 20, FN = 5, VN = 80)
```

Por último, se hacen otras pruebas para demostrar el correcto funcionamiento del programa al insertar los parámetros opcionales. Estos parámetros pueden ser la prevalencia (si estamos ante un estudio de casos y controles) o un nivel de confianza distinto al 5% (parámetro por defecto).

```r
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, prevalencia=0.2)
indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, conf_level=0.90)
```

## Comprobación de resultados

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
