#!/usr/bin/env julia

include(joinpath(@__DIR__, "..", "src", "LinesOfCode.jl"))
using .LinesOfCode

root = normpath(joinpath(@__DIR__, ".."))
loc, points = update_metrics!(root)
println("Updated LOC metrics: $(loc) source lines across $(length(points)) datapoints")
