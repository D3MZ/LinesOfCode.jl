# LinesOfCode

> [!WARNING]
> **Deprecated and archived.** This package is no longer maintained. For current
> source-code counts, use a maintained counter such as [Tokei](https://github.com/XAMPPRocky/tokei),
> [scc](https://github.com/boyter/scc), or [cloc](https://github.com/AlDanial/cloc).
> The repository is retained for historical reference and may be revived later.

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://D3MZ.github.io/LinesOfCode.jl/stable/)
[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://D3MZ.github.io/LinesOfCode.jl/dev/)
[![Build Status](https://github.com/D3MZ/LinesOfCode.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/D3MZ/LinesOfCode.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![Coverage](https://codecov.io/gh/D3MZ/LinesOfCode.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/D3MZ/LinesOfCode.jl)

![LOC Badge](.github/metrics/LinesOfCode/loc-badge.svg)
LinesOfCode tracks source LOC for `src/**/*.jl` and publishes both:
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
setup!()
```

This creates:
- `.github/workflows/loc-trend.yml`
- `.github/metrics/LinesOfCode/history.csv`
- `.github/metrics/LinesOfCode/loc-history.svg`

Then commit those files and push to `main`.

## Manual Run

```julia
using LinesOfCode
update_metrics!()
```

## LOC Trend


![LOC Trend](.github/metrics/LinesOfCode/loc-history.svg)
