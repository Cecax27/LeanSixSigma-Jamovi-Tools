
# This file is a generated template, your changes will not be overwritten

dpmoClass <- if (requireNamespace('jmvcore', quietly=TRUE)) R6::R6Class(
    "dpmoClass",
    inherit = dpmoBase,
    private = list(

        .run = function() {

            mode  <- self$options$inputMode
            shift <- self$options$shift

            if (mode == "manual") {
                private$.runManual(shift)
            } else {
                private$.runVariable(shift)
            }
        },

        # ── Manual counts mode ──────────────────────────────────────────────
        .runManual = function(shift) {

            defects      <- self$options$defects
            units        <- self$options$units
            opportunities <- self$options$opportunities

            total_opp <- units * opportunities

            if (total_opp == 0)
                jmvcore::reject(.("Units × Opportunities must be greater than zero"))

            if (defects > total_opp)
                jmvcore::reject(.("Defects cannot exceed total opportunities"))

            dpmo  <- (defects / total_opp) * 1e6
            yield <- (1 - defects / total_opp) * 100

            sigma_level <- private$.sigmaFromDPMO(dpmo, shift)

            table <- self$results$summary
            table$setVisible(TRUE)
            table$setRow(rowNo = 1, values = list(
                defects             = defects,
                units               = units,
                opportunities       = opportunities,
                total_opportunities = total_opp,
                dpmo                = dpmo,
                yield               = yield,
                sigma_level         = sigma_level
            ))

            if (shift)
                table$addFootnote(rowNo = 1, col = "sigma_level",
                    note = .("Sigma level includes the 1.5\u03c3 industry shift"))
        },

        # ── Variable data mode ──────────────────────────────────────────────
        .runVariable = function(shift) {

            varName   <- self$options$variable
            lsl       <- self$options$lsl
            usl       <- self$options$usl
            sigmaType <- self$options$sigmaType

            if (is.null(varName))
                return()   # nothing to show yet

            if (is.null(lsl) && is.null(usl))
                jmvcore::reject(.("At least one specification limit (LSL or USL) must be provided"))

            if (!is.null(lsl) && !is.null(usl) && lsl >= usl)
                jmvcore::reject(.("LSL must be less than USL"))

            x <- jmvcore::toNumeric(self$data[[varName]])
            x <- x[!is.na(x)]

            if (length(x) < 2)
                jmvcore::reject(.("At least 2 non-missing observations are required"))

            mu    <- mean(x)
            sigma <- if (sigmaType == "overall") sd(x) else private$.sigmaWithin(x)

            if (sigma <= 0)
                jmvcore::reject(.("Estimated \u03c3 is zero or negative \u2014 check your data"))

            # Parametric tail-area DPMO
            p_below <- if (!is.null(lsl)) pnorm(lsl, mean = mu, sd = sigma)       else 0
            p_above <- if (!is.null(usl)) pnorm(usl, mean = mu, sd = sigma, lower.tail = FALSE) else 0
            p_defect <- p_below + p_above
            p_defect <- min(p_defect, 1)

            dpmo  <- p_defect * 1e6
            yield <- (1 - p_defect) * 100

            sigma_level <- private$.sigmaFromDPMO(dpmo, shift)

            tbl <- self$results$varSummary
            tbl$setVisible(TRUE)
            tbl$setRow(rowNo = 1, values = list(
                n            = length(x),
                mean         = mu,
                sigma        = sigma,
                lsl          = if (!is.null(lsl)) lsl else NaN,
                usl          = if (!is.null(usl)) usl else NaN,
                pct_below_lsl = p_below * 100,
                pct_above_usl = p_above * 100,
                dpmo         = dpmo,
                yield        = yield,
                sigma_level  = sigma_level
            ))

            sigma_label <- if (sigmaType == "overall") .("overall \u03c3 (sd)") else .("within-subgroup \u03c3 (moving range)")
            tbl$addFootnote(rowNo = 1, col = "sigma",
                note = paste0(.("DPMO estimated parametrically using"), " ", sigma_label,
                              "; \u03bc = ", round(mu, 4), ", \u03c3 = ", round(sigma, 4)))

            if (shift)
                tbl$addFootnote(rowNo = 1, col = "sigma_level",
                    note = .("Sigma level includes the 1.5\u03c3 industry shift"))
        },

        # ── Helpers ─────────────────────────────────────────────────────────
        .sigmaFromDPMO = function(dpmo, shift) {
            if (dpmo <= 0)   return(Inf)
            if (dpmo >= 1e6) return(-Inf)
            z <- qnorm(1 - dpmo / 1e6)
            if (shift) z + 1.5 else z
        },

        # Within-subgroup sigma via average moving range (individuals)
        .sigmaWithin = function(x) {
            mr     <- abs(diff(x))
            mr_bar <- mean(mr)
            mr_bar / 1.128   # d2 for n=2
        }
    )
)
