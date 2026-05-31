
# This file is a generated template, your changes will not be overwritten

andersondarlingClass <- if (requireNamespace('jmvcore', quietly=TRUE)) R6::R6Class(
    "andersondarlingClass",
    inherit = andersondarlingBase,
    private = list(

        .run = function() {

            vars <- self$options$vars
            if (length(vars) == 0) return()

            table  <- self$results$results
            plots  <- self$results$plots

            for (varName in vars) {
                x <- jmvcore::toNumeric(self$data[[varName]])
                x <- x[!is.na(x)]
                n <- length(x)

                if (n < 7) {
                    table$setRow(rowKey = varName, values = list(
                        var       = varName,
                        n         = n,
                        statistic = NaN,
                        statistic_adj = NaN,
                        p         = NaN
                    ))
                    table$addFootnote(rowKey = varName, col = "n",
                        message = .("Anderson-Darling requires at least 7 observations"))
                    next
                }

                res <- private$.adTest(x)

                table$setRow(rowKey = varName, values = list(
                    var           = varName,
                    n             = n,
                    statistic     = res$A2,
                    statistic_adj = res$A2star,
                    p             = res$p
                ))

                # Store state for plot
                image <- plots$get(key = varName)
                image$setState(list(x = x, varName = varName,
                                    A2star = res$A2star, p = res$p))
            }
        },

        # Anderson-Darling statistic + p-value
        # Formula: A² = -n - (1/n) Σ (2i-1)[ln(F(x_(i))) + ln(1-F(x_(n+1-i)))]
        # Adjusted: A²* = A²(1 + 4/n - 25/n²)
        # p-value from Stephens (1974) approximation
        .adTest = function(x) {
            n  <- length(x)
            x  <- sort(x)
            mu <- mean(x)
            s  <- sd(x)
            z  <- pnorm((x - mu) / s)
            # Clamp to avoid log(0)
            z  <- pmax(z, .Machine$double.eps)
            z  <- pmin(z, 1 - .Machine$double.eps)
            i  <- seq_len(n)
            S  <- sum((2 * i - 1) * (log(z) + log(1 - rev(z))))
            A2 <- -n - S / n

            # Adjusted statistic (Stephens 1974)
            A2star <- A2 * (1 + 4 / n - 25 / n^2)

            # p-value from D'Agostino & Stephens (1986) for the adjusted stat
            p <- private$.adPvalue(A2star)

            list(A2 = A2, A2star = A2star, p = p)
        },

        # Stephens (1974) / Marsaglia & Marsaglia (2004) p-value approximation
        # Valid for A²* after mean/variance estimated from data (composite test)
        .adPvalue = function(a) {
            if (a >= 0.6) {
                p <- exp(1.2937 - 5.709 * a + 0.0186 * a^2)
            } else if (a >= 0.34) {
                p <- exp(0.9177 - 4.279 * a - 1.38 * a^2)
            } else if (a >= 0.2) {
                p <- 1 - exp(-8.318 + 42.796 * a - 59.938 * a^2)
            } else {
                p <- 1 - exp(-13.436 + 101.14 * a - 223.73 * a^2)
            }
            p <- max(0, min(1, p))
            p
        },

        .plot = function(image, ...) {
            state <- image$state
            if (is.null(state)) return(FALSE)

            x       <- state$x
            varName <- state$varName
            A2star  <- state$A2star
            p       <- state$p
            n       <- length(x)

            # Theoretical quantiles from fitted normal
            mu   <- mean(x)
            s    <- sd(x)
            prob <- (seq_len(n) - 0.5) / n   # Blom plotting positions
            theo <- qnorm(prob, mean = mu, sd = s)

            df <- data.frame(
                theoretical = theo,
                sample      = sort(x)
            )

            # 95% confidence band (Lilliefors / approximate)
            # Using ±1.36/sqrt(n) on the normal probability scale mapped back
            ci_factor <- 1.36 / sqrt(n)
            df$lo <- qnorm(pmax(prob - ci_factor, 1e-6), mean = mu, sd = s)
            df$hi <- qnorm(pmin(prob + ci_factor, 1 - 1e-6), mean = mu, sd = s)

            p_label <- if (p < 0.005) "< 0.005" else formatC(p, digits = 3, format = "f")
            subtitle <- paste0("A\u00b2* = ", formatC(A2star, digits = 4, format = "f"),
                               ",  p-value = ", p_label)

            pl <- ggplot2::ggplot(df, ggplot2::aes(x = theoretical, y = sample)) +
                ggplot2::geom_ribbon(
                    ggplot2::aes(ymin = lo, ymax = hi),
                    fill = "#AEC6E8", alpha = 0.4
                ) +
                ggplot2::geom_abline(
                    intercept = 0, slope = 1,
                    colour = "#4E79A7", linewidth = 0.8
                ) +
                ggplot2::geom_point(
                    colour = "#333333", size = 1.8, alpha = 0.8
                ) +
                ggplot2::labs(
                    title    = paste(.("Normal Probability Plot"), "\u2014", varName),
                    subtitle = subtitle,
                    x        = .("Theoretical quantiles"),
                    y        = .("Sample quantiles")
                ) +
                ggplot2::theme_bw(base_size = 12) +
                ggplot2::theme(plot.subtitle = ggplot2::element_text(size = 10))

            print(pl)
            TRUE
        }
    )
)
