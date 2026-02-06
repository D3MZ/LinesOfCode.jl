using LinesOfCode
using Documenter

DocMeta.setdocmeta!(LinesOfCode, :DocTestSetup, :(using LinesOfCode); recursive=true)

makedocs(;
    modules=[LinesOfCode],
    authors="Demetrius Michael <arrrwalktheplank@gmail.com>",
    sitename="LinesOfCode.jl",
    format=Documenter.HTML(;
        canonical="https://D3MZ.github.io/LinesOfCode.jl",
        edit_link="main",
        assets=String[],
    ),
    pages=[
        "Home" => "index.md",
    ],
)

deploydocs(;
    repo="github.com/D3MZ/LinesOfCode.jl",
    devbranch="main",
)
