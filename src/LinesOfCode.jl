module LinesOfCode

using Dates

export LocPoint,
       source_loc,
       load_history,
       upsert_history!,
       render_trend,
       render_badge,
       update_metrics!,
       setup!

struct LocPoint
    day::Date
    loc::Int
end

"""
    source_loc(root::AbstractString = ".") -> Int

Count source lines of code in `src/**/*.jl`, excluding blank lines, line comments,
and standalone triple-quoted docstring blocks.
"""
function source_loc(root::AbstractString = ".")::Int
    srcroot = joinpath(root, "src")
    isdir(srcroot) || return 0

    total = 0
    for (dir, _, files) in walkdir(srcroot)
        for file in files
            endswith(file, ".jl") || continue
            total += file_loc(joinpath(dir, file))
        end
    end
    return total
end

function file_loc(path::AbstractString)::Int
    lines = readlines(path)
    indoc = false
    delim = ""
    code = 0

    for line in lines
        s = strip(line)

        if indoc
            if occursin(delim, s)
                indoc = false
                delim = ""
            end
            continue
        end

        isempty(s) && continue
        startswith(s, "#") && continue

        if startswith(s, "\"\"\"") || startswith(s, "'''")
            d = startswith(s, "\"\"\"") ? "\"\"\"" : "'''"
            if count_substr(s, d) < 2
                indoc = true
                delim = d
            end
            continue
        end

        code += 1
    end

    return code
end

function count_substr(s::AbstractString, sub::AbstractString)::Int
    n = 0
    i = firstindex(s)
    while i <= lastindex(s)
        j = findnext(sub, s, i)
        j === nothing && break
        n += 1
        i = nextind(s, last(j))
    end
    return n
end

"""
    load_history(path::AbstractString) -> Vector{LocPoint}

Load `date,loc` CSV history.
"""
function load_history(path::AbstractString)::Vector{LocPoint}
    isfile(path) || return LocPoint[]

    points = LocPoint[]
    for (idx, raw) in enumerate(readlines(path))
        line = strip(raw)
        isempty(line) && continue
        if idx == 1 && startswith(line, "date,loc")
            continue
        end

        parts = split(line, ",")
        length(parts) == 2 || continue
        d = tryparse(Date, strip(parts[1]))
        v = tryparse(Int, strip(parts[2]))
        (d === nothing || v === nothing) && continue
        push!(points, LocPoint(d, v))
    end

    sort!(points, by = p -> p.day)
    return points
end

"""
    upsert_history!(path, day, loc)

Insert or update a `date,loc` datapoint and write CSV back to disk.
"""
function upsert_history!(path::AbstractString, day::Date, loc::Int)::Vector{LocPoint}
    points = load_history(path)
    idx = findfirst(p -> p.day == day, points)
    if idx === nothing
        push!(points, LocPoint(day, loc))
    else
        points[idx] = LocPoint(day, loc)
    end
    sort!(points, by = p -> p.day)

    mkpath(dirname(path))
    open(path, "w") do io
        println(io, "date,loc")
        for p in points
            println(io, string(p.day), ",", p.loc)
        end
    end

    return points
end

"""
    render_trend(points; width=720, height=220, pad=28) -> String

Render a lightweight LOC-over-time SVG line chart.
"""
function render_trend(points::Vector{LocPoint}; width::Int = 720, height::Int = 220, pad::Int = 28)::String
    innerw = width - 2pad
    innerh = height - 2pad

    if isempty(points)
        return """
<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"$width\" height=\"$height\" viewBox=\"0 0 $width $height\" role=\"img\" aria-label=\"LOC history\">
  <rect width=\"100%\" height=\"100%\" fill=\"#ffffff\"/>
  <text x=\"$(width ÷ 2)\" y=\"$(height ÷ 2)\" text-anchor=\"middle\" fill=\"#6b7280\" font-size=\"14\" font-family=\"ui-sans-serif,system-ui,-apple-system,Segoe UI,Roboto\">No LOC data yet</text>
</svg>
"""
    end

    locs = getfield.(points, :loc)
    minloc = minimum(locs)
    maxloc = maximum(locs)
    yspan = max(maxloc - minloc, 1)
    xspan = max(length(points) - 1, 1)

    xat(i) = pad + innerw * (i - 1) / xspan
    yat(loc) = pad + innerh * (1 - (loc - minloc) / yspan)

    linepoints = ["$(round(xat(i), digits=2)),$(round(yat(points[i].loc), digits=2))" for i in eachindex(points)]
    polyline = join(linepoints, " ")

    fillpoints = ["$pad,$(height - pad)", linepoints..., "$(width - pad),$(height - pad)"]
    polygon = join(fillpoints, " ")

    lastx = round(xat(length(points)), digits = 2)
    lasty = round(yat(points[end].loc), digits = 2)
    latest = points[end].loc

    return """
<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"$width\" height=\"$height\" viewBox=\"0 0 $width $height\" role=\"img\" aria-label=\"LOC history\">
  <defs>
    <linearGradient id=\"locFill\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\">
      <stop offset=\"0%\" stop-color=\"#2563eb\" stop-opacity=\"0.22\"/>
      <stop offset=\"100%\" stop-color=\"#2563eb\" stop-opacity=\"0.03\"/>
    </linearGradient>
  </defs>
  <rect width=\"100%\" height=\"100%\" fill=\"#ffffff\"/>
  <line x1=\"$pad\" y1=\"$(height - pad)\" x2=\"$(width - pad)\" y2=\"$(height - pad)\" stroke=\"#e5e7eb\"/>
  <line x1=\"$pad\" y1=\"$pad\" x2=\"$pad\" y2=\"$(height - pad)\" stroke=\"#e5e7eb\"/>
  <polygon points=\"$polygon\" fill=\"url(#locFill)\"/>
  <polyline points=\"$polyline\" fill=\"none\" stroke=\"#2563eb\" stroke-width=\"2.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>
  <circle cx=\"$lastx\" cy=\"$lasty\" r=\"4\" fill=\"#2563eb\"/>
  <text x=\"$(width - pad)\" y=\"$(pad - 8)\" text-anchor=\"end\" fill=\"#374151\" font-size=\"12\" font-family=\"ui-sans-serif,system-ui,-apple-system,Segoe UI,Roboto\">LOC: $latest</text>
</svg>
"""
end

"""
    render_badge(loc::Int) -> String

Render a compact static SVG badge for current LOC.
"""
function render_badge(loc::Int)::String
    label = "LOC"
    value = string(loc)
    labelw = 34
    valuew = max(28, 8 * ncodeunits(value) + 10)
    totalw = labelw + valuew

    return """
<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"$totalw\" height=\"20\" role=\"img\" aria-label=\"$label: $value\">
  <linearGradient id=\"s\" x2=\"0\" y2=\"100%\">
    <stop offset=\"0\" stop-color=\"#bbb\" stop-opacity=\".1\"/>
    <stop offset=\"1\" stop-opacity=\".1\"/>
  </linearGradient>
  <clipPath id=\"r\"><rect width=\"$totalw\" height=\"20\" rx=\"3\" fill=\"#fff\"/></clipPath>
  <g clip-path=\"url(#r)\">
    <rect width=\"$labelw\" height=\"20\" fill=\"#555\"/>
    <rect x=\"$labelw\" width=\"$valuew\" height=\"20\" fill=\"#2563eb\"/>
    <rect width=\"$totalw\" height=\"20\" fill=\"url(#s)\"/>
  </g>
  <g fill=\"#fff\" text-anchor=\"middle\" font-family=\"DejaVu Sans,Verdana,Geneva,sans-serif\" font-size=\"11\">
    <text x=\"17\" y=\"15\" fill=\"#010101\" fill-opacity=\".3\">$label</text>
    <text x=\"17\" y=\"14\">$label</text>
    <text x=\"$(labelw + valuew / 2)\" y=\"15\" fill=\"#010101\" fill-opacity=\".3\">$value</text>
    <text x=\"$(labelw + valuew / 2)\" y=\"14\">$value</text>
  </g>
</svg>
"""
end

function metric_paths(root::AbstractString)
    base = joinpath(root, ".github", "metrics", "LinesOfCode")
    return (
        history = joinpath(base, "history.csv"),
        trend = joinpath(base, "loc-history.svg"),
        badge = joinpath(base, "loc-badge.svg"),
    )
end

"""
    update_metrics!(root="."; day=today())

Count source LOC, update history CSV, regenerate SVG trend graph, and regenerate LOC badge.
"""
function update_metrics!(root::AbstractString = "."; day::Date = today())::Tuple{Int, Vector{LocPoint}}
    paths = metric_paths(root)
    loc = source_loc(root)
    points = upsert_history!(paths.history, day, loc)

    mkpath(dirname(paths.trend))
    write(paths.trend, render_trend(points))
    write(paths.badge, render_badge(loc))

    return loc, points
end

function ensure_readme!(root::AbstractString)
    path = joinpath(root, "README.md")
    isfile(path) || return false

    badgeline = "![LOC Badge](.github/metrics/LinesOfCode/loc-badge.svg)"
    trendline = "![LOC Trend](.github/metrics/LinesOfCode/loc-history.svg)"
    readme = read(path, String)
    lines = split(readme, '\n')

    # Keep a single LOC badge and place it in the top badge area.
    lines = filter(line -> !occursin("loc-badge.svg", line), lines)
    insertat = 1
    titleidx = findfirst(line -> startswith(strip(line), "#"), lines)
    if titleidx !== nothing
        insertat = titleidx + 1
        while insertat <= length(lines)
            s = strip(lines[insertat])
            if isempty(s) || startswith(s, "[!") || startswith(s, "![")
                insertat += 1
                continue
            end
            break
        end
    end
    insert!(lines, insertat, badgeline)
    readme = join(lines, "\n")

    changed = false
    if !occursin("loc-history.svg", readme)
        if occursin("## LOC Trend", readme)
            readme = replace(readme, "## LOC Trend" => "## LOC Trend\n\n$trendline")
        else
            readme *= "\n## LOC Trend\n\n$trendline\n"
        end
        changed = true
    end

    final = readme
    if final != read(path, String)
        write(path, final)
        return true
    end
    return changed
end

function write_workflow!(root::AbstractString)
    wdir = joinpath(root, ".github", "workflows")
    mkpath(wdir)
    path = joinpath(wdir, "loc-trend.yml")
    content = """
name: LOC Trend

on:
  push:
    branches: [\"main\"]

permissions:
  contents: write

jobs:
  update-loc-trend:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Julia
        uses: julia-actions/setup-julia@v2
        with:
          version: '1'

      - name: Update LOC metrics
        run: julia --project -e 'using LinesOfCode; LinesOfCode.update_metrics!()'

      - name: Commit changes
        run: |
          if git diff --quiet -- .github/metrics/LinesOfCode/history.csv .github/metrics/LinesOfCode/loc-history.svg .github/metrics/LinesOfCode/loc-badge.svg; then
            echo \"No LOC changes to commit\"
            exit 0
          fi
          git config user.name \"github-actions[bot]\"
          git config user.email \"41898282+github-actions[bot]@users.noreply.github.com\"
          git add .github/metrics/LinesOfCode/history.csv .github/metrics/LinesOfCode/loc-history.svg .github/metrics/LinesOfCode/loc-badge.svg
          git commit -m \"Update LOC trend\"
          git push
"""
    write(path, content)
    return path
end

"""
    setup!(root="."; touchReadme=true)

Scaffold GitHub Actions workflow and README embeds for LOC trend automation.
"""
function setup!(root::AbstractString = "."; touchReadme::Bool = true)
    workflow = write_workflow!(root)
    readmeChanged = touchReadme ? ensure_readme!(root) : false
    loc, points = update_metrics!(root)
    return (workflow = workflow, readmeChanged = readmeChanged, loc = loc, points = points)
end

end
