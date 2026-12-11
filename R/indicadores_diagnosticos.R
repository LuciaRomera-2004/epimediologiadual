#' Cálculo de indicadores diagnósticos y medidas de asociación (2x2)
#'
#' Esta función recibe los 4 recuentos de una tabla de contingencia 2x2 (VP, FP, FN, VN)
#' y calcula la Sensibilidad, Especificidad, VPP, VPN, Razones de Verosimilitud (LR+, LR-),
#' Odds Ratio diagnóstico (OR) e Índice de Youden (J), junto con sus intervalos de confianza.
#' Permite ajustar opcionalmente el VPP y VPN según la prevalencia poblacional (Teorema de Bayes)
#' y modificar el nivel de confianza de los intervalos (95% por defecto).
#'
#' @param VP Número de verdaderos positivos (entero >= 0).
#' @param FP Número de falsos positivos (entero >= 0).
#' @param FN Número de falsos negativos (entero >= 0).
#' @param VN Número de verdaderos negativos (entero >= 0).
#' @param prevalencia Opcional. Valor numérico entre 0 y 1 con la prevalencia poblacional.
#'   Si es \code{NULL} (por defecto), los VPP y VPN se calculan directamente a partir de la muestra 2x2.
#'   Si se proporciona un valor, se aplica el Teorema de Bayes para calcular VPP y VPN ajustados.
#' @param conf_level Opcional. Nivel de confianza para los intervalos (por defecto 0.95 para 95%).
#'   Si se especifica \code{NULL}, se asumirá 0.95. Debe ser un valor numérico estrictamente entre 0 y 1.
#'
#' @return Un data.frame con las estimaciones puntuales y los intervalos de confianza acotados.
#' @export
#'
#' @examples
#' # 1. Uso estándar (IC 95% y sin prevalencia externa):
#' indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294)
#'
#' # 2. Especificando prevalencia del 5% e IC del 99%:
#' indicadores_diagnosticos(VP = 11, FP = 34, FN = 2, VN = 294, prevalencia = 0.05, conf_level = 0.99)
indicadores_diagnosticos <- function(VP, FP, FN, VN, prevalencia = NULL, conf_level = 0.95) {

  # --- 1. VALIDACIÓN DE ARGUMENTOS OBLIGATORIOS (TABLA 2x2) ---
  if (missing(VP) || missing(FP) || missing(FN) || missing(VN)) {
    stop("Error: Se deben proporcionar los 4 recuentos de la tabla 2x2 (VP, FP, FN, VN).")
  }

  recuentos <- c(VP = VP, FP = FP, FN = FN, VN = VN)

  if (!all(sapply(recuentos, is.numeric)) || !all(sapply(recuentos, length) == 1)) {
    stop("Error: Todos los argumentos (VP, FP, FN, VN) deben ser valores numéricos individuales.")
  }

  if (any(is.na(recuentos)) || any(recuentos < 0)) {
    stop("Error: Los recuentos no pueden contener valores nulos (NA) ni números negativos.")
  }

  if (any(recuentos %% 1 != 0)) {
    stop("Error: Los recuentos de la tabla 2x2 deben ser números enteros.")
  }

  N <- VP + FP + FN + VN
  if (N == 0) {
    stop("Error: El tamaño total de la muestra (VP + FP + FN + VN) debe ser mayor que 0.")
  }

  # --- 2. VALIDACIÓN DE ARGUMENTOS OPCIONALES ---

  # A. Validación de Prevalencia
  if (!is.null(prevalencia)) {
    if (!is.numeric(prevalencia) || length(prevalencia) != 1 || is.na(prevalencia) || prevalencia <= 0 || prevalencia >= 1) {
      stop("Error: La prevalencia debe ser un valor numérico entre 0 y 1 (ejemplo: 0.05 para un 5%).")
    }
  }

  # B. Validación de Nivel de Confianza (conf_level)
  if (is.null(conf_level)) {
    conf_level <- 0.95 # Si el usuario mete NULL explícitamente, se asigna el 95% por defecto
  }

  if (!is.numeric(conf_level) || length(conf_level) != 1 || is.na(conf_level) || conf_level <= 0 || conf_level >= 1) {
    stop("Error: El nivel de confianza (conf_level) debe ser un valor numérico entre 0 y 1 (ejemplo: 0.95 para un 95%).")
  }

  # --- 3. CÁLCULO DE PARÁMETROS ESTADÍSTICOS Y FUNCIONES AUXILIARES ---

  # Valor crítico z según el conf_level validado
  z <- stats::qnorm(1 - (1 - conf_level) / 2)

  # Método de Wilson (Score Test) para proporciones
  ic_wilson <- function(x, n) {
    if (n == 0) return(c(NA, NA))
    p_hat <- x / n
    denom <- 1 + (z^2 / n)
    centro <- (p_hat + (z^2 / (2 * n))) / denom
    margen <- (z * sqrt((p_hat * (1 - p_hat) / n) + (z^2 / (4 * n^2)))) / denom
    inf <- max(0, centro - margen)
    sup <- min(1, centro + margen)
    return(c(inf, sup))
  }

  # --- 4. CÁLCULO DE LOS 5 BLOQUES DE INDICADORES ---

  # A. Rendimiento diagnóstico
  total_enfermos <- VP + FN
  total_sanos <- VN + FP

  sens <- if (total_enfermos > 0) VP / total_enfermos else NA
  sens_ic <- ic_wilson(VP, total_enfermos)

  espec <- if (total_sanos > 0) VN / total_sanos else NA
  espec_ic <- ic_wilson(VN, total_sanos)

  # B. Capacidad predictiva (VPP y VPN)
  if (is.null(prevalencia)) {
    # Muestral directo (Cohortes / Transversal)
    total_pos <- VP + FP
    total_neg <- VN + FN

    vpp <- if (total_pos > 0) VP / total_pos else NA
    vpp_ic <- ic_wilson(VP, total_pos)

    vpn <- if (total_neg > 0) VN / total_neg else NA
    vpn_ic <- ic_wilson(VN, total_neg)
  } else {
    # Teorema de Bayes (Casos y Controles con prevalencia poblacional)
    if (!is.na(sens) && !is.na(espec)) {
      prev <- prevalencia

      denom_vpp <- (sens * prev) + ((1 - espec) * (1 - prev))
      vpp <- if (denom_vpp > 0) (sens * prev) / denom_vpp else NA

      denom_vpn <- ((1 - sens) * prev) + (espec * (1 - prev))
      vpn <- if (denom_vpn > 0) (espec * (1 - prev)) / denom_vpn else NA

      vpp_inf <- (sens_ic[1] * prev) / ((sens_ic[1] * prev) + ((1 - espec_ic[1]) * (1 - prev)))
      vpp_sup <- (sens_ic[2] * prev) / ((sens_ic[2] * prev) + ((1 - espec_ic[2]) * (1 - prev)))
      vpp_ic  <- c(max(0, vpp_inf), min(1, vpp_sup))

      vpn_inf <- (espec_ic[1] * (1 - prev)) / (((1 - sens_ic[1]) * prev) + (espec_ic[1] * (1 - prev)))
      vpn_sup <- (espec_ic[2] * (1 - prev)) / (((1 - sens_ic[2]) * prev) + (espec_ic[2] * (1 - prev)))
      vpn_ic  <- c(max(0, vpn_inf), min(1, vpn_sup))
    } else {
      vpp <- NA; vpp_ic <- c(NA, NA)
      vpn <- NA; vpn_ic <- c(NA, NA)
    }
  }

  # C. Razones de verosimilitud (Likelihood Ratios)
  lr_pos <- if (!is.na(sens) && !is.na(espec) && (1 - espec) > 0) sens / (1 - espec) else NA
  if (!is.na(lr_pos) && VP > 0 && FP > 0 && total_enfermos > 0 && total_sanos > 0) {
    se_log_lr_pos <- sqrt((1 / VP) - (1 / total_enfermos) + (1 / FP) - (1 / total_sanos))
    lr_pos_ic <- c(exp(log(lr_pos) - z * se_log_lr_pos), exp(log(lr_pos) + z * se_log_lr_pos))
  } else {
    lr_pos_ic <- c(NA, NA)
  }

  lr_neg <- if (!is.na(sens) && !is.na(espec) && espec > 0) (1 - sens) / espec else NA
  if (!is.na(lr_neg) && FN > 0 && VN > 0 && total_enfermos > 0 && total_sanos > 0) {
    se_log_lr_neg <- sqrt((1 / FN) - (1 / total_enfermos) + (1 / VN) - (1 / total_sanos))
    lr_neg_ic <- c(exp(log(lr_neg) - z * se_log_lr_neg), exp(log(lr_neg) + z * se_log_lr_neg))
  } else {
    lr_neg_ic <- c(NA, NA)
  }

  # D. Asociación diagnóstica (Odds Ratio - Woolf / Logit)
  or <- if (FP * FN > 0) (VP * VN) / (FP * FN) else NA
  if (!is.na(or) && all(c(VP, FP, FN, VN) > 0)) {
    se_log_or <- sqrt((1 / VP) + (1 / FP) + (1 / FN) + (1 / VN))
    or_ic <- c(exp(log(or) - z * se_log_or), exp(log(or) + z * se_log_or))
  } else {
    or_ic <- c(NA, NA)
  }

  # E. Índice de Youden (J)
  youden <- if (!is.na(sens) && !is.na(espec)) sens + espec - 1 else NA
  youden_ic <- if (!is.na(youden)) {
    c(max(-1, sens_ic[1] + espec_ic[1] - 1), min(1, sens_ic[2] + espec_ic[2] - 1))
  } else {
    c(NA, NA)
  }

  # --- 5. FORMATO DE SALIDA Y REDONDEO FINAL ---
  etiqueta_vpp <- if (is.null(prevalencia)) "Valor predictivo positivo (VPP)" else "Valor predictivo positivo ajustado por Bayes (VPP Bayes)"
  etiqueta_vpn <- if (is.null(prevalencia)) "Valor predictivo negativo (VPN)" else "Valor predictivo negativo ajustado por Bayes (VPN Bayes)"
  pct_conf <- paste0(conf_level * 100, "%")

  res <- data.frame(
    Indicador = c("Sensibilidad (Se)", "Especificidad (Sp)", etiqueta_vpp, etiqueta_vpn,
                  "Razón de verosimilitud positiva (LR+)", "Razón de verosimilitud negativa (LR-)",
                  "Odds Ratio (OR)", "Índice de Youden (J)"),
    Estimacion = c(sens, espec, vpp, vpn, lr_pos, lr_neg, or, youden),
    IC_Inf = c(sens_ic[1], espec_ic[1], vpp_ic[1], vpn_ic[1], lr_pos_ic[1], lr_neg_ic[1], or_ic[1], youden_ic[1]),
    IC_Sup = c(sens_ic[2], espec_ic[2], vpp_ic[2], vpn_ic[2], lr_pos_ic[2], lr_neg_ic[2], or_ic[2], youden_ic[2]),
    stringsAsFactors = FALSE
  )

  # Cambiar los nombres de las columnas de los IC reflejando el porcentaje de confianza
  colnames(res)[3:4] <- c(paste0("IC_Inf_", pct_conf), paste0("IC_Sup_", pct_conf))

  # Redondeo final a 4 decimales
  res$Estimacion <- round(res$Estimacion, 4)
  res[, 3]       <- round(res[, 3], 4)
  res[, 4]       <- round(res[, 4], 4)

  return(res)
}
