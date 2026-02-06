# LinesOfCode

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://D3MZ.github.io/LinesOfCode.jl/stable/)
[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://D3MZ.github.io/LinesOfCode.jl/dev/)
[![Build Status](https://github.com/D3MZ/LinesOfCode.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/D3MZ/LinesOfCode.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![Coverage](https://codecov.io/gh/D3MZ/LinesOfCode.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/D3MZ/LinesOfCode.jl)

LinesOfCode tracks source LOC for `src/**/*.jl` and publishes both:
- a badge (`.github/metrics/LinesOfCode/loc-badge.svg`)
- a trend graph (`.github/metrics/LinesOfCode/loc-history.svg`)

## Install

```julia
using Pkg
Pkg.add("LinesOfCode")
```

## Setup

Run this once in your project root:

```julia
using LinesOfCode
setupGithub!()
```

This creates:
- `.github/workflows/loc-trend.yml`
- `.github/metrics/LinesOfCode/history.csv`
- `.github/metrics/LinesOfCode/loc-history.svg`
- `.github/metrics/LinesOfCode/loc-badge.svg`

Then commit those files and push to `main`.

## Manual Run

```julia
using LinesOfCode
updateMetrics!()
```

## LOC Trend

![LOC Badge](.github/metrics/LinesOfCode/loc-badge.svg)

![LOC Trend](.github/metrics/LinesOfCode/loc-history.svg)
