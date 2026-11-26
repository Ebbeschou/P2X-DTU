# ---------------------------------------------------------------------------
# Kør fra mappen "Final report/julia":
#
#   julia --project=. run.jl          # scenarie A (AEL + Li-ion)
#   julia --project=. run.jl B        # scenarie B (SOEC + Na-ion)
#   julia --project=. run.jl A B      # begge
#   julia --project=. run.jl C D      # krydskombinationer (SOEC + Li-ion, AEL + Na-ion)
#
# Første gang: julia --project=. -e "using Pkg; Pkg.instantiate()"
# ---------------------------------------------------------------------------
include("data.jl")
include("model.jl")

const CSV_PATH = joinpath(@__DIR__, "..", "ProductionConsumptionSettlement.csv")
const OUT_DIR  = joinpath(@__DIR__, "results")

# <-- VALG: nothing = solveren vælger batteriets effekt og energi frit,
#           4.0     = effekt låst til energi / 4 h som i Scenarier.ipynb
const BATTERY_DURATION_H = nothing

data = load_data(CSV_PATH)
check_data(data)
mkpath(OUT_DIR)

for key in (isempty(ARGS) ? ["A"] : ARGS)
    sc = SCENARIOS[key]
    println("\nLøser scenarie $(sc.name) ...")
    m = build_model(data, sc; battery_duration_h = BATTERY_DURATION_H)
    t = @elapsed res = solve_model!(m, data, sc)
    println("Løst på $(round(t, digits = 1)) s")
    print_results(sc, res)

    CSV.write(joinpath(OUT_DIR, "scenario_$(key)_hourly.csv"), res.hourly)
    CSV.write(joinpath(OUT_DIR, "scenario_$(key)_summary.csv"),
              DataFrame(key = first.(res.summary), value = last.(res.summary)))
    println("Gemt i results/scenario_$(key)_*.csv")
end
