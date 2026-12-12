*! version 0.2.0
* Practica II - Software para la Gestion de Bases de Datos (UCM)
* Autores: Camilo Escobar, Alba Diez, Lucia Romero, Daniel Mateos, Paula Hernandez,
* Miguel Angel Mesas
* Uso: indicadores_diagnosticos VP FP FN VN
* IC del 95%: Wilson para proporciones; aproximacion logaritmica para LR y OR.
* Los resultados no definidos se representan mediante . (equivalente a NA en R).

program define indicadores_diagnosticos, rclass
    version 16.0

    * --- 1. VALIDACION DE ARGUMENTOS ---
    * Se requieren exactamente cuatro recuentos, en el orden VP FP FN VN.
    local nargs : word count `0'
    if `nargs' != 4 {
        display as error "Uso: indicadores_diagnosticos VP FP FN VN"
        exit 198
    }
    args vp fp fn vn

    * Comprobar que cada recuento es numerico, no perdido, entero y no negativo.
    * real() devuelve un valor perdido si el texto no representa un numero.
    foreach v in vp fp fn vn {
        local valor = real(`"``v''"')
        if missing(`valor') | `valor' < 0 | `valor' != floor(`valor') {
            display as error "Error: los recuentos deben ser enteros no negativos y no perdidos."
            exit 198
        }
        local `v' = `valor'
    }

    * Totales marginales: denominadores de los indicadores diagnosticos.
    local enfermos = `vp' + `fn'
    local sanos = `fp' + `vn'
    local positivos = `vp' + `fp'
    local negativos = `fn' + `vn'
    local N = `enfermos' + `sanos'

    if `N' == 0 {
        display as error "Error: el total de la muestra debe ser mayor que cero."
        exit 198
    }

    * --- 2. PREPARACION DE RESULTADOS ---
    * Matriz: 8 indicadores x 3 columnas (estimacion, limite inferior y superior).
    * Inicializar a perdido evita divisiones por cero y logaritmos no definidos.
    * tempname evita crear escalares/matrices permanentes en la sesion del usuario.
    tempname M z ee
    matrix `M' = J(8, 3, .)
    matrix rownames `M' = SE SP VPP VPN LRplus LRneg OR Youden
    matrix colnames `M' = Estimacion IC_inf_95 IC_sup_95
    scalar `z' = invnormal(0.975)

    * --- 3. RENDIMIENTO DIAGNOSTICO ---
    * cii proportions recibe el total de ensayos y el numero de exitos.
    * Se usa Wilson, igual que en R. Los limites quedan en r(lb) y r(ub).
    * Se guardan antes de ejecutar otro comando que pueda modificar r().

    * Sensibilidad: probabilidad de prueba positiva entre los enfermos.
    if `enfermos' > 0 {
        quietly cii proportions `enfermos' `vp', wilson level(95)
        matrix `M'[1,1] = `vp' / `enfermos'
        matrix `M'[1,2] = max(0, r(lb))
        matrix `M'[1,3] = min(1, r(ub))
    }

    * Especificidad: probabilidad de prueba negativa entre los sanos.
    if `sanos' > 0 {
        quietly cii proportions `sanos' `vn', wilson level(95)
        matrix `M'[2,1] = `vn' / `sanos'
        matrix `M'[2,2] = max(0, r(lb))
        matrix `M'[2,3] = min(1, r(ub))
    }

    * --- 4. CAPACIDAD PREDICTIVA ---
    * VPP: probabilidad de enfermedad entre quienes dan positivo.
    if `positivos' > 0 {
        quietly cii proportions `positivos' `vp', wilson level(95)
        matrix `M'[3,1] = `vp' / `positivos'
        matrix `M'[3,2] = max(0, r(lb))
        matrix `M'[3,3] = min(1, r(ub))
    }

    * VPN: probabilidad de ausencia de enfermedad entre quienes dan negativo.
    if `negativos' > 0 {
        quietly cii proportions `negativos' `vn', wilson level(95)
        matrix `M'[4,1] = `vn' / `negativos'
        matrix `M'[4,2] = max(0, r(lb))
        matrix `M'[4,3] = min(1, r(ub))
    }

    * --- 5. RAZONES DE VEROSIMILITUD ---
    * LR+ = SE / (1-SP); LR- = (1-SE) / SP.
    * Ambas requieren enfermos y sanos. Si el denominador es cero,
    * se devuelve . en lugar de infinito (politica del codigo R aportado).
    if `enfermos' > 0 & `sanos' > 0 {
        if `fp' > 0 {
            matrix `M'[5,1] = `M'[1,1] / (1 - `M'[2,1])
        }
        if `vn' > 0 {
            matrix `M'[6,1] = (1 - `M'[1,1]) / `M'[2,1]
        }
    }

    * IC opcionales de LR: aproximacion normal en escala logaritmica.
    * Solo se calculan si las celdas necesarias son positivas y LR > 0.
    if `vp' > 0 & `fp' > 0 & !missing(`M'[5,1]) & `M'[5,1] > 0 {
        scalar `ee' = sqrt(1/`vp' - 1/`enfermos' + 1/`fp' - 1/`sanos')
        matrix `M'[5,2] = exp(ln(`M'[5,1]) - `z'*`ee')
        matrix `M'[5,3] = exp(ln(`M'[5,1]) + `z'*`ee')
    }
    if `fn' > 0 & `vn' > 0 & !missing(`M'[6,1]) & `M'[6,1] > 0 {
        scalar `ee' = sqrt(1/`fn' - 1/`enfermos' + 1/`vn' - 1/`sanos')
        matrix `M'[6,2] = exp(ln(`M'[6,1]) - `z'*`ee')
        matrix `M'[6,3] = exp(ln(`M'[6,1]) + `z'*`ee')
    }

    * --- 6. ODDS RATIO DIAGNOSTICO ---
    * OR = (VP*VN)/(FP*FN): cociente de productos cruzados.
    * Si el denominador es cero, no se aplica correccion de continuidad.
    if `fp' > 0 & `fn' > 0 {
        matrix `M'[7,1] = (`vp'*`vn') / (`fp'*`fn')
    }

    * IC de Woolf: requiere que las cuatro celdas sean estrictamente positivas.
    * Se calcula en escala logaritmica y se retransforma con exp().
    if `vp' > 0 & `fp' > 0 & `fn' > 0 & `vn' > 0 {
        scalar `ee' = sqrt(1/`vp' + 1/`fp' + 1/`fn' + 1/`vn')
        matrix `M'[7,2] = exp(ln(`M'[7,1]) - `z'*`ee')
        matrix `M'[7,3] = exp(ln(`M'[7,1]) + `z'*`ee')
    }

    * --- 7. INDICE DE YOUDEN ---
    * J = SE + SP - 1. Rango [-1,1]. No se exige un IC en el enunciado.
    * No se suman los limites Wilson: ello no garantiza cobertura del 95%.
    if `enfermos' > 0 & `sanos' > 0 {
        matrix `M'[8,1] = `M'[1,1] + `M'[2,1] - 1
    }

    * --- 8. PRESENTACION Y DEVOLUCION DE RESULTADOS ---
    * Mostrar cuatro decimales sin modificar la precision interna de la matriz.
    display as text "Tabla 2x2: VP=`vp' FP=`fp' FN=`fn' VN=`vn' (N=`N')"
    display as text "IC 95%: Wilson (proporciones), logaritmico (LR y OR)"
    matlist `M', format(%12.4f)
    display as text ". = resultado no disponible o IC no calculado"

    * rclass permite recuperar la matriz y las estimaciones en otros scripts.
    return scalar N = `N'
    return scalar SE = `M'[1,1]
    return scalar SP = `M'[2,1]
    return scalar VPP = `M'[3,1]
    return scalar VPN = `M'[4,1]
    return scalar LRplus = `M'[5,1]
    return scalar LRneg = `M'[6,1]
    return scalar OR = `M'[7,1]
    return scalar Youden = `M'[8,1]
    return matrix resultados = `M'
end
