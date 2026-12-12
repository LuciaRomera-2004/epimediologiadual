---
---
---

# Memoria epimediologiadual

**`epimediologiadual`** es un paquete de R desarrollado para el cálculo, evaluación y análisis estadístico de **indicadores epidemiológicos y de rendimiento diagnóstico** a partir de tablas de contingencia 2x2.

El proyecto forma parte de la **Práctica II de la asignatura Software para la Gestión de Bases de Datos (SGBD 2026/2027)** y proporciona una herramienta dual (R + Stata) reproducible, documentada e instalable directamente desde un repositorio público de GitHub.

## Fundamentos estadísticos

Una prueba diagnóstica clasifica a los sujetos en dos grupos, unos con prueba positiva que diagnostica enfermos y otros con prueba negativa que diagnostica como no enfermos. La prueba se considera válida cuando realiza esta clasificación con pocos errores, comparándola con una prueba de referencia o 'patrón oro' (gold standard) que es un criterio aceptado como medida válida de la enfermedad.

Los resultados de las pruebas diagnósticas se presentan en forma de tabla (denominada de contingencia) que enfrenta los resultados obtenidos por la prueba diagnóstica contra los resultados de referencia

La nueva prueba tiene dos posibles resultados: positivo (+) o negativo (−). Los sujetos con la condición de interés se indican como estándar de referencia (+), y los sujetos sin la condición de interés se indican como estándar de referencia (−).

| Prueba diagnóstica | Estándar de referencia: Condición presente (+) | Estándar de referencia: Condición ausente (−) |
|:--------------------|:------------------------:|:------------------------:|
| **+** | TP | FP |
| **−** | FN | TN |
| **Total** | TP+FN | FP+TN |

Donde:

- **TP** = número de sujetos con resultado verdadero positivo
  - La prueba da **positivo (+)** y el sujeto **realmente tiene** la condición de interés (estándar de referencia `+`).
- **FP** = número de sujetos con resultado falso positivo
  - La prueba da **positivo (+)**, pero el sujeto **no tiene** la condición de interés (estándar de referencia `−`).
- **TN** = número de sujetos con resultado verdadero negativo
  - La prueba da **negativo (−)** y el sujeto **realmente no tiene** la condición de interés (estándar de referencia `−`).
- **FN** = número de sujetos con resultado falso negativo
  - La prueba da **negativo (−)**, pero el sujeto **sí tiene** la condición de interés (estándar de referencia `+`).

### Validez de una prueba diagnóstica: Sensibilidad y Especificidad

Una prueba diagnóstica es tanto más válida cuanto menos FP y FN obtenga. La capacidad diagnóstica de la prueba se evalúa con los índices de sensibilidad y especificidad, que son dos probabilidades condicionadas.

- La Sensibilidad (Se) es la proporción de enfermos que presentan prueba positiva, es decir proporción de TP en los enfermos Se = TP/(TP+FN). Indica la capacidad de la prueba para detectar la enfermedad en sujetos enfermos.

- Su complementario 1- Sensibilidad (1-Se), es la proporción de enfermos con prueba negativa, proporción de FN en los enfermos , 1-Se = TN/ (TP+FN).

- La Especificidad (Sp) es la proporción de no enfermos que presentan prueba negativa, o proporción de TN en los no enfermos : Sp = TN/(TN+FP). Indica la capacidad de la prueba para descartar la enfermedad en no enfermos.

- Su complementario, 1- Especificidad (1-Sp) , es la proporción de no enfermos con prueba positiva, o proporcion de FP en los no enfermos.

### Comportamiento de una prueba diagnóstica: valores predictivos

Cuando una prueba diagnóstica se usa en diferentes contextos clínicos, se conoce el resultado de la prueba (positiva o negativa) y a paftir de esa información se quiere conocer las posibilidades que tiene el sujeto de presentar o no la enfermedad. Para ello, es necesario conocer los valores predictivos de una prueba diagnóstica.

- El valor predictivo positivo (VPP) es la proporción de enfermos en el total de resultados positivos VPP = TP/(TP+FP). Indica la probabilidad de que una persona con un resultado positivo tenga en realidad la enfermedad.

- El complementario del VPP (1-VPP) es la proporción de no enfermos en el total de prueba positiva.

- El valor predictivo negativo (VPN) es la proporción de no enfermos en el total de resultados negativos: VPN = VN/(VN+FN). Indica la probablidad de que una persona con un resultado negativo no tenga en realidad la enfermedad.

- El complementario del VPN (1-VPN) es la proporción de enfermos en el total de prueba negativa.

- La prevalencia (P) es la proporción de enfermos respecto al total.

### Razones de verosimilitud

Las razones de verosimilitud (Likelihood ratios, LR) para positivos (RVP) y para negativos (RVN) también valoran la validez o exactitud diagnóstica de una prueba, con la ventaja de relacionar en una sola medida la sensibilidad y la especificidad.

- Razón de verosimilitud para positivos (RVP) o de un resultado positivo Es la razón de proporciones de prueba positiva entre los enfermos y los no enfermos.

- Razón de verosimilitud para negativos (RVN) o de un resultado negativo Es la razón de proporciones de prueba negativa entre los enfermos y los no enfermos.

### Asociación diagnóstica: Odds ratio diagnóstico (DOR)

El **odds ratio diagnóstico** (*Diagnostic Odds Ratio*, DOR u OR) mide la potencia global de discriminación de la prueba: expresa cuántas veces es más probable obtener un resultado positivo en sujetos con la condición frente a sujetos sin ella (o, de forma equivalente, el producto de las razones de verosimilitud LRP / LRN.

### Índice de Youden (J)

El **índice de Youden** (o estadístico J de Youden, 1950) es una medida resumen unidimensional que combina la sensibilidad y la especificidad.

La formulación corresponde a J = Se + Sp -1, ofreciendo un resultado ideal cuando J = 1 como una prueba perfecta y J= 0 como una prueba inútil.

## Métodos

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

## Comprobación de resultados

## Referencias externas

## Incidencias técnicas

## Organización del trabajo
