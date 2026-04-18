# Suppress R CMD check notes for dplyr/ggplot2 column name variables
utils::globalVariables(c("id", "progress", "x", "y", "border_col", "fill_col"))


# Internal helpers --------------------------------------------------------

piecewise_profile <- function(progress, start, mid, end, mid_point = 0.5) {
  ifelse(
    progress <= mid_point,
    start + (mid - start) * (progress / ifelse(mid_point == 0, 1, mid_point)),
    mid + (end - mid) *
      ((progress - mid_point) / ifelse(mid_point == 1, 1, 1 - mid_point))
  )
}

piecewise_colour <- function(progress, start, mid, end, mid_point = 0.5) {
  ramp1 <- scales::col_numeric(
    palette = c(start, mid),
    domain = c(0, max(mid_point, .Machine$double.eps))
  )
  ramp2 <- scales::col_numeric(
    palette = c(mid, end),
    domain = c(mid_point, 1)
  )
  # ifelse() evaluates both branches for all values, so clamp inputs to each
  # ramp's domain to avoid out-of-bounds warnings from scales::col_numeric()
  ifelse(
    progress <= mid_point,
    ramp1(pmin(pmax(progress, 0), mid_point)),
    ramp2(pmin(pmax(progress, mid_point), 1))
  )
}


# Shape constructors ------------------------------------------------------

#' Square shape constructor
#'
#' Creates a shape object describing a square grid layout and square polygon
#' vertices, for use with [schotter_core()].
#'
#' @return A named list with elements `name`, `layout`, and `vertices`:
#'   - `layout(n_col, n_row, size)` returns a tibble of grid centre positions.
#'   - `vertices(cx, cy, size, rotation, row, col)` returns a tibble of the
#'     four corner coordinates.
#'
#' @seealso [shape_hexagon()], [shape_triangle()], [schotter_core()]
#'
#' @examples
#' schotter_core(shape = shape_square(), seed = 99)
#'
#' @importFrom tibble tibble
#' @importFrom dplyr bind_rows
#' @export
shape_square <- function() {
  list(
    name = "square",

    layout = function(n_col, n_row, size) {
      step_x <- 2 * size
      step_y <- 2 * size

      x0 <- -step_x * (n_col - 1) / 2
      y0 <- -step_y * (n_row - 1) / 2

      out <- vector("list", n_col * n_row)
      k <- 1L

      for (row in seq_len(n_row)) {
        for (col in seq_len(n_col)) {
          cx <- x0 + (col - 1) * step_x
          cy <- y0 + (n_row - row) * step_y
          out[[k]] <- tibble::tibble(id = k, row = row, col = col, cx = cx, cy = cy)
          k <- k + 1L
        }
      }

      dplyr::bind_rows(out)
    },

    vertices = function(cx, cy, size, rotation = 0, row = NULL, col = NULL) {
      r <- size * sqrt(2)
      angles <- pi / 4 + rotation + (0:3) * (pi / 2)

      tibble::tibble(
        x = cx + r * cos(angles),
        y = cy + r * sin(angles),
        vertex = 1:4
      )
    }
  )
}


#' Hexagon shape constructor
#'
#' Creates a shape object describing a hexagonal grid layout and hexagon polygon
#' vertices, for use with [schotter_core()].
#'
#' @param pointy_top Logical. If `TRUE` (default), hexagons have a pointy top
#'   (offset rows); if `FALSE`, they have a flat top (offset columns).
#'
#' @return A named list with elements `name`, `layout`, and `vertices`:
#'   - `layout(n_col, n_row, size)` returns a tibble of grid centre positions.
#'   - `vertices(cx, cy, size, rotation, row, col)` returns a tibble of the
#'     six corner coordinates.
#'
#' @seealso [shape_square()], [shape_triangle()], [schotter_core()]
#'
#' @examples
#' schotter_core(
#'   shape = shape_hexagon(),
#'   n_col = 10, n_row = 14, size = 4,
#'   colour_start = "#1b4965", colour_mid = "#ca6702", colour_end = "#005f73",
#'   seed = 99
#' )
#'
#' @importFrom tibble tibble
#' @importFrom dplyr bind_rows
#' @export
shape_hexagon <- function(pointy_top = TRUE) {
  list(
    name = "hexagon",

    layout = function(n_col, n_row, size) {
      out <- vector("list", n_col * n_row)
      k <- 1L

      if (pointy_top) {
        step_x <- sqrt(3) * size
        step_y <- 1.5 * size

        x0 <- -step_x * (n_col - 1) / 2
        y0 <- -step_y * (n_row - 1) / 2

        for (row in seq_len(n_row)) {
          for (col in seq_len(n_col)) {
            cx <- x0 + (col - 1) * step_x +
              if ((row %% 2) == 0) step_x / 2 else 0
            cy <- y0 + (n_row - row) * step_y
            out[[k]] <- tibble::tibble(id = k, row = row, col = col, cx = cx, cy = cy)
            k <- k + 1L
          }
        }
      } else {
        step_x <- 1.5 * size
        step_y <- sqrt(3) * size

        x0 <- -step_x * (n_col - 1) / 2
        y0 <- -step_y * (n_row - 1) / 2

        for (row in seq_len(n_row)) {
          for (col in seq_len(n_col)) {
            cx <- x0 + (col - 1) * step_x
            cy <- y0 + (n_row - row) * step_y +
              if ((col %% 2) == 0) step_y / 2 else 0
            out[[k]] <- tibble::tibble(id = k, row = row, col = col, cx = cx, cy = cy)
            k <- k + 1L
          }
        }
      }

      dplyr::bind_rows(out)
    },

    vertices = function(cx, cy, size, rotation = 0, row = NULL, col = NULL) {
      base <- if (pointy_top) pi / 6 else 0
      angles <- base + rotation + seq(0, 2 * pi, length.out = 7)[-7]

      tibble::tibble(
        x = cx + size * cos(angles),
        y = cy + size * sin(angles),
        vertex = 1:6
      )
    }
  )
}


#' Triangle shape constructor
#'
#' Creates a shape object describing a triangular grid layout and triangle
#' polygon vertices, for use with [schotter_core()]. Alternating triangles in
#' the grid point up and down.
#'
#' @param point_up Logical. If `TRUE` (default), triangles at even
#'   `(row + col)` positions point up; if `FALSE`, they point down.
#'
#' @return A named list with elements `name`, `layout`, and `vertices`:
#'   - `layout(n_col, n_row, size)` returns a tibble of grid centre positions.
#'   - `vertices(cx, cy, size, rotation, row, col)` returns a tibble of the
#'     three corner coordinates.
#'
#' @seealso [shape_square()], [shape_hexagon()], [schotter_core()]
#'
#' @examples
#' schotter_core(
#'   shape = shape_triangle(),
#'   n_col = 18, n_row = 18, size = 4,
#'   colour_start = "#2d3142", colour_mid = "#ef8354", colour_end = "#2d3142",
#'   seed = 99
#' )
#'
#' @importFrom tibble tibble
#' @importFrom dplyr bind_rows
#' @export
shape_triangle <- function(point_up = TRUE) {
  list(
    name = "triangle",

    layout = function(n_col, n_row, size) {
      step_x <- (sqrt(3) / 2) * size
      step_y <- 1.5 * size

      x0 <- -step_x * (n_col - 1) / 2
      y0 <- -step_y * (n_row - 1) / 2

      out <- vector("list", n_col * n_row)
      k <- 1L

      for (row in seq_len(n_row)) {
        for (col in seq_len(n_col)) {
          cx <- x0 + (col - 1) * step_x
          cy <- y0 + (n_row - row) * step_y
          out[[k]] <- tibble::tibble(id = k, row = row, col = col, cx = cx, cy = cy)
          k <- k + 1L
        }
      }

      dplyr::bind_rows(out)
    },

    vertices = function(cx, cy, size, rotation = 0, row = NULL, col = NULL) {
      up <- if (isTRUE(point_up)) {
        ((row + col) %% 2 == 0)
      } else {
        ((row + col) %% 2 != 0)
      }

      base <- if (up) pi / 2 else -pi / 2
      angles <- base + rotation + c(0, 2, 4) * pi / 3

      tibble::tibble(
        x = cx + size * cos(angles),
        y = cy + size * sin(angles),
        vertex = 1:3
      )
    }
  )
}


# Core function -----------------------------------------------------------

#' Generate a Schotter-style generative art plot
#'
#' Produces a grid of shapes whose positions and orientations become
#' increasingly disordered as a function of row (or overall grid position).
#' Inspired by Georg Nees' *Schotter* (1968).
#'
#' @param shape A shape constructor object produced by [shape_square()],
#'   [shape_hexagon()], or [shape_triangle()]. Defaults to [shape_square()].
#' @param n_col,n_row Integer. Number of columns and rows in the grid.
#' @param size Numeric. Half the side-length of each shape (circumradius for
#'   hexagons and triangles).
#' @param disorder_start,disorder_mid,disorder_end Numeric in \[0, 1\].
#'   Disorder intensity at the top, middle, and bottom of the grid. Disorder
#'   controls both translational jitter and rotational jitter.
#' @param mid_point Numeric in \[0, 1\]. The relative grid position at which
#'   `disorder_mid` is applied, interpolating piecewise between
#'   `disorder_start` and `disorder_end`. Default `0.5`.
#' @param max_translation Numeric. Maximum translation as a proportion of
#'   `size` (scaled by current disorder level). Default `0.4`.
#' @param max_rotation Numeric. Maximum rotation in radians (scaled by current
#'   disorder level). Default `pi / 4`.
#' @param by_row Logical. If `TRUE` (default), disorder progresses row by row;
#'   if `FALSE`, it progresses across all shapes sequentially.
#' @param seed Integer or `NULL`. Random seed for reproducibility. `NULL`
#'   uses the current session seed.
#' @param line_width Numeric. Stroke width of the shape outlines. Default
#'   `0.3`.
#' @param colour_start,colour_mid,colour_end Colour of shape outlines at the
#'   start, mid-point, and end of the grid. Accepts any value recognised by
#'   ggplot2 (colour name, hex string, etc.). Defaults to `"black"`.
#' @param fill_start,fill_mid,fill_end Fill colour of shapes at the start,
#'   mid-point, and end of the grid. Use `NA` (default) for no fill.
#' @param bg Background colour of the plot. Default `"white"`.
#'
#' @return A [ggplot2::ggplot()] object.
#'
#' @seealso [shape_square()], [shape_hexagon()], [shape_triangle()]
#'
#' @examples
#' # Classic Schotter look with squares
#' schotter_core(shape = shape_square(), seed = 99)
#'
#' # Colour gradient along the disorder gradient
#' schotter_core(
#'   shape = shape_square(),
#'   disorder_start = 0, disorder_mid = 1, disorder_end = 0,
#'   colour_start = "black", colour_mid = "red", colour_end = "black",
#'   seed = 99
#' )
#'
#' @importFrom dplyr mutate bind_rows
#' @importFrom scales col_numeric
#' @importFrom stats runif
#' @importFrom ggplot2 ggplot aes geom_polygon scale_colour_identity
#'   scale_fill_identity coord_equal theme_void theme element_rect
#' @export
schotter_core <- function(
    shape = shape_square(),
    n_col = 12,
    n_row = 22,
    size = 5,
    disorder_start = 0,
    disorder_mid = 1,
    disorder_end = 1,
    mid_point = 0.5,
    max_translation = 0.4,
    max_rotation = pi / 4,
    by_row = TRUE,
    seed = NULL,
    line_width = 0.3,
    colour_start = "black",
    colour_mid = "black",
    colour_end = "black",
    fill_start = NA,
    fill_mid = NA,
    fill_end = NA,
    bg = "white") {
  if (!is.null(seed)) set.seed(seed)

  layout <- shape$layout(n_col = n_col, n_row = n_row, size = size)
  n_total <- nrow(layout)

  layout <- layout |>
    mutate(
      progress = if (by_row) {
        if (n_row == 1) 0 else (row - 1) / (n_row - 1)
      } else {
        if (n_total == 1) 0 else (id - 1) / (n_total - 1)
      },
      disorder = piecewise_profile(
        progress, disorder_start, disorder_mid, disorder_end, mid_point
      ),
      border_col = piecewise_colour(
        progress, colour_start, colour_mid, colour_end, mid_point
      ),
      fill_col = if (all(is.na(c(fill_start, fill_mid, fill_end)))) {
        NA_character_
      } else {
        piecewise_colour(progress, fill_start, fill_mid, fill_end, mid_point)
      }
    )

  polys <- vector("list", n_total)

  for (i in seq_len(n_total)) {
    this <- layout[i, ]

    dx <- runif(1, -max_translation * size * this$disorder,
      max_translation * size * this$disorder
    )
    dy <- runif(1, -max_translation * size * this$disorder,
      max_translation * size * this$disorder
    )
    rot <- runif(1, -max_rotation * this$disorder, max_rotation * this$disorder)

    verts <- shape$vertices(
      cx = this$cx + dx,
      cy = this$cy + dy,
      size = size,
      rotation = rot,
      row = this$row,
      col = this$col
    )

    polys[[i]] <- verts |>
      mutate(
        id = this$id,
        row = this$row,
        col = this$col,
        progress = this$progress,
        disorder = this$disorder,
        border_col = this$border_col,
        fill_col = this$fill_col
      )
  }

  dat <- bind_rows(polys)

  ggplot(dat, aes(x, y, group = id)) +
    geom_polygon(
      aes(colour = border_col, fill = fill_col),
      linewidth = line_width,
      show.legend = FALSE
    ) +
    scale_colour_identity() +
    scale_fill_identity() +
    coord_equal() +
    theme_void() +
    theme(
      plot.background = element_rect(fill = bg, colour = bg),
      panel.background = element_rect(fill = bg, colour = bg)
    )
}
