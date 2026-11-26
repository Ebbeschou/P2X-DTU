# ---------------------------------------------------------------------------
# model.jl – lineær optimering (LP) af hele systemet for ét år, time for time.
#
# I stedet for regel-baseret dispatch + grid search (Scenarier.ipynb afsnit
# 13-14) finder solveren SAMTIDIG den billigste størrelse af
#   vind + sol, elektrolyse, batteri (energi og effekt hver for sig),
#   biomasse-kraftvarme og syntese-anlæg (NH3, FT)
# og den optimale drift i alle 8736 timer.
#
# Enheder i modellen: GW / GWh (pr. time er GW = GWh) og M€. Det holder tallene
# pæne for solveren.
# ---------------------------------------------------------------------------
using JuMP, HiGHS

crf(n, r) = r * (1 + r)^n / ((1 + r)^n - 1)   # annuitetsfaktor

# --- Fælles antagelser (Scenarier.ipynb afsnit 1-4 og 12) ------------------
const COMMON = (
    eta_H2_NH3   = 0.797,     # H2 -> e-ammoniak
    eta_H2_jet   = 0.45,      # H2 -> e-kerosen
    jet_share_FT = 0.60,      # kerosen = 60 % af FT-væskerne
    biomass_PJ   = 150.0,     # max biomasse pr. år, 1:1 leveret energi
    price_el     = 30.0,      # €/MWh for al produceret vind + sol (inkl. curtailment)
    r            = 0.04,      # diskonteringsrente
    NH3 = (capex = 1.3e6, fom = 39000, life = 30),                   # pr. MW NH3
    FT  = (capex = 1.6e6, fom_mwh = 12.7, vom = 4.2, life = 25),     # pr. MW væsker
    CHP = (capex = 0.95e6, life = 25),                               # pr. MW
    CO2_bio_Mt_per_PJ = 12 / 150, capture_rate = 0.90,
)

# --- Scenarier --------------------------------------------------------------
const ELY = (
    AEL  = (tech = "AEL",  eta = 0.660, capex = 0.55e6, fom = 27500, life = 25),
    SOEC = (tech = "SOEC", eta = 0.873, capex = 0.60e6, fom = 18000, life = 20),
)
const BAT = (
    LiIon = (tech = "Li-ion", eta = 0.85, e = 0.10e6, p = 0.09e6, fom_frac = 0.025, life = 20),
    NaIon = (tech = "Na-ion", eta = 0.90, e = 0.10e6 * 229 / 200, p = 0.09e6,
             fom_frac = 0.025, life = 20),
)
const SCENARIOS = Dict(
    "A" => (name = "A: AEL + Li-ion",  ely = ELY.AEL,  bat = BAT.LiIon),
    "B" => (name = "B: SOEC + Na-ion", ely = ELY.SOEC, bat = BAT.NaIon),
    # Krydskombinationer
    "C" => (name = "C: SOEC + Li-ion", ely = ELY.SOEC, bat = BAT.LiIon),
    "D" => (name = "D: AEL + Na-ion",  ely = ELY.AEL,  bat = BAT.NaIon),
)

# Elektrolysens drift, når intet er angivet: helt fri (som de første kørsler)
const ELY_OP_FREE = (standby = 0.0, min_load = 0.0, ramp = nothing, min_up_h = 1)

"""
    build_model(data, sc; battery_duration_h = nothing, ws_factor = nothing,
                ely_op = ELY_OP_FREE, ft_byproducts_to_industry = false)

Bygger LP'en.
* `battery_duration_h = 4.0` låser batteriets effekt til energi/4 h (som i
  notebooken); `nothing` lader solveren vælge effekt og energi frit.
* `ws_factor` kan låse vind + sol til en faktor × årligt forbrug (til
  sammenligning med notebooken); `nothing` = vind + sol optimeres frit.
* `ely_op` = elektrolysens driftsgrænser (se run.jl):
    - `standby`  : strømforbrug i varm standby, andel af kapaciteten (0.05 = 5 %)
    - `min_load` : mindste last for den del der PRODUCERER brint (0.15 = 15 %)
    - `ramp`     : max ændring i last pr. time, andel af kapaciteten; `nothing` = fri
    - `min_up_h` : minimum driftstid i timer, når en del er startet; 1 = ingen grænse

Elektrolysen ses som en flåde af mange moduler. `P_on[t]` er den del af
kapaciteten, der producerer brint i time t; resten (P_ely − P_on[t]) står i
varm standby. Det holder modellen lineær (ingen 0/1-variable).
"""
function build_model(data, sc; battery_duration_h = nothing, ws_factor = nothing,
                     ely_op = ELY_OP_FREE, ft_byproducts_to_industry = false)
    op = ely_op
    c   = COMMON
    T   = data.T
    D   = fixed_demand_GW(data; ft_byproducts_to_industry = ft_byproducts_to_industry)   # GW
    p   = data.ws_profile                      # summerer til 1
    GWh = PJ_TO_MWH / 1e3                      # GWh pr. PJ

    s_bat = sqrt(sc.bat.eta)                   # tab delt ligeligt op/afladning
    # Annuiserede omkostninger pr. enhed [M€/år pr. GW eller GWh]
    # Input er i €/MW og €/MWh:  1 €/MW = 1000 €/GW = 1e-3 M€/GW  -> divider med 1e3
    k_ely = (sc.ely.capex * crf(sc.ely.life, c.r) + sc.ely.fom) / 1e3
    k_NH3 = (c.NH3.capex * crf(c.NH3.life, c.r) + c.NH3.fom) / 1e3
    k_FT  =  c.FT.capex  * crf(c.FT.life, c.r) / 1e3
    k_E   =  sc.bat.e * (crf(sc.bat.life, c.r) + sc.bat.fom_frac) / 1e3
    k_P   =  sc.bat.p * (crf(sc.bat.life, c.r) + sc.bat.fom_frac) / 1e3
    k_CHP =  c.CHP.capex * crf(c.CHP.life, c.r) / 1e3
    k_WS  =  c.price_el / 1e3                                            # 30 €/MWh = 0.03 M€/GWh
    # FT drift er proportional med den faste væskemængde -> konstant
    FT_liquids_GWh = DEMAND_PJ.aviation / c.jet_share_FT * GWh
    FT_opex = FT_liquids_GWh * (c.FT.fom_mwh + c.FT.vom) / 1e3           # M€/år

    m = Model(HiGHS.Optimizer)
    set_silent(m)

    # --- Kapaciteter (beslutningsvariable) ---
    @variable(m, WS    >= 0)    # årlig vind + sol produktion [GWh/år]
    @variable(m, P_ely >= 0)    # elektrolyse [GW el ind]
    @variable(m, E_bat >= 0)    # batteri energi [GWh]
    @variable(m, P_bat >= 0)    # batteri effekt [GW]
    @variable(m, P_chp >= 0)    # biomasse-kraftvarme [GW leveret]
    @variable(m, C_NH3 >= 0)    # ammoniak-syntese [GW NH3]
    @variable(m, C_FT  >= 0)    # FT-syntese [GW væsker]

    # --- Drift pr. time [GW] ---
    @variables(m, begin
        ely[1:T] >= 0       # el til elektrolyse
        ch[1:T]  >= 0       # opladning
        dis[1:T] >= 0       # afladning
        soc[1:T] >= 0       # batteriets ladetilstand [GWh]
        bio[1:T] >= 0       # biomasse leveret
        cur[1:T] >= 0       # curtailment
        h2n[1:T] >= 0       # H2 til ammoniak
        h2f[1:T] >= 0       # H2 til FT
    end)

    if ws_factor !== nothing
        total_demand = sum(D) + (DEMAND_PJ.shipping / c.eta_H2_NH3 +
                                 DEMAND_PJ.aviation / c.eta_H2_jet) / sc.ely.eta * GWh
        @constraint(m, WS == ws_factor * total_demand)
    end

    prev(t) = t == 1 ? T : t - 1               # cyklisk: time 0 = sidste time

    # 2) Elektrolysens drift: producerer / varm standby
    #    ely[t] = el der laver brint.  standby_el[t] = el til at holde resten varm.
    use_states = op.standby > 0 || op.min_load > 0 || op.min_up_h > 1
    if use_states
        @variable(m, P_on[1:T] >= 0)           # kapacitet der producerer [GW]
        @constraint(m, [t = 1:T], P_on[t] <= P_ely)
        @constraint(m, [t = 1:T], ely[t] <= P_on[t])
        # 2a) Minimumslast for den del der producerer
        @constraint(m, [t = 1:T], ely[t] >= op.min_load * P_on[t])
        # 2b) Varm standby: bruger strøm, laver ingen brint
        @expression(m, standby_el[t = 1:T], op.standby * (P_ely - P_on[t]))
        # 2c) Minimum driftstid: kapacitet startet inden for de sidste UT timer
        #     skal stadig producere
        if op.min_up_h > 1
            @variable(m, su[1:T] >= 0)         # kapacitet der starter i time t [GW]
            @constraint(m, [t = 1:T], su[t] >= P_on[t] - P_on[prev(t)])
            @constraint(m, [t = 1:T],
                P_on[t] >= sum(su[mod1(t - k, T)] for k in 0:op.min_up_h-1))
        end
    else
        @constraint(m, [t = 1:T], ely[t] <= P_ely)
        @expression(m, standby_el[t = 1:T], 0.0)
    end
    # 2d) Rampegrænse: max ændring i el til brint fra time t-1 til t
    if op.ramp !== nothing
        @constraint(m, [t = 1:T], ely[t] - ely[prev(t)] <=  op.ramp * P_ely)
        @constraint(m, [t = 1:T], ely[prev(t)] - ely[t] <=  op.ramp * P_ely)
    end

    # 1) Elbalance hver time: udbud = forbrug (inkl. standby-strøm)
    @constraint(m, balance[t = 1:T],
        WS * p[t] + dis[t] + bio[t] ==
        D[t] + ely[t] + standby_el[t] + ch[t] + cur[t])

    # 3) Syntese (ingen H2-lager: syntesen følger elektrolysen)
    @constraint(m, [t = 1:T], sc.ely.eta * ely[t] == h2n[t] + h2f[t])
    @constraint(m, [t = 1:T], c.eta_H2_NH3 * h2n[t] <= C_NH3)
    @constraint(m, [t = 1:T], c.eta_H2_jet / c.jet_share_FT * h2f[t] <= C_FT)
    # Brændstof lagres i tanke -> kun årsmålet skal nås
    @constraint(m, sum(c.eta_H2_NH3 * h2n[t] for t in 1:T) >= DEMAND_PJ.shipping * GWh)
    @constraint(m, sum(c.eta_H2_jet * h2f[t] for t in 1:T) >= DEMAND_PJ.aviation * GWh)

    # 4) Batteri (cyklisk: året slutter med samme SOC som det starter)
    @constraint(m, [t = 1:T],
        soc[t] == soc[t == 1 ? T : t - 1] + s_bat * ch[t] - dis[t] / s_bat)
    @constraint(m, [t = 1:T], soc[t] <= E_bat)
    @constraint(m, [t = 1:T], ch[t]  <= P_bat)
    @constraint(m, [t = 1:T], dis[t] <= P_bat)
    if battery_duration_h !== nothing
        @constraint(m, P_bat == E_bat / battery_duration_h)
    end

    # 5) Biomasse: begrænset kapacitet og årlig mængde
    @constraint(m, [t = 1:T], bio[t] <= P_chp)
    @constraint(m, sum(bio) <= c.biomass_PJ * GWh)

    # --- Objekt: samlede årlige omkostninger [M€/år] ---
    @expression(m, cost_WS,  k_WS * WS)
    @expression(m, cost_ely, k_ely * P_ely)
    @expression(m, cost_NH3, k_NH3 * C_NH3)
    @expression(m, cost_FT,  k_FT * C_FT + FT_opex)
    @expression(m, cost_bat, k_E * E_bat + k_P * P_bat)
    @expression(m, cost_CHP, k_CHP * P_chp)
    @objective(m, Min, cost_WS + cost_ely + cost_NH3 + cost_FT + cost_bat + cost_CHP)

    return m
end

"""Løser modellen og samler resultaterne."""
"""
    fixed_demand_GW(data; ft_byproducts_to_industry = false)

Fast elforbrug pr. time [GW]. Med `ft_byproducts_to_industry = true` (løsning C) bruges
FT-biprodukterne (de 40 % af FT-væskerne, som ikke er kerosen: benzin og lette produkter,
33,3 PJ/år) i industrien som råvare/brændsel. De dækker så en del af industriens 180 PJ,
og industriens elforbrug falder tilsvarende (konstant hver time). Leveret energi er stadig 730 PJ.
"""
function fixed_demand_GW(data; ft_byproducts_to_industry = false)
    D = data.base_MWh ./ 1e3
    if ft_byproducts_to_industry
        FT_other_PJ = DEMAND_PJ.aviation / COMMON.jet_share_FT - DEMAND_PJ.aviation
        D = D .- FT_other_PJ * PJ_TO_MWH / 1e3 / data.T
    end
    return D
end

function solve_model!(m, data, sc; ft_byproducts_to_industry = false)
    optimize!(m)
    is_solved_and_feasible(m) || error("Ingen optimal løsning: $(termination_status(m))")

    v(x) = value.(x)
    GWh = PJ_TO_MWH / 1e3
    T   = data.T
    c   = COMMON
    ely = v(m[:ely]); bio = v(m[:bio])
    P_ely = value(m[:P_ely]); E_bat = value(m[:E_bat]); P_bat = value(m[:P_bat])
    WS = value(m[:WS])
    sb   = value.(m[:standby_el])                        # GW standby-strøm
    P_on = haskey(m, :P_on) ? v(m[:P_on]) : fill(P_ely, T)

    costs = Dict(
        "Vind + sol"         => value(m[:cost_WS]),
        "Elektrolyse ($(sc.ely.tech))" => value(m[:cost_ely]),
        "Ammoniak-syntese"   => value(m[:cost_NH3]),
        "FT-syntese"         => value(m[:cost_FT]),
        "Batteri ($(sc.bat.tech))" => value(m[:cost_bat]),
        "Biomasse-kraftvarme" => value(m[:cost_CHP]),
    )
    total = objective_value(m)                                         # M€/år
    delivered_MWh = sum(data.base_MWh) +
                    (DEMAND_PJ.shipping + DEMAND_PJ.aviation) * PJ_TO_MWH
    bio_PJ = sum(bio) / GWh

    summary = [
        "LCOE [€/MWh]"                    => total * 1e6 / delivered_MWh,
        "Samlet omkostning [mia. €/år]"   => total / 1e3,
        "Vind + sol [PJ]"                 => WS / GWh,
        "Vind + sol faktor ift. 2025"     => WS * 1e3 / data.ws_2025_MWh,
        "Elektrolyse [GW el]"             => P_ely,
        "Elektrolyse kapacitetsfaktor"    => P_ely > 0 ? sum(ely) / (P_ely * T) : 0.0,
        "Elektrolyse min. last [%]"       => P_ely > 0 ? max(0.0, 100 * minimum(ely) / P_ely) : 0.0,
        "Elektrolyse max rampe [%/h]"     => P_ely > 0 ? 100 * maximum(abs.(diff(ely))) / P_ely : 0.0,
        "Elektrolyse gns. andel i produktion [%]" => P_ely > 0 ? 100 * sum(P_on) / (P_ely * T) : 0.0,
        "Timer helt i standby"            => count(<(1e-3), P_on),
        "Standby-strøm [PJ]"              => sum(sb) / GWh,
        "Batteri energi [GWh]"            => E_bat,
        "Batteri effekt [GW]"             => P_bat,
        "Batteri varighed [h]"            => P_bat > 1e-6 ? E_bat / P_bat : 0.0,
        "Batteri tab [PJ]"                => (sum(v(m[:ch])) - sum(v(m[:dis]))) / GWh,
        "Biomasse-kraftvarme [GW]"        => value(m[:P_chp]),
        "Biomasse brugt [PJ]"             => bio_PJ,
        "Timer med biomasse"              => count(>(1e-6), bio),
        "NH3-syntese [GW]"                => value(m[:C_NH3]),
        "FT-syntese [GW væsker]"          => value(m[:C_FT]),
        "Curtailed [PJ]"                  => sum(v(m[:cur])) / GWh,
        "CO2 fanget [Mt]"                 => bio_PJ * c.CO2_bio_Mt_per_PJ * c.capture_rate,
    ]
    hourly = DataFrame(
        HourUTC = data.time,
        wind_solar_GW = WS .* data.ws_profile,
        fixed_demand_GW = fixed_demand_GW(data; ft_byproducts_to_industry = ft_byproducts_to_industry),
        electrolyser_GW = ely,
        electrolyser_producing_capacity_GW = P_on,
        electrolyser_standby_GW = sb,
        battery_charge_GW = v(m[:ch]),
        battery_discharge_GW = v(m[:dis]),
        battery_soc_GWh = v(m[:soc]),
        biomass_GW = bio,
        curtailed_GW = v(m[:cur]),
    )
    return (summary = summary, costs = costs, hourly = hourly)
end

function print_results(sc, res)
    println("\n=== Scenarie $(sc.name) – billigste system ===")
    for (k, x) in res.summary
        println(rpad(k, 34), x isa Integer ? x : round(x, digits = 2))
    end
    println("\nÅrlige omkostninger [mia. €/år]:")
    for (k, x) in sort(collect(res.costs), by = last, rev = true)
        println("  ", rpad(k, 32), round(x / 1e3, digits = 2))
    end
end
