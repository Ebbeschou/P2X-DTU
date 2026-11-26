# ===========================================================================
#  run.jl – DEN ENESTE FIL DU SKAL KØRE
#
#  data.jl og model.jl bliver hentet automatisk herfra (include nedenfor).
#  Du ændrer kun i sektionen "INDSTILLINGER" og kører så, fra mappen
#  "Final report/julia":
#
#      julia --project=. run.jl          # kører scenarierne i SCENARIER_DER_KOERES
#      julia --project=. run.jl B        # kører kun B (overstyrer listen)
#      julia --project=. run.jl A B C D  # kører alle fire
#
#  Første gang på en ny computer:
#      julia --project=. -e "using Pkg; Pkg.instantiate()"
# ===========================================================================

# ============================ INDSTILLINGER ================================

# Hvilke scenarier skal køres, når man ikke skriver noget efter run.jl?
#   "A" = AEL  + Li-ion      "B" = SOEC + Na-ion
#   "C" = SOEC + Li-ion      "D" = AEL  + Na-ion
const SCENARIER_DER_KOERES = ["B"]

# Batteriets varighed: nothing = solveren vælger effekt og energi frit
#                      4.0     = effekt låst til energi / 4 h (som notebooken)
const BATTERY_DURATION_H = 4

# Elektrolysens driftsgrænser: true = brug tabellen nedenfor
#                               false = helt fri drift (som de første kørsler)
const DRIFTSGRAENSER_PAA = true

# Løsning C: true = FT-biprodukterne (33,3 PJ benzin + lette produkter, de 40 % af
# FT-væskerne der ikke er kerosen) bruges i industrien og erstatter en del af dens
# elforbrug. false = de bruges ikke (som de første kørsler). Filnavne får "_FTind".
const FT_BYPRODUCTS_TO_INDUSTRY = false

# Elektrolysen er en flåde af moduler. I hver time PRODUCERER en del af
# kapaciteten brint, resten står i VARM STANDBY (aldrig kold).
#   standby : strøm til varm standby, andel af kapaciteten   (0.05 = 5 %)
#   min_load: mindste last for den del der producerer        (0.15 = 15 %)
#   ramp    : max ændring i last pr. time, andel af kapacitet (nothing = fri)
#   min_up_h: minimum driftstid i timer efter start            (1 = ingen grænse)
#
#                       standby       min_load       ramp          min_up_h
const ELY_DRIFT = Dict(
    "SOEC" => (standby = 0.05, min_load = 0.15, ramp = 0.3,     min_up_h = 4),
    "AEL"  => (standby = 0.03, min_load = 0.20, ramp = nothing, min_up_h = 1),
)
# Kilder/intervaller: standby SOEC 2–10 %, AEL 1–5 %; min. last SOEC 10–20 %,
# AEL 15–20 %. Rampe og min. driftstid for SOEC er skøn (ingen kilde endnu).

# ========================== HERFRA SKAL DU IKKE RETTE ======================

include("data.jl")
include("model.jl")

const CSV_PATH = joinpath(@__DIR__, "..", "ProductionConsumptionSettlement.csv")
const OUT_DIR  = joinpath(@__DIR__, "results")

data = load_data(CSV_PATH)
check_data(data)
mkpath(OUT_DIR)

for key in (isempty(ARGS) ? SCENARIER_DER_KOERES : uppercase.(ARGS))
    haskey(SCENARIOS, key) || error("Ukendt scenarie '$key'. Vælg mellem A, B, C, D.")
    sc = SCENARIOS[key]
    op = DRIFTSGRAENSER_PAA ? ELY_DRIFT[sc.ely.tech] : ELY_OP_FREE

    # Filnavn får tillæg, så kørsler med forskellige indstillinger ikke
    # overskriver hinanden
    tag = (DRIFTSGRAENSER_PAA ? "_drift" : "") *
          (BATTERY_DURATION_H !== nothing ? "_bat$(BATTERY_DURATION_H)h" : "") *
          (FT_BYPRODUCTS_TO_INDUSTRY ? "_FTind" : "")

    println("\nLøser scenarie $(sc.name)")
    println("  Elektrolyse: standby $(100op.standby) %, min. last $(100op.min_load) %, " *
            "rampe $(op.ramp === nothing ? "fri" : "$(100op.ramp) %/h"), " *
            "min. driftstid $(op.min_up_h) h")
    println("  Batteri: $(BATTERY_DURATION_H === nothing ? "frit valg af varighed" :
                          "varighed låst til $(BATTERY_DURATION_H) h")")
    m = build_model(data, sc; battery_duration_h = BATTERY_DURATION_H, ely_op = op,
                    ft_byproducts_to_industry = FT_BYPRODUCTS_TO_INDUSTRY)
    t = @elapsed res = solve_model!(m, data, sc; ft_byproducts_to_industry = FT_BYPRODUCTS_TO_INDUSTRY)
    println("Løst på $(round(t, digits = 1)) s")
    print_results(sc, res)

    CSV.write(joinpath(OUT_DIR, "scenario_$(key)$(tag)_hourly.csv"), res.hourly)
    CSV.write(joinpath(OUT_DIR, "scenario_$(key)$(tag)_summary.csv"),
              DataFrame(key = first.(res.summary), value = last.(res.summary)))
    println("Gemt i results/scenario_$(key)$(tag)_*.csv")
end
