using LinesOfCode
using Test
using Dates

@testset "LinesOfCode.jl" begin
    @testset "source_loc excludes blanks comments docstrings" begin
        tmp = mktempdir()
        mkpath(joinpath(tmp, "src"))

        write(
            joinpath(tmp, "src", "Example.jl"),
            join(
                [
                    "module Example",
                    "",
                    "# comment only",
                    "\"\"\"A docstring\"\"\"",
                    "f(x) = x + 1 # inline comment",
                    "",
                    "\"\"\"",
                    "Multi-line docstring block",
                    "\"\"\"",
                    "g(x) = x * 2",
                    "",
                    "h = begin",
                    "    y = 2",
                    "    y + 3",
                    "end",
                    "",
                    "data = [",
                    "    1,",
                    "    2,",
                    "]",
                    "",
                    "end",
                    "",
                ],
                "\n",
            ),
        )

        @test source_loc(tmp) == 12
    end

    @testset "upsertHistory writes and updates by day" begin
        tmp = mktempdir()
        history = joinpath(tmp, "history.csv")

        points = upsert_history!(history, Date(2026, 2, 5), 100)
        @test length(points) == 1
        @test points[1].loc == 100

        points = upsert_history!(history, Date(2026, 2, 5), 110)
        @test length(points) == 1
        @test points[1].loc == 110

        points = upsert_history!(history, Date(2026, 2, 6), 125)
        @test length(points) == 2
        @test points[end].loc == 125
    end

    @testset "renderers emit svg" begin
        points = [
            LocPoint(Date(2026, 2, 5), 100),
            LocPoint(Date(2026, 2, 6), 120),
        ]

        trend = render_trend(points)
        @test occursin("<svg", trend)
        @test occursin("LOC: 120", trend)

        badge = render_badge(120)
        @test occursin("<svg", badge)
        @test occursin("LOC", badge)
        @test occursin("120", badge)
    end

    @testset "setupGithub scaffolds workflow and metrics" begin
        tmp = mktempdir()
        mkpath(joinpath(tmp, "src"))
        write(joinpath(tmp, "src", "Main.jl"), "x = 1\n")
        write(joinpath(tmp, "README.md"), "# Demo\n")

        result = setup!(tmp)

        @test isfile(result.workflow)
        @test isfile(joinpath(tmp, ".github", "metrics", "LinesOfCode", "history.csv"))
        @test isfile(joinpath(tmp, ".github", "metrics", "LinesOfCode", "loc-history.svg"))
        @test isfile(joinpath(tmp, ".github", "metrics", "LinesOfCode", "loc-badge.svg"))

        readme = read(joinpath(tmp, "README.md"), String)
        @test occursin("loc-badge.svg", readme)
        @test occursin("loc-history.svg", readme)
        @test findfirst("loc-badge.svg", readme) < findfirst("## LOC Trend", readme)
    end
end
