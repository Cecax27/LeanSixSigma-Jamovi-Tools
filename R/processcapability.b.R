
# This file is a generated template, your changes will not be overwritten

processcapabilityClass <- if (requireNamespace('jmvcore', quietly=TRUE)) R6::R6Class(
    "processcapabilityClass",
    inherit = processcapabilityBase,
    private = list(

        .run = function() {

            var <- self$options$var
            if (is.null(var))
                return()

            data <- self$data
            x    <- jmvcore::toNumeric(data[[var]])
            x    <- x[!is.na(x)]

            if (length(x) < 2)
                jmvcore::reject(.("Need at least 2 non-missing observations"))

            lsl <- self$options$lsl
            usl <- self$options$usl

            if (usl <= lsl)
                jmvcore::reject(.("USL must be greater than LSL"))

            # Overall statistics
            x_bar        <- mean(x)
            sigma_overall <- sd(x)          # uses n-1

            # Within-process sigma
            sigma_within <- private$.sigmaWithin(x, data)

            # Indices
            cp  <- if (sigma_within > 0) (usl - lsl) / (6 * sigma_within) else NA
            cpu <- if (sigma_within > 0) (usl - x_bar) / (3 * sigma_within) else NA
            cpl <- if (sigma_within > 0) (x_bar - lsl) / (3 * sigma_within) else NA
            cpk <- min(cpu, cpl)

            pp  <- if (sigma_overall > 0) (usl - lsl) / (6 * sigma_overall) else NA
            ppu <- if (sigma_overall > 0) (usl - x_bar) / (3 * sigma_overall) else NA
            ppl <- if (sigma_overall > 0) (x_bar - lsl) / (3 * sigma_overall) else NA
            ppk <- min(ppu, ppl)

            # Populate summary table
            table <- self$results$summary
            table$setRow(rowNo = 1, values = list(
                mean          = x_bar,
                sigma_within  = sigma_within,
                sigma_overall = sigma_overall,
                cp            = cp,
                cpk           = cpk,
                pp            = pp,
                ppk           = ppk
            ))

            # Store data for plot
            image <- self$results$plot
            image$setState(list(x = x, x_bar = x_bar,
                                sigma_overall = sigma_overall,
                                lsl = lsl, usl = usl))
        },

        .sigmaWithin = function(x, data) {
            method <- self$options$sigmaMethod

            if (method == "movingRange") {
                # Average moving range / d2 (d2 = 1.128 for n=2)
                mr      <- abs(diff(x))
                mr_bar  <- mean(mr)
                d2      <- 1.128
                return(mr_bar / d2)
            } else {
                # Pooled within-subgroup SD
                subgroupVar <- self$options$subgroupVar
                if (is.null(subgroupVar)) {
                    # Fall back to moving range if no subgroup column chosen
                    mr     <- abs(diff(x))
                    mr_bar <- mean(mr)
                    d2     <- 1.128
                    return(mr_bar / d2)
                }
                groups <- data[[subgroupVar]]
                groups <- groups[!is.na(x)]
                x_filt <- x  # already filtered above in .run
                df_grp <- data.frame(x = x_filt, g = groups)
                ss  <- tapply(df_grp$x, df_grp$g, function(v) {
                    if (length(v) < 2) return(c(ss = 0, df = 0))
                    c(ss = sum((v - mean(v))^2), df = length(v) - 1)
                })
                total_ss <- sum(sapply(ss, `[[`, "ss"))
                total_df <- sum(sapply(ss, `[[`, "df"))
                if (total_df == 0) {
                    # all subgroups size 1 — fall back
                    mr     <- abs(diff(x_filt))
                    mr_bar <- mean(mr)
                    return(mr_bar / 1.128)
                }
                return(sqrt(total_ss / total_df))
            }
        },

        .plot = function(image, ...) {
            state <- image$state
            if (is.null(state)) return(FALSE)

            x             <- state$x
            x_bar         <- state$x_bar
            sigma_overall <- state$sigma_overall
            lsl           <- state$lsl
            usl           <- state$usl

            # Build data frame for ggplot
            df <- data.frame(x = x)

            # Normal curve range
            x_min <- min(x_bar - 4 * sigma_overall, lsl - 0.5 * (usl - lsl))
            x_max <- max(x_bar + 4 * sigma_overall, usl + 0.5 * (usl - lsl))
            curve_x <- seq(x_min, x_max, length.out = 400)
            curve_df <- data.frame(
                x = curve_x,
                y = dnorm(curve_x, mean = x_bar, sd = sigma_overall)
            )

            p <- ggplot2::ggplot(df, ggplot2::aes(x = x)) +
                ggplot2::geom_histogram(
                    ggplot2::aes(y = ggplot2::after_stat(density)),
                    bins    = max(10, round(1 + 3.322 * log10(length(x)))),
                    fill    = "#4E79A7", colour = "white", alpha = 0.7
                ) +
                ggplot2::geom_line(
                    data    = curve_df,
                    mapping = ggplot2::aes(x = x, y = y),
                    colour  = "#333333", linewidth = 0.8
                ) +
                ggplot2::geom_vline(xintercept = lsl, colour = "#E15759",
                                    linetype = "dashed", linewidth = 0.8) +
                ggplot2::geom_vline(xintercept = usl, colour = "#E15759",
                                    linetype = "dashed", linewidth = 0.8) +
                ggplot2::geom_vline(xintercept = x_bar, colour = "#59A14F",
                                    linetype = "dotted", linewidth = 0.8) +
                ggplot2::annotate("text", x = lsl, y = Inf, label = "LSL",
                                  vjust = 1.5, hjust = -0.1,
                                  colour = "#E15759", size = 3.5) +
                ggplot2::annotate("text", x = usl, y = Inf, label = "USL",
                                  vjust = 1.5, hjust = 1.1,
                                  colour = "#E15759", size = 3.5) +
                ggplot2::labs(
                    title = "Process Capability",
                    x     = self$options$var,
                    y     = "Density"
                ) +
                ggplot2::theme_bw(base_size = 12)

            print(p)
            TRUE
        }
    )
)
