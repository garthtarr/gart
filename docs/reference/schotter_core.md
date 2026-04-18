# Generate a Schotter-style generative art plot

Produces a grid of shapes whose positions and orientations become
increasingly disordered as a function of row (or overall grid position).
Inspired by Georg Nees' \*Schotter\* (1968).

## Usage

``` r
schotter_core(
  shape = shape_square(),
  n_col = 12,
  n_row = 22,
  size = 5,
  disorder_start = 0,
  disorder_mid = 1,
  disorder_end = 1,
  mid_point = 0.5,
  max_translation = 0.4,
  max_rotation = pi/4,
  by_row = TRUE,
  seed = NULL,
  line_width = 0.3,
  colour_start = "black",
  colour_mid = "black",
  colour_end = "black",
  fill_start = NA,
  fill_mid = NA,
  fill_end = NA,
  bg = "white"
)
```

## Arguments

- shape:

  A shape constructor object produced by \[shape_square()\],
  \[shape_hexagon()\], or \[shape_triangle()\]. Defaults to
  \[shape_square()\].

- n_col, n_row:

  Integer. Number of columns and rows in the grid.

- size:

  Numeric. Half the side-length of each shape (circumradius for hexagons
  and triangles).

- disorder_start, disorder_mid, disorder_end:

  Numeric in \\0, 1\\. Disorder intensity at the top, middle, and bottom
  of the grid. Disorder controls both translational jitter and
  rotational jitter.

- mid_point:

  Numeric in \\0, 1\\. The relative grid position at which
  \`disorder_mid\` is applied, interpolating piecewise between
  \`disorder_start\` and \`disorder_end\`. Default \`0.5\`.

- max_translation:

  Numeric. Maximum translation as a proportion of \`size\` (scaled by
  current disorder level). Default \`0.4\`.

- max_rotation:

  Numeric. Maximum rotation in radians (scaled by current disorder
  level). Default \`pi / 4\`.

- by_row:

  Logical. If \`TRUE\` (default), disorder progresses row by row; if
  \`FALSE\`, it progresses across all shapes sequentially.

- seed:

  Integer or \`NULL\`. Random seed for reproducibility. \`NULL\` uses
  the current session seed.

- line_width:

  Numeric. Stroke width of the shape outlines. Default \`0.3\`.

- colour_start, colour_mid, colour_end:

  Colour of shape outlines at the start, mid-point, and end of the grid.
  Accepts any value recognised by ggplot2 (colour name, hex string,
  etc.). Defaults to \`"black"\`.

- fill_start, fill_mid, fill_end:

  Fill colour of shapes at the start, mid-point, and end of the grid.
  Use \`NA\` (default) for no fill.

- bg:

  Background colour of the plot. Default \`"white"\`.

## Value

A \[ggplot2::ggplot()\] object.

## See also

\[shape_square()\], \[shape_hexagon()\], \[shape_triangle()\]

## Examples

``` r
# Classic Schotter look with squares
schotter_core(shape = shape_square(), seed = 99)


# Colour gradient along the disorder gradient
schotter_core(
  shape = shape_square(),
  disorder_start = 0, disorder_mid = 1, disorder_end = 0,
  colour_start = "black", colour_mid = "red", colour_end = "black",
  seed = 99
)

```
