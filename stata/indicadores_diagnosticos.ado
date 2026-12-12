*! version 0.3.0
* Practica II - Software para la Gestion de Bases de Datos (UCM)
* Autores: Alba Diez Santos (Albadisan), Camilo Andres Escobar Sarmiento (camiloescobra00),
* Miguel Angel Mesas Uzal (ma01ucm), Paula Hernandez Villa (paulahdezvilla),
* Daniel Mateos Gomez (danmateo03), Lucia Romera Pascual (LuciaRomera-2004).
* Uso: indicadores_diagnosticos, vp(#) fp(#) fn(#) vn(#)
* Opciones: prevalencia(#) conf_level(#)
* IC de Wilson para proporciones; aproximacion logaritmica para LR y OR.
* Limites Bayes: propagacion de limites marginales; cobertura nominal no garantizada.
* Resultados no definidos: . (NA en R).

program define indicadores_diagnosticos, rclass

    version 16.0

    syntax , VP(real) FP(real) FN(real) VN(real) ///
        [PREVALencia(string) CONF_level(real 0.95)]

    * --------------------------------------------------
    * 1. VALIDACION DE ARGUMENTOS OBLIGATORIOS
    * --------------------------------------------------

    * syntax crea macros locales en minusculas, aunque las opciones se
    * declaren en mayusculas para exigir el nombre completo.
    foreach x in vp fp fn vn {
        if missing(``x'') {
            display as error "Error: Los recuentos no pueden ser valores perdidos."
            exit 198
        }

        if ``x'' < 0 {
            display as error "Error: Los recuentos no pueden ser negativos."
            exit 198
        }

        if ``x'' != floor(``x'') {
            display as error "Error: Los recuentos deben ser enteros."
            exit 198
        }
    }

    local N = `vp' + `fp' + `fn' + `vn'

    if missing(`N') | `N' <= 0 {
        display as error "Error: El total de la muestra debe ser positivo y representable."
        exit 198
    }

    * --------------------------------------------------
    * 2. VALIDACION DE ARGUMENTOS OPCIONALES
    * --------------------------------------------------

    * Usar -1 solo como marcador interno cuando se omite la opcion.
    * Si el usuario introduce -1, debe rechazarse, igual que en R.
    if `"`prevalencia'"' == "" {
        local prevalencia = -1
    }
    else {
        local prevalencia = real(`"`prevalencia'"')
        if missing(`prevalencia') | `prevalencia' <= 0 | `prevalencia' >= 1 {
            display as error "Error: La prevalencia debe ser numerica y estar estrictamente entre 0 y 1."
            exit 198
        }
    }

    if missing(`conf_level') | `conf_level' <= 0 | `conf_level' >= 1 {
        display as error "Error: El nivel de confianza debe estar entre 0 y 1."
        exit 198
    }

    * --------------------------------------------------
    * 3. PARAMETROS Y FUNCIONES AUXILIARES
    * --------------------------------------------------

    * Cuantil normal equivalente, calculado por la cola inferior.
    local z = -invnormal((1 - `conf_level')/2)

    * Totales
    local total_enfermos = `vp' + `fn'
    local total_sanos    = `vn' + `fp'
    local total_pos      = `vp' + `fp'
    local total_neg      = `vn' + `fn'

    * --------------------------------------------------
    * 4. A. RENDIMIENTO DIAGNOSTICO
    * --------------------------------------------------

    * Sensibilidad
    local sens = .
    local sens_inf = .
    local sens_sup = .

    if `total_enfermos' > 0 {

        local sens = `vp'/`total_enfermos'

        local denom = 1 + (`z'^2/`total_enfermos')

        local centro = (`sens' + (`z'^2/(2*`total_enfermos')))/`denom'

        local margen = (`z'*sqrt( ///
            (`sens'*(1-`sens')/`total_enfermos') + ///
            (`z'^2/(4*`total_enfermos'^2)) ///
        ))/`denom'

        local sens_inf = max(0, `centro'-`margen')
        local sens_sup = min(1, `centro'+`margen')
    }

    * Especificidad
    local espec = .
    local espec_inf = .
    local espec_sup = .

    if `total_sanos' > 0 {

        local espec = `vn'/`total_sanos'

        local denom = 1 + (`z'^2/`total_sanos')

        local centro = (`espec' + (`z'^2/(2*`total_sanos')))/`denom'

        local margen = (`z'*sqrt( ///
            (`espec'*(1-`espec')/`total_sanos') + ///
            (`z'^2/(4*`total_sanos'^2)) ///
        ))/`denom'

        local espec_inf = max(0, `centro'-`margen')
        local espec_sup = min(1, `centro'+`margen')
    }

    * --------------------------------------------------
    * 4. B. CAPACIDAD PREDICTIVA (VPP Y VPN)
    * --------------------------------------------------

    local vpp = .
    local vpp_inf = .
    local vpp_sup = .

    local vpn = .
    local vpn_inf = .
    local vpn_sup = .

    if `prevalencia' == -1 {

        * VPP muestral
        if `total_pos' > 0 {

            local vpp = `vp'/`total_pos'

            local denom = 1 + (`z'^2/`total_pos')

            local centro = (`vpp' + (`z'^2/(2*`total_pos')))/`denom'

            local margen = (`z'*sqrt( ///
                (`vpp'*(1-`vpp')/`total_pos') + ///
                (`z'^2/(4*`total_pos'^2)) ///
            ))/`denom'

            local vpp_inf = max(0, `centro'-`margen')
            local vpp_sup = min(1, `centro'+`margen')
        }

        * VPN muestral
        if `total_neg' > 0 {

            local vpn = `vn'/`total_neg'

            local denom = 1 + (`z'^2/`total_neg')

            local centro = (`vpn' + (`z'^2/(2*`total_neg')))/`denom'

            local margen = (`z'*sqrt( ///
                (`vpn'*(1-`vpn')/`total_neg') + ///
                (`z'^2/(4*`total_neg'^2)) ///
            ))/`denom'

            local vpn_inf = max(0, `centro'-`margen')
            local vpn_sup = min(1, `centro'+`margen')
        }
    }

    else {

        * VPP y VPN ajustados mediante Bayes

        if `total_enfermos' > 0 & `total_sanos' > 0 {

            local prev = `prevalencia'

            local denom_vpp = ///
                (`sens'*`prev') + ///
                ((1-`espec')*(1-`prev'))

            if `denom_vpp' > 0 {
                local vpp = (`sens'*`prev')/`denom_vpp'
            }

            local denom_vpn = ///
                ((1-`sens')*`prev') + ///
                (`espec'*(1-`prev'))

            if `denom_vpn' > 0 {
                local vpn = (`espec'*(1-`prev'))/`denom_vpn'
            }

            * IC del VPP ajustado
            local vpp_inf = ///
                (`sens_inf'*`prev') / ///
                ((`sens_inf'*`prev') + ///
                ((1-`espec_inf')*(1-`prev')))

            local vpp_sup = ///
                (`sens_sup'*`prev') / ///
                ((`sens_sup'*`prev') + ///
                ((1-`espec_sup')*(1-`prev')))

            if !missing(`vpp_inf') local vpp_inf = max(0, `vpp_inf')
            if !missing(`vpp_sup') local vpp_sup = min(1, `vpp_sup')

            * IC del VPN ajustado
            local vpn_inf = ///
                (`espec_inf'*(1-`prev')) / ///
                (((1-`sens_inf')*`prev') + ///
                (`espec_inf'*(1-`prev')))

            local vpn_sup = ///
                (`espec_sup'*(1-`prev')) / ///
                (((1-`sens_sup')*`prev') + ///
                (`espec_sup'*(1-`prev')))

            if !missing(`vpn_inf') local vpn_inf = max(0, `vpn_inf')
            if !missing(`vpn_sup') local vpn_sup = min(1, `vpn_sup')
        }
    }

    * --------------------------------------------------
    * 4. C. RAZONES DE VEROSIMILITUD
    * --------------------------------------------------

    local lr_pos = .
    local lr_pos_inf = .
    local lr_pos_sup = .

    if `total_enfermos' > 0 & `total_sanos' > 0 {

        if `espec' < 1 {
            local lr_pos = `sens'/(1-`espec')
        }

        if `vp' > 0 & `fp' > 0 & `lr_pos' < . {

            local se_log = sqrt( ///
                (1/`vp') - (1/`total_enfermos') + ///
                (1/`fp') - (1/`total_sanos') ///
            )

            local lr_pos_inf = exp(ln(`lr_pos')-`z'*`se_log')
            local lr_pos_sup = exp(ln(`lr_pos')+`z'*`se_log')
        }
    }

    local lr_neg = .
    local lr_neg_inf = .
    local lr_neg_sup = .

    if `total_enfermos' > 0 & `total_sanos' > 0 {

        if `espec' > 0 {
            local lr_neg = (1-`sens')/`espec'
        }

        if `fn' > 0 & `vn' > 0 & `lr_neg' < . {

            local se_log = sqrt( ///
                (1/`fn') - (1/`total_enfermos') + ///
                (1/`vn') - (1/`total_sanos') ///
            )

            local lr_neg_inf = exp(ln(`lr_neg')-`z'*`se_log')
            local lr_neg_sup = exp(ln(`lr_neg')+`z'*`se_log')
        }
    }

    * --------------------------------------------------
    * 4. D. ODDS RATIO DIAGNOSTICO
    * --------------------------------------------------

    local or = .
    local or_inf = .
    local or_sup = .

    if `fp'*`fn' > 0 {

        local or = (`vp'*`vn')/(`fp'*`fn')

        if `vp' > 0 & `fp' > 0 & `fn' > 0 & `vn' > 0 {

            local se_log_or = sqrt( ///
                (1/`vp') + (1/`fp') + ///
                (1/`fn') + (1/`vn') ///
            )

            local or_inf = exp(ln(`or')-`z'*`se_log_or')
            local or_sup = exp(ln(`or')+`z'*`se_log_or')
        }
    }

    * --------------------------------------------------
    * 4. E. INDICE DE YOUDEN
    * --------------------------------------------------

    local youden = .
    * R devuelve NA en los limites de Youden; el enunciado solo exige J.
    * Sumar los limites marginales de Wilson no garantiza cobertura nominal.

    if `sens' < . & `espec' < . {

        local youden = `sens'+`espec'-1

    }

    * --------------------------------------------------
    * 5. FORMATO DE SALIDA
    * --------------------------------------------------

    * Informar del nivel de confianza y del tipo de valores predictivos.
    local pct = 100*`conf_level'
    display as text "Tabla 2x2: VP=`vp' FP=`fp' FN=`fn' VN=`vn' (N=`N')"
    display as text "Nivel de confianza: " as result %9.4g `pct' as text "%"
    if `prevalencia' != -1 {
        display as text "VPP y VPN ajustados por Bayes; prevalencia = " as result `prevalencia'
        display as text "Limites ajustados: aproximacion sin cobertura nominal garantizada."
    }
    else {
        display as text "VPP y VPN muestrales."
    }

    * Matriz temporal: no sobrescribe matrices de la sesion del usuario.
    tempname M
    matrix `M' = ( ///
        `sens', `sens_inf', `sens_sup' \ ///
        `espec', `espec_inf', `espec_sup' \ ///
        `vpp', `vpp_inf', `vpp_sup' \ ///
        `vpn', `vpn_inf', `vpn_sup' \ ///
        `lr_pos', `lr_pos_inf', `lr_pos_sup' \ ///
        `lr_neg', `lr_neg_inf', `lr_neg_sup' \ ///
        `or', `or_inf', `or_sup' \ ///
        `youden', ., . ///
    )

    matrix rownames `M' = ///
        Sensibilidad Especificidad VPP VPN LR_positivo ///
        LR_negativo Odds_Ratio Youden

    matrix colnames `M' = ///
        Estimacion IC_Inf IC_Sup

    * Mostrar cuatro decimales sin redondear los resultados almacenados.
    matlist `M', format(%12.4f)
    display as text ". = resultado no disponible o IC no calculado"

    * Devolver resultados para otros comandos
    return scalar sensibilidad = `sens'
    return scalar especificidad = `espec'
    return scalar vpp = `vpp'
    return scalar vpn = `vpn'
    return scalar lr_pos = `lr_pos'
    return scalar lr_neg = `lr_neg'
    return scalar or = `or'
    return scalar youden = `youden'
    return scalar N = `N'
    return scalar conf_level = `conf_level'
    return scalar prevalencia = cond(`prevalencia' == -1, ., `prevalencia')
    return matrix resultados = `M'

end
