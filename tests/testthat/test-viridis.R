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
  skip_if(getRversion() < "4.1")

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
