# Hexagon shape constructor

Creates a shape object describing a hexagonal grid layout and hexagon
polygon vertices, for use with \[schotter_core()\].

## Usage

``` r
shape_hexagon(pointy_top = TRUE)
```

## Arguments

- pointy_top:

  Logical. If \`TRUE\` (default), hexagons have a pointy top (offset
  rows); if \`FALSE\`, they have a flat top (offset columns).

## Value

A named list with elements \`name\`, \`layout\`, and \`vertices\`: -
\`layout(n_col, n_row, size)\` returns a tibble of grid centre
positions. - \`vertices(cx, cy, size, rotation, row, col)\` returns a
tibble of the six corner coordinates.

## See also

\[shape_square()\], \[shape_triangle()\], \[schotter_core()\]

## Examples

``` r
schotter_core(
  shape = shape_hexagon(),
  n_col = 10, n_row = 14, size = 4,
  colour_start = "#1b4965", colour_mid = "#ca6702", colour_end = "#005f73",
  seed = 99
)

```
