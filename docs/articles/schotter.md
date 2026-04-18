# Schotter-Style Generative Art

## Background

*Schotter* (“Gravel”) is a 1968 computer-generated artwork by German
artist and mathematician [Georg
Nees](https://en.wikipedia.org/wiki/Georg_Nees). It depicts a grid of
squares that begin perfectly ordered and become progressively displaced
and rotated toward the bottom, evoking a physical transition from
rigidity to chaos. The original was drawn on a Zuse Graphomat Z64
flatbed plotter using ALGOL code.

The `gart` package re-imagines this idea in R, extending it to different
shapes, colour gradients, and flexible disorder profiles built on top of
`ggplot2`.

This vignette was inspired by two blog posts:

- Zellyn Hunter’s [*Schotter - Georg Nees - Part
  1*](https://zellyn.com/2024/06/schotter-1/), which traces the original
  ALGOL source and works out the random seeds needed to reproduce Nees’
  exact output.
- Jonathan Carroll’s [*Schotter Plots in
  R*](https://jcarroll.com.au/2026/04/17/schotter-plots-in-r/), which
  translates the Python version into base R and explores colour
  variations using row-level colour scales.

------------------------------------------------------------------------

## The classic look

The default call to [`schotter_core()`](../reference/schotter_core.md)
uses squares on a 12 × 22 grid, with disorder increasing from top to
bottom — matching the spirit of Nees’ original.

``` r
schotter_core(seed = 404)
```

![](schotter_files/figure-html/classic-1.png)

The `seed` argument makes the output reproducible. Without it every call
produces a different arrangement.

------------------------------------------------------------------------

## Controlling disorder

`disorder_start`, `disorder_mid`, and `disorder_end` define a piecewise
linear disorder profile from the top to the bottom of the grid (values
in \[0, 1\]). `mid_point` sets where the middle value falls (default
0.5).

``` r
schotter_core(
  disorder_start = 0,
  disorder_mid   = 1,
  disorder_end   = 0,
  seed = 404
)
```

![](schotter_files/figure-html/disorder-bell-1.png)

Disorder rises then falls: ordered at top and bottom, chaotic in the
middle.

``` r
schotter_core(
  disorder_start = 1,
  disorder_mid   = 0.3,
  disorder_end   = 0,
  seed = 404
)
```

![](schotter_files/figure-html/disorder-top-1.png)

Disorder starts high and subsides: the grid settles into order from top
to bottom.

Setting all three to 0 produces a perfect grid; setting all to 1 gives
maximum chaos throughout.

------------------------------------------------------------------------

## Colour gradients

`colour_start`, `colour_mid`, and `colour_end` interpolate the stroke
colour across the grid using the same piecewise profile as disorder.

``` r
schotter_core(
  disorder_start = 0,
  disorder_mid   = 1,
  disorder_end   = 0,
  colour_start   = "#2d3142",
  colour_mid     = "#ef8354",
  colour_end     = "#2d3142",
  seed = 404
)
```

![](schotter_files/figure-html/colour-gradient-1.png)

Here the calm rows are dark navy and the chaotic centre burns orange —
the colour and disorder gradients reinforce each other.

------------------------------------------------------------------------

## Filled shapes

Pass fill colours via `fill_start`, `fill_mid`, and `fill_end`. They
follow the same piecewise interpolation, so fill and stroke can be kept
in sync or allowed to diverge.

``` r
schotter_core(
  disorder_start = 0,
  disorder_mid   = 1,
  disorder_end   = 1,
  colour_start   = "white",
  colour_mid     = "white",
  colour_end     = "white",
  fill_start     = "#1b4965",
  fill_mid       = "#ca6702",
  fill_end       = "#1b4965",
  bg             = "#0d1b2a",
  line_width     = 0.2,
  seed = 404
)
```

![](schotter_files/figure-html/filled-1.png)

A dark background with contrasting fills turns the grid into something
closer to a mosaic than a line drawing.

------------------------------------------------------------------------

## Hexagons

Replace the `shape` argument to switch from squares to hexagons.
`shape_hexagon(pointy_top = TRUE)` (the default) offsets alternating
rows; `pointy_top = FALSE` offsets alternating columns instead.

``` r
schotter_core(
  shape          = shape_hexagon(pointy_top = TRUE),
  n_col          = 10,
  n_row          = 14,
  size           = 4,
  disorder_start = 0,
  disorder_mid   = 1,
  disorder_end   = 0.2,
  colour_start   = "#1b4965",
  colour_mid     = "#ca6702",
  colour_end     = "#005f73",
  seed = 404
)
```

![](schotter_files/figure-html/hex-pointy-1.png)

Pointy-top hexagons (offset rows).

``` r
schotter_core(
  shape          = shape_hexagon(pointy_top = FALSE),
  n_col          = 10,
  n_row          = 14,
  size           = 4,
  disorder_start = 0,
  disorder_mid   = 1,
  disorder_end   = 0.2,
  colour_start   = "#1b4965",
  colour_mid     = "#ca6702",
  colour_end     = "#005f73",
  seed = 404
)
```

![](schotter_files/figure-html/hex-flat-1.png)

Flat-top hexagons (offset columns).

------------------------------------------------------------------------

## Triangles

[`shape_triangle()`](../reference/shape_triangle.md) fills the grid with
alternating up- and down-pointing equilateral triangles. The `point_up`
argument flips the initial orientation of each pair.

``` r
schotter_core(
  shape          = shape_triangle(),
  n_col          = 18,
  n_row          = 18,
  size           = 4,
  disorder_start = 0,
  disorder_mid   = 0.8,
  disorder_end   = 0,
  colour_start   = "#2d3142",
  colour_mid     = "#ef8354",
  colour_end     = "#2d3142",
  seed = 404
)
```

![](schotter_files/figure-html/triangles-1.png)

Because disorder peaks in the middle and returns to order at the bottom,
the triangles emerge from chaos back into a tidy grid — an inversion of
the original *Schotter* concept.

------------------------------------------------------------------------

## Combining everything

Here is a more elaborate example using fills, a dark background, and a
late-peaking disorder profile (`mid_point = 0.7`):

``` r
schotter_core(
  shape          = shape_hexagon(pointy_top = TRUE),
  n_col          = 10,
  n_row          = 18,
  size           = 5,
  disorder_start = 0,
  disorder_mid   = 1,
  disorder_end   = 0,
  mid_point      = 0.7,
  max_rotation   = pi / 3,
  colour_start   = "#e9c46a",
  colour_mid     = "#e76f51",
  colour_end     = "#264653",
  fill_start     = "#264653",
  fill_mid       = "#e9c46a",
  fill_end       = "#264653",
  bg             = "#1a1a2e",
  line_width     = 0.4,
  seed = 404
)
```

![](schotter_files/figure-html/elaborate-1.png)

------------------------------------------------------------------------

## Key parameters at a glance

| Parameter | What it controls |
|----|----|
| `shape` | Shape constructor: [`shape_square()`](../reference/shape_square.md), [`shape_hexagon()`](../reference/shape_hexagon.md), [`shape_triangle()`](../reference/shape_triangle.md) |
| `n_col`, `n_row` | Grid dimensions |
| `size` | Shape size (circumradius) |
| `disorder_start/mid/end` | Disorder intensity at top, midpoint, and bottom of the grid |
| `mid_point` | Where `disorder_mid` is applied (0–1, default 0.5) |
| `max_translation` | Maximum jitter as a proportion of `size` |
| `max_rotation` | Maximum rotation in radians |
| `colour_*` / `fill_*` | Piecewise stroke and fill colour profiles |
| `bg` | Background colour |
| `seed` | Random seed for reproducibility |
