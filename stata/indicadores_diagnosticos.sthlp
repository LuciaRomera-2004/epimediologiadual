{smcl}
{* Version 0.3.0}
{title:Indicadores diagnosticos y medidas de asociacion}

{p 4 4 2}
{bf:indicadores_diagnosticos} - Indicadores epidemiologicos a partir de una tabla 2x2.

{title:Sintaxis}

{p 8 8 2}
{cmd:indicadores_diagnosticos}{cmd:,}
{opt vp(#)} {opt fp(#)} {opt fn(#)} {opt vn(#)}
[{opt prevalencia(#)} {opt conf_level(#)}]

{title:Descripcion}

{p 4 4 2}
Calcula ocho indicadores de rendimiento diagnostico y asociacion. No necesita una base de datos cargada.

{title:Argumentos y opciones}

{phang}{opt vp(#)}: Verdaderos positivos (obligatorio).

{phang}{opt fp(#)}: Falsos positivos (obligatorio).

{phang}{opt fn(#)}: Falsos negativos (obligatorio).

{phang}{opt vn(#)}: Verdaderos negativos (obligatorio).

{phang}{opt prevalencia(#)}: Prevalencia poblacional, estrictamente entre 0 y 1. Si se omite, se calculan los valores predictivos muestrales. Si se indica, se ajustan mediante Bayes.

{phang}{opt conf_level(#)}: Nivel de confianza en proporcion, estrictamente entre 0 y 1. Por defecto, 0.95.

{title:Tabla de contingencia}

{asis}
                       Enfermo (D+)    Sano (D-)
    Prueba positiva         VP             FP
    Prueba negativa         FN             VN
{smcl}

{title:Indicadores y metodos estadisticos}

{phang}{bf:Sensibilidad (Se)} = VP/(VP+FN).

{phang}{bf:Especificidad (Sp)} = VN/(VN+FP).

{phang}{bf:VPP muestral} = VP/(VP+FP).

{phang}{bf:VPN muestral} = VN/(VN+FN).

{phang}{bf:LR+} = Se/(1-Sp).

{phang}{bf:LR-} = (1-Se)/Sp.

{phang}{bf:OR diagnostico} = (VP*VN)/(FP*FN).

{phang}{bf:Youden (J)} = Se+Sp-1. Solo se proporciona estimacion puntual.

{p 4 4 2}
Los IC de las cuatro proporciones muestrales se calculan con la formula de Wilson. Los IC de LR+ y LR- se calculan por aproximacion normal en escala logaritmica; para la OR se utiliza el metodo de Woolf.

{title:Ajuste por prevalencia poblacional}

{p 4 4 2}
Si p es la prevalencia poblacional, se aplican las formulas:

{p 8 8 2}VPP = Se*p / (Se*p + (1-Sp)*(1-p)).

{p 8 8 2}VPN = Sp*(1-p) / ((1-Se)*p + Sp*(1-p)).

{p 4 4 2}
Los limites ajustados se obtienen propagando los limites inferiores y superiores marginales de Wilson de Se y Sp, tratando p como fija. Son aproximaciones y no garantizan la cobertura nominal solicitada; no incorporan incertidumbre sobre p. Se conserva este procedimiento por concordancia con la implementacion actual de R.

{title:Validacion y casos limite}

{p 4 4 2}
Los cuatro recuentos deben ser numericos, enteros, no negativos y no perdidos. La suma total debe ser positiva y representable. Las opciones invalidas generan un error controlado.

{p 4 4 2}
Los denominadores nulos producen valores perdidos (.). Se permiten celdas iguales a cero. No se aplica correccion de continuidad. LR+ y LR- requieren ambos grupos de enfermedad; sus IC requieren VP y FP positivos, o FN y VN positivos, respectivamente. El IC de OR requiere las cuatro celdas positivas. Los valores predictivos ajustados necesitan ambos grupos. Los limites aproximados ajustados pueden estar disponibles aunque la estimacion puntual sea indefinida. El IC de Youden no se calcula.

{title:Resultados almacenados}

{p 4 4 2}
La matriz de ocho filas y tres columnas (Estimacion, IC_Inf, IC_Sup) se muestra con cuatro decimales. El formato de salida no aplica un redondeo explicito a los resultados almacenados. Las filas, en orden, son Sensibilidad, Especificidad, VPP, VPN, LR_positivo, LR_negativo, Odds_Ratio y Youden.

{col 5}{bf:Escalares}
{col 9}{cmd:r(sensibilidad)}{col 32}Sensibilidad
{col 9}{cmd:r(especificidad)}{col 32}Especificidad
{col 9}{cmd:r(vpp)}{col 32}VPP
{col 9}{cmd:r(vpn)}{col 32}VPN
{col 9}{cmd:r(lr_pos)}{col 32}LR+
{col 9}{cmd:r(lr_neg)}{col 32}LR-
{col 9}{cmd:r(or)}{col 32}Odds ratio
{col 9}{cmd:r(youden)}{col 32}Indice de Youden
{col 9}{cmd:r(N)}{col 32}Tamano total
{col 9}{cmd:r(conf_level)}{col 32}Nivel de confianza
{col 9}{cmd:r(prevalencia)}{col 32}Prevalencia; (.) si se omite

{col 5}{bf:Matriz}
{col 9}{cmd:r(resultados)}{col 32}Matriz completa de indicadores

{title:Ejemplos}

{phang2}{cmd:. indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294)}

{phang2}{cmd:. return list}

{phang2}{cmd:. display r(sensibilidad)}

{phang2}{cmd:. matrix M = r(resultados)}

{phang2}{cmd:. matlist M, format(%12.4f)}

{phang2}{cmd:. indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294) prevalencia(0.05) conf_level(0.99)}

{p 4 4 2}Ejemplos de entradas invalidas (ejecutar por separado):

{phang2}{cmd:. indicadores_diagnosticos, vp(-11) fp(34) fn(2) vn(294)}

{phang2}{cmd:. indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294) prevalencia(-1)}

{phang2}{cmd:. indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294) conf_level(1.5)}

{title:Requisitos}

{p 4 4 2}El programa declara version 16.0 de Stata. No requiere paquetes adicionales.

{title:Autores}

{p 4 4 2}Alba Diez Santos (Albadisan), Camilo Andres Escobar Sarmiento (camiloescobra00), Miguel Angel Mesas Uzal (ma01ucm), Paula Hernandez Villa (paulahdezvilla), Daniel Mateos Gomez (danmateo03) y Lucia Romera Pascual (LuciaRomera-2004).

{p 4 4 2}Master en Bioestadistica, Universidad Complutense de Madrid. Practica II de Software para la Gestion de Bases de Datos.

{title:Repositorio}

{p 4 4 2}{browse "https://github.com/LuciaRomera-2004/epimediologiadual"}

{title:Vease tambien}

{p 4 4 2}{help return}, {help matrix}, {help matlist}, {help ci}
