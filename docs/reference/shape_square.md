# Square shape constructor

Creates a shape object describing a square grid layout and square
polygon vertices, for use with \[schotter_core()\].

## Usage

``` r
shape_square()
```

## Value

A named list with elements \`name\`, \`layout\`, and \`vertices\`: -
\`layout(n_col, n_row, size)\` returns a tibble of grid centre
positions. - \`vertices(cx, cy, size, rotation, row, col)\` returns a
tibble of the four corner coordinates.

## See also

\[shape_hexagon()\], \[shape_triangle()\], \[schotter_core()\]

## Examples

``` r
schotter_core(shape = shape_square(), seed = 99)

```
