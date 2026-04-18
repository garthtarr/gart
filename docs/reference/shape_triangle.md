# Triangle shape constructor

Creates a shape object describing a triangular grid layout and triangle
polygon vertices, for use with \[schotter_core()\]. Alternating
triangles in the grid point up and down.

## Usage

``` r
shape_triangle(point_up = TRUE)
```

## Arguments

- point_up:

  Logical. If \`TRUE\` (default), triangles at even \`(row + col)\`
  positions point up; if \`FALSE\`, they point down.

## Value

A named list with elements \`name\`, \`layout\`, and \`vertices\`: -
\`layout(n_col, n_row, size)\` returns a tibble of grid centre
positions. - \`vertices(cx, cy, size, rotation, row, col)\` returns a
tibble of the three corner coordinates.

## See also

\[shape_square()\], \[shape_hexagon()\], \[schotter_core()\]

## Examples

``` r
schotter_core(
  shape = shape_triangle(),
  n_col = 18, n_row = 18, size = 4,
  colour_start = "#2d3142", colour_mid = "#ef8354", colour_end = "#2d3142",
  seed = 99
)

```
