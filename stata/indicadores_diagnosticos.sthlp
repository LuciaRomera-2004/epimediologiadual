
{smcl}
{* Version 0.2.0}

{title:Indicadores diagnosticos y medidas de asociacion}

{p 4 4 2}
{bf:indicadores_diagnosticos} - Calculo de indicadores
epidemiologicos a partir de una tabla de contingencia 2x2.

{title:Sintaxis}

{p 8 8 2}
{cmd:indicadores_diagnosticos} {it:VP FP FN VN}

{title:Descripcion}

{p 4 4 2}
El comando calcula indicadores de rendimiento diagnostico,
capacidad predictiva y asociacion diagnostica a partir de
los cuatro recuentos de una tabla de contingencia 2x2.

{p 4 4 2}
No requiere una base de datos previamente cargada.

{title:Argumentos}

{p 4 8 2}
{bf:VP}: Numero de verdaderos positivos.

{p 4 8 2}
{bf:FP}: Numero de falsos positivos.

{p 4 8 2}
{bf:FN}: Numero de falsos negativos.

{p 4 8 2}
{bf:VN}: Numero de verdaderos negativos.

{p 4 4 2}
Los cuatro argumentos son obligatorios y deben introducirse
en el orden indicado.

{title:Tabla de contingencia}

{p 4 4 2}
La tabla de contingencia se organiza de la siguiente manera:

{asis}
                       Enfermo (D+)    Sano (D-)

    Prueba positiva         VP             FP
    Prueba negativa         FN             VN
{smcl}

{title:Indicadores calculados}

{p 4 8 2}
{bf:Sensibilidad (SE):}
Probabilidad de obtener un resultado positivo en un enfermo.

{p 8 8 2}
SE = VP / (VP + FN)

{p 4 8 2}
{bf:Especificidad (SP):}
Probabilidad de obtener un resultado negativo en un sano.

{p 8 8 2}
SP = VN / (VN + FP)

{p 4 8 2}
{bf:Valor predictivo positivo (VPP):}
Probabilidad de estar enfermo dado un resultado positivo.

{p 8 8 2}
VPP = VP / (VP + FP)

{p 4 8 2}
{bf:Valor predictivo negativo (VPN):}
Probabilidad de estar sano dado un resultado negativo.

{p 8 8 2}
VPN = VN / (VN + FN)

{p 4 8 2}
{bf:Razon de verosimilitud positiva (LR+):}
Cociente entre la probabilidad de obtener un resultado
positivo en enfermos y en sanos.

{p 8 8 2}
LR+ = SE / (1 - SP)

{p 4 8 2}
{bf:Razon de verosimilitud negativa (LR-):}
Cociente entre la probabilidad de obtener un resultado
negativo en enfermos y en sanos.

{p 8 8 2}
LR- = (1 - SE) / SP

{p 4 8 2}
{bf:Odds ratio diagnostico (OR):}
Medida de asociacion entre el resultado de la prueba
diagnostica y el estado real de enfermedad.

{p 8 8 2}
OR = (VP * VN) / (FP * FN)

{p 4 8 2}
{bf:Indice de Youden (J):}
Medida de la capacidad de discriminacion de la prueba.

{p 8 8 2}
J = SE + SP - 1

{p 4 4 2}
El indice de Youden toma valores entre -1 y 1.

{title:Metodos estadisticos}

{p 4 8 2}
{bf:Sensibilidad, especificidad, VPP y VPN:}
Los intervalos de confianza del 95% se calculan mediante
el metodo de Wilson, utilizando el comando
{help ci:cii proportions} con la opcion wilson.

{p 4 8 2}
{bf:Razones de verosimilitud:}
Los intervalos de confianza del 95% se calculan mediante
una aproximacion normal en escala logaritmica.

{p 4 8 2}
{bf:Odds ratio diagnostico:}
El intervalo de confianza del 95% se calcula mediante
el metodo de Woolf, utilizando una aproximacion normal
en escala logaritmica.

{p 4 8 2}
{bf:Indice de Youden:}
Se proporciona exclusivamente la estimacion puntual.

{p 4 4 2}
El nivel de confianza es fijo e igual al 95%.
Los valores predictivos se calculan directamente a partir
de los recuentos de la tabla, sin ajuste por prevalencia
poblacional externa.

{title:Validacion de argumentos}

{p 4 4 2}
El comando comprueba que:

{p 8 12 2}
- Se introducen exactamente cuatro argumentos.

{p 8 12 2}
- Todos los argumentos son numericos.

{p 8 12 2}
- Los recuentos son numeros enteros no negativos.

{p 8 12 2}
- No existen valores perdidos.

{p 8 12 2}
- El tamano total de la muestra es mayor que cero.

{p 4 4 2}
Si alguna de estas condiciones no se cumple, el comando
muestra un mensaje de error y finaliza con el codigo 198.

{title:Tratamiento de casos limite}

{p 4 4 2}
Se permiten recuentos iguales a cero, siempre que
el tamano total de la muestra sea mayor que cero.

{p 4 4 2}
Cuando el denominador de un indicador es cero,
el resultado se representa mediante un valor perdido (.).

{p 4 4 2}
Las razones de verosimilitud y el indice de Youden
requieren la presencia de enfermos y sanos.

{p 4 4 2}
El intervalo de confianza de LR+ requiere que VP y FP
sean positivos. El intervalo de LR- requiere que FN y VN
sean positivos.

{p 4 4 2}
El intervalo de confianza de la odds ratio requiere
que las cuatro celdas sean estrictamente positivas.

{p 4 4 2}
No se aplica ninguna correccion de continuidad a las
celdas de la tabla.

{p 4 4 2}
El simbolo (.) identifica los resultados no disponibles
o los intervalos de confianza no calculados.

{title:Presentacion de resultados}

{p 4 4 2}
Los resultados se muestran en una matriz de ocho filas
y tres columnas:

{p 8 12 2}
- Estimacion: estimacion puntual.

{p 8 12 2}
- IC_inf_95: limite inferior del intervalo de confianza.

{p 8 12 2}
- IC_sup_95: limite superior del intervalo de confianza.

{p 4 4 2}
Los resultados se muestran con cuatro decimales,
sin modificar la precision interna de los calculos.

{title:Resultados almacenados}

{p 4 4 2}
{cmd:indicadores_diagnosticos} almacena los siguientes
resultados en r():

{col 5}{bf:Escalares}
{col 9}{cmd:r(N)}{col 28}Tamano total de la muestra
{col 9}{cmd:r(SE)}{col 28}Sensibilidad
{col 9}{cmd:r(SP)}{col 28}Especificidad
{col 9}{cmd:r(VPP)}{col 28}Valor predictivo positivo
{col 9}{cmd:r(VPN)}{col 28}Valor predictivo negativo
{col 9}{cmd:r(LRplus)}{col 28}Razon de verosimilitud positiva
{col 9}{cmd:r(LRneg)}{col 28}Razon de verosimilitud negativa
{col 9}{cmd:r(OR)}{col 28}Odds ratio diagnostico
{col 9}{cmd:r(Youden)}{col 28}Indice de Youden

{col 5}{bf:Matrices}
{col 9}{cmd:r(resultados)}{col 28}Matriz completa de resultados

{title:Ejemplos}

{p 4 4 2}
Caso clinico obligatorio de la Practica II:

{phang2}{cmd:. indicadores_diagnosticos 11 34 2 294}

{p 4 4 2}
Consultar los resultados almacenados:

{phang2}{cmd:. return list}

{p 4 4 2}
Recuperar la sensibilidad:

{phang2}{cmd:. display r(SE)}

{p 4 4 2}
Guardar la matriz completa de resultados:

{phang2}{cmd:. matrix resultados = r(resultados)}

{phang2}{cmd:. matlist resultados, format(%12.4f)}

{p 4 4 2}
Ejemplo de error controlado:

{phang2}{cmd:. indicadores_diagnosticos -11 34 2 294}

{title:Requisitos}

{p 4 4 2}
El programa declara compatibilidad con Stata 16.0.
No requiere paquetes estadisticos adicionales.

{title:Autores}

{p 4 4 2}
[Camilo Escobar, Alba Diez, Paula Hernandez, Daniel Mateos, Miguel Angel Mesas, Lucia Romera]

{p 4 4 2}
Master en Bioestadistica.
Universidad Complutense de Madrid (UCM).

{p 4 4 2}
Practica II - Software para la Gestion de Bases de Datos.

{title:Repositorio de GitHub}

{p 4 4 2}
{browse "https://github.com/LuciaRomera-2004/epimediologiadual"}

{title:Vease tambien}

{p 4 4 2}
{help ci}, {help return}, {help matrix}, {help matlist}
