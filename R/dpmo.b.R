
# This file is a generated template, your changes will not be overwritten

dpmoClass <- if (requireNamespace('jmvcore', quietly=TRUE)) R6::R6Class(
    "dpmoClass",
    inherit = dpmoBase,
    private = list(

        .run = function() {

            defects      <- self$options$defects
            units        <- self$options$units
            opportunities <- self$options$opportunities
            shift        <- self$options$shift

            total_opp <- units * opportunities

            if (total_opp == 0)
                jmvcore::reject(.("Units × Opportunities must be greater than zero"))

            if (defects > total_opp)
                jmvcore::reject(.("Defects cannot exceed total opportunities"))

            dpmo  <- (defects / total_opp) * 1e6
            yield <- (1 - defects / total_opp) * 100

            # Sigma level via inverse normal
            # Guard against edge cases
            if (dpmo <= 0) {
                sigma_level <- Inf
            } else if (dpmo >= 1e6) {
                sigma_level <- -Inf
            } else {
                p_defect    <- dpmo / 1e6
                z           <- qnorm(1 - p_defect)
                sigma_level <- if (shift) z + 1.5 else z
            }

            table <- self$results$summary
            table$setRow(rowNo = 1, values = list(
                defects             = defects,
                units               = units,
                opportunities       = opportunities,
                total_opportunities = total_opp,
                dpmo                = dpmo,
                yield               = yield,
                sigma_level         = sigma_level
            ))
        }
    )
)
