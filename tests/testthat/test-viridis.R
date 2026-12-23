context("scales")
test_that("scales work correctly", {
  fill_scale <- scale_fill_viridis(option = "A", discrete = TRUE)
  expect_equal(fill_scale$is_discrete(), TRUE)

  color_scale <- scale_color_viridis(option = "A", discrete = TRUE)
  expect_equal(color_scale$is_discrete(), TRUE)

  expect_equal(
    viridis_pal(1)(5),
    c("#440154FF", "#3B528BFF", "#21908CFF", "#5DC863FF", "#FDE725FF")
  )
})


context("colorandfill")
test_that("visual elements are correct", {
  skip_on_cran()

  library(ggplot2)

  polygons <- data.frame(
    x = rep(c(0, 1, 1, 0), 4) + rep(0:3, each = 4),
    y = rep(c(0, 0, 1, 1), 4),
    group = rep(1:4, each = 4),
    level = rep(c(0, 1 / 3, 2 / 3, 1), each = 4)
  )

  gg <- ggplot(polygons, aes(x, y, group = group, fill = level)) +
    geom_polygon() +
    coord_equal() +
    theme_bw() +
    theme(panel.grid = element_blank())

  A <- gg + scale_fill_viridis(option = "A") + labs(x = "Viridis A", y = NULL)
  B <- gg + scale_fill_viridis(option = "B") + labs(x = "Viridis B", y = NULL)
  C <- gg + scale_fill_viridis(option = "C") + labs(x = "Viridis C", y = NULL)
  D <- gg + scale_fill_viridis(option = "D") + labs(x = "Viridis D", y = NULL)
  E <- gg + scale_fill_viridis(option = "E") + labs(x = "Viridis E", y = NULL)
  FF <- gg + scale_fill_viridis(option = "F") + labs(x = "Viridis F", y = NULL)
  G <- gg + scale_fill_viridis(option = "G") + labs(x = "Viridis G", y = NULL)
  H <- gg + scale_fill_viridis(option = "H") + labs(x = "Viridis H", y = NULL)

  vdiffr::expect_doppelganger("a", A)
  vdiffr::expect_doppelganger("b", B)
  vdiffr::expect_doppelganger("c", C)
  vdiffr::expect_doppelganger("d", D)
  vdiffr::expect_doppelganger("e", E)
  vdiffr::expect_doppelganger("f", FF)
  vdiffr::expect_doppelganger("g", G)
  vdiffr::expect_doppelganger("h", H)
})

context("plot colours")

plot_colours <- function(x, scale) {
  p <- ggplot2::ggplot(
    data.frame(x = x),
    ggplot2::aes(seq_along(x), 1, colour = x, fill = x)
  ) +
    ggplot2::geom_point(shape = 21) +
    scale
  ggplot2::layer_data(p)
}

args <- list(option = "C", alpha = 0.5, begin = 0.2, end = 0.8, direction = -1)
scales <- list(colour = scale_color_viridis, fill = scale_fill_viridis)
discrete_x <- factor(c("a", "b", "c"))
discrete_cols <- do.call(viridisLite::viridis, c(list(n = 3), args))
continuous_x <- 0:255
knots <- c(0, 64, 128, 192, 255) + 1
continuous_cols <- do.call(viridisLite::viridis, c(list(n = 256), args))[knots]

test_that("discrete scales map viridisLite colours", {
  for (aes in names(scales)) {
    scale <- do.call(scales[[aes]], c(list(discrete = TRUE), args))
    expect_equal(plot_colours(discrete_x, scale)[[aes]], discrete_cols)
  }
})

test_that("continuous scales map viridisLite colours", {
  for (aes in names(scales)) {
    scale <- do.call(scales[[aes]], args)
    out <- plot_colours(continuous_x, scale)[[aes]][knots]
    expect_equal(toupper(out), continuous_cols)
  }
})

test_that("custom aesthetics apply to colour and fill", {
  both <- list(aesthetics = c("colour", "fill"))
  for (f in scales) {
    out <- plot_colours(
      discrete_x,
      do.call(f, c(list(discrete = TRUE), both, args))
    )
    expect_equal(out$colour, discrete_cols)
    expect_equal(out$fill, discrete_cols)

    out <- plot_colours(continuous_x, do.call(f, c(both, args)))
    expect_equal(toupper(out$colour[knots]), continuous_cols)
    expect_equal(toupper(out$fill[knots]), continuous_cols)
  }
})

test_that("scale_colour_viridis maps viridisLite colours", {
  scale <- do.call(scale_colour_viridis, c(list(discrete = TRUE), args))
  expect_equal(plot_colours(discrete_x, scale)$colour, discrete_cols)
})

test_that("viridisMap() is available from viridis", {
  expect_identical(viridis::viridisMap(3), viridisLite::viridisMap(3))
})

test_that("an unnamed first argument names a discrete scale", {
  old <- options(lifecycle_verbosity = "error")
  on.exit(options(old), add = TRUE)
  for (f in scales) {
    scale <- f("Title", discrete = TRUE)
    expect_equal(scale$name, "Title")
  }
})
