# gart <img src="man/figures/logo.png" align="right" height="139" alt="gart logo" />

`gart` creates [Schotter](https://en.wikipedia.org/wiki/Georg_Nees)-style generative art using `ggplot2`. 
Inspired by Georg Nees' 1968 artwork *Schotter* ("Gravel"), the package generates grids of shapes whose positions and orientations become increasingly disordered across the grid, with full control over shape type, disorder profile, and colour.

## Installation

```r
# install.packages("pak")
pak::pak("garthtarr/gart")
```

## Usage


See the [Schotter vignette](https://garthtarr.github.io/gart/articles/schotter.html) for
a full walkthrough of shapes, disorder profiles, colour gradients, and filled shapes.

## Inspiration

- Zellyn Hunter's [*Schotter - Georg Nees - Part 1*](https://zellyn.com/2024/06/schotter-1/)
  — traces the original ALGOL source and recovers the random seeds needed to reproduce
  Nees' exact output.
- Jonathan Carroll's [*Schotter Plots in R*](https://jcarroll.com.au/2026/04/17/schotter-plots-in-r/)
  — translates the Python version into base R and explores colour variations.
