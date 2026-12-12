* Práctica II - Software para la Gestión de Bases de Datos (UCM)
* Grupo 1 - Comprobación del paquete de Stata
* Miembros del grupo y usuarios de GitHub:
* Alba Diez Santos (Albadisan), Camilo Andrés Escobar Sarmiento (camiloescobra00),
* Miguel Ángel Mesas Uzal (ma01ucm), Paula Hernández Villa (paulahdezvilla),
* Daniel Mateos Gómez (danmateo03) y Lucía Romera Pascual (LuciaRomera-2004).

version 16.0
set more off

* Instalación desde GitHub (ejecutar preferentemente en una sesión nueva).
* replace permite actualizar el paquete si ya estaba instalado.
net install indicadores_diagnosticos, from("https://raw.githubusercontent.com/LuciaRomera-2004/epimediologiadual/master/stata/") replace
discard
which indicadores_diagnosticos

* Contador de comprobaciones que no cumplen el resultado esperado.
local fallos = 0
tempname clinico articulo ajustado nivel limite

* 1. Prueba obligatoria (IC del 95% por defecto).
display as text "--- 1. Caso clínico obligatorio ---"
indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294)
* Guardar la matriz antes de que otros comandos sobrescriban r().
matrix `clinico' = r(resultados)
return list

* 2. Prueba procedente de un artículo científico.
* Hoyer, A., y Zapf, A. (2021). Studies for the Evaluation of Diagnostic Tests.
* Dtsch Arztebl Int, 118(33-34), 555-560.
* https://doi.org/10.3238/arztebl.m2021.0224
* Punto de corte de HbA1c del 6.5%.
display as text "--- 2. Caso del artículo de Hoyer y Zapf ---"
indicadores_diagnosticos, vp(78) fp(24) fn(34) vn(465)
matrix `articulo' = r(resultados)
* Comparar las estimaciones con la precisión publicada en el artículo.
* Se = 69.6%; Sp = 95.1%; VPP = 76.5%; VPN = 93.2%; J = 0.647.
if abs(round(100*`articulo'[1,1], .1)-69.6) < 1e-8 & ///
   abs(round(100*`articulo'[2,1], .1)-95.1) < 1e-8 & ///
   abs(round(100*`articulo'[3,1], .1)-76.5) < 1e-8 & ///
   abs(round(100*`articulo'[4,1], .1)-93.2) < 1e-8 & ///
   abs(round(`articulo'[8,1], .001)-.647) < 1e-8 {
    display as result "OK: estimaciones coincidentes con el artículo."
}
else {
    display as error "FALLO: discrepancia con el artículo."
    local fallos = `fallos' + 1
}

* 3. Falta de un parámetro de entrada (error esperado).
* capture noisily muestra el error sin detener el do-file.
* _rc contiene el código de retorno; 198 indica sintaxis/argumento inválido.
display as text "--- 3. Falta el argumento VN ---"
capture noisily indicadores_diagnosticos, vp(5) fp(17) fn(10)
local rc = _rc
if `rc' == 198 {
    display as result "OK: error controlado (r(198))."
}
else {
    display as error "FALLO: se esperaba r(198); obtenido r(`rc')."
    local fallos = `fallos' + 1
}

* 4. Prevalencia poblacional del 20% (opción válida).
display as text "--- 4. Prevalencia = 0.2 ---"
indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294) prevalencia(0.2)
matrix `ajustado' = r(resultados)
* Verificar el ajuste de los dos valores predictivos mediante Bayes.
local vpp_ref = ((11/13)*.2)/((11/13)*.2+(34/328)*.8)
local vpn_ref = ((294/328)*.8)/((2/13)*.2+(294/328)*.8)
if abs(`ajustado'[3,1]-`vpp_ref') < 1e-8 & ///
   abs(`ajustado'[4,1]-`vpn_ref') < 1e-8 {
    display as result "OK: VPP y VPN ajustados correctamente."
}
else {
    display as error "FALLO: valores predictivos ajustados."
    local fallos = `fallos' + 1
}

* 5. Prevalencia incorrecta (error esperado).
display as text "--- 5. Prevalencia = 2 (inválida) ---"
capture noisily indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294) prevalencia(2)
local rc = _rc
if `rc' == 198 {
    display as result "OK: error controlado (r(198))."
}
else {
    display as error "FALLO: se esperaba r(198); obtenido r(`rc')."
    local fallos = `fallos' + 1
}

* 6. Recuento negativo (error esperado).
display as text "--- 6. FP = -34 (inválido) ---"
capture noisily indicadores_diagnosticos, vp(11) fp(-34) fn(2) vn(294)
local rc = _rc
if `rc' == 198 {
    display as result "OK: error controlado (r(198))."
}
else {
    display as error "FALLO: se esperaba r(198); obtenido r(`rc')."
    local fallos = `fallos' + 1
}

* 7. Nivel de confianza del 90%, en lugar del 95% por defecto.
display as text "--- 7. Nivel de confianza = 0.90 ---"
indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294) conf_level(0.90)
matrix `nivel' = r(resultados)
* Las estimaciones no cambian y los IC calculados son más estrechos.
forvalues i = 1/8 {
    if !(abs(`nivel'[`i',1]-`clinico'[`i',1]) < 1e-8) {
        display as error "FALLO: cambió la estimación de la fila `i'."
        local fallos = `fallos' + 1
    }
}
forvalues i = 1/7 {
    if missing(`nivel'[`i',2], `nivel'[`i',3]) | ///
       `nivel'[`i',2] <= `clinico'[`i',2] | ///
       `nivel'[`i',3] >= `clinico'[`i',3] {
        display as error "FALLO: IC del 90% en la fila `i'."
        local fallos = `fallos' + 1
    }
}

* 8. Nivel de confianza incorrecto (error esperado).
display as text "--- 8. Nivel de confianza = 90 (inválido) ---"
capture noisily indicadores_diagnosticos, vp(11) fp(34) fn(2) vn(294) conf_level(90)
local rc = _rc
if `rc' == 198 {
    display as result "OK: error controlado (r(198))."
}
else {
    display as error "FALLO: se esperaba r(198); obtenido r(`rc')."
    local fallos = `fallos' + 1
}

* 9. Denominadores nulos: no hay enfermos en la muestra.
* Los resultados no definidos se representan con . en Stata y NA en R.
display as text "--- 9. VP = FN = 0 (sin enfermos) ---"
indicadores_diagnosticos, vp(0) fp(20) fn(0) vn(80)
matrix `limite' = r(resultados)
* Se, LR+, LR-, OR y J no están definidos; tampoco sus IC.
foreach i in 1 5 6 7 8 {
    forvalues j = 1/3 {
        if `limite'[`i',`j'] != . {
            display as error "FALLO: se esperaba un valor perdido en (`i',`j')."
            local fallos = `fallos' + 1
        }
    }
}
* Sp = 0.8, VPP = 0 y VPN = 1 sí están definidos.
if abs(`limite'[2,1]-.8) < 1e-8 & `limite'[3,1] == 0 & `limite'[4,1] == 1 {
    display as result "OK: estimaciones definidas correctas."
}
else {
    display as error "FALLO: estimaciones definidas del caso límite."
    local fallos = `fallos' + 1
}

* 10. Argumento de entrada de tipo carácter (error esperado).
display as text "--- 10. VP = rojo (inválido) ---"
capture noisily indicadores_diagnosticos, vp(rojo) fp(20) fn(5) vn(80)
local rc = _rc
if `rc' == 198 {
    display as result "OK: error controlado (r(198))."
}
else {
    display as error "FALLO: se esperaba r(198); obtenido r(`rc')."
    local fallos = `fallos' + 1
}

* 11. Validación independiente del caso clínico obligatorio.
* Bloque adicional: comandos nativos de Stata (no utilizan nuestro paquete).
* Comparar después de redondear a cuatro decimales, como exige el enunciado.
* Referencias: help ci; help epitab.
* https://www.stata.com/links/stata-basics/odds-ratio-calculator/
display as text "--- 11. Validación independiente: caso clínico ---"

* Wilson para sensibilidad, especificidad, VPP y VPN.
* Cada pareja contiene el denominador y el número de éxitos.
local n 13 328 45 296
local x 11 294 11 294
forvalues i = 1/4 {
    local ni : word `i' of `n'
    local xi : word `i' of `x'
    cii proportions `ni' `xi', wilson level(95)
    if round(`clinico'[`i',1], .0001) == round(`xi'/`ni', .0001) & ///
       round(`clinico'[`i',2], .0001) == round(r(lb), .0001) & ///
       round(`clinico'[`i',3], .0001) == round(r(ub), .0001) {
        display as result "OK: proporción e IC de Wilson, fila `i'."
    }
    else {
        display as error "FALLO: proporción o IC de Wilson, fila `i'."
        local fallos = `fallos' + 1
    }
}

* LR+: razón de proporciones de positivos entre enfermos y sanos.
* LR-: razón de proporciones de negativos entre enfermos y sanos.
* csi recibe las celdas por filas: eventos y no eventos,
* cada una con los dos grupos (enfermos y sanos).
csi 11 34 2 294, level(95)
if round(`clinico'[5,1], .0001) == round(r(rr), .0001) & ///
   round(`clinico'[5,2], .0001) == round(r(lb_rr), .0001) & ///
   round(`clinico'[5,3], .0001) == round(r(ub_rr), .0001) {
    display as result "OK: LR+ e IC."
}
else {
    display as error "FALLO: LR+ o IC."
    local fallos = `fallos' + 1
}
csi 2 294 11 34, level(95)
if round(`clinico'[6,1], .0001) == round(r(rr), .0001) & ///
   round(`clinico'[6,2], .0001) == round(r(lb_rr), .0001) & ///
   round(`clinico'[6,3], .0001) == round(r(ub_rr), .0001) {
    display as result "OK: LR- e IC."
}
else {
    display as error "FALLO: LR- o IC."
    local fallos = `fallos' + 1
}

* OR e IC de Woolf (orden de cci: VP, FN, FP, VN).
cci 11 2 34 294, woolf level(95)
if round(`clinico'[7,1], .0001) == round(r(or), .0001) & ///
   round(`clinico'[7,2], .0001) == round(r(lb_or), .0001) & ///
   round(`clinico'[7,3], .0001) == round(r(ub_or), .0001) {
    display as result "OK: OR e IC de Woolf."
}
else {
    display as error "FALLO: OR o IC de Woolf."
    local fallos = `fallos' + 1
}

* Youden: comprobación directa mediante las proporciones de referencia.
if round(`clinico'[8,1], .0001) == round(11/13+294/328-1, .0001) & ///
   `clinico'[8,2] == . & `clinico'[8,3] == . {
    display as result "OK: índice de Youden (sin IC)."
}
else {
    display as error "FALLO: índice de Youden."
    local fallos = `fallos' + 1
}

* Resumen final. Los errores previstos no cuentan como fallos.
display as text "----------------------------------------"
if `fallos' == 0 {
    display as result "Todas las comprobaciones realizadas han sido satisfactorias."
}
else {
    display as error "Comprobaciones con discrepancias: `fallos'."
    exit 9
}
