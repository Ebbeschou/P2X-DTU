# ---------------------------------------------------------------------------
# data.jl – indlæser Energinet-data og skalerer dem op til det fremtidige
# system, præcis som Scenarier.ipynb (afsnit 5).
#
#   base_MWh[t]   : fast forbrug pr. time [MWh]
#                   = husholdninger + let transport (400 PJ, 2025-profil)
#                   + industri (180 PJ) + lastbiler (50 PJ), konstant
#   ws_profile[t] : form på vind + sol 2025, summerer til 1
#                   (vind + sol pr. time = WS_aarlig * ws_profile[t])
# ---------------------------------------------------------------------------
using CSV, DataFrames, Dates

const PJ_TO_MWH = 1e15 / 3.6e9          # 1 PJ = 277 777.8 MWh

const WIND_COLS  = ["OffshoreWindLt100MW_MWh", "OffshoreWindGe100MW_MWh",
                    "OnshoreWindLt50kW_MWh", "OnshoreWindGe50kW_MWh"]
const SOLAR_COLS = ["SolarPowerLt10kW_MWh", "SolarPowerGe10Lt40kW_MWh", "SolarPowerGe40kW_MWh"]

# Årligt forbrug fra guideline trin 1 [PJ/år]
const DEMAND_PJ = (households = 300, light_transport = 100,
                   industry = 150 + 30, trucks = 50,          # 30 PJ datacentre i industri
                   shipping = 50, aviation = 50)              # -> e-ammoniak, e-kerosen

"""
    load_data(csv_path) -> NamedTuple

Læser `ProductionConsumptionSettlement.csv` (semikolon, decimal-komma),
lægger DK1 + DK2 sammen pr. time, sorterer i tid og returnerer de skalerede
tidsserier.
"""
function load_data(csv_path::AbstractString)
    df = CSV.read(csv_path, DataFrame; delim = ';', decimal = ',',
                  dateformat = dateformat"yyyy-mm-dd HH:MM:SS",
                  select = vcat(["HourUTC"], WIND_COLS, SOLAR_COLS, ["GrossConsumptionMWh"]))

    # Tomme felter (fx DK2 uden havvind < 100 MW) tælles som 0, som pandas' sum()
    for c in vcat(WIND_COLS, SOLAR_COLS, ["GrossConsumptionMWh"])
        df[!, c] = coalesce.(df[!, c], 0.0)
    end
    df.Wind_MWh  = sum(eachcol(df[!, WIND_COLS]))
    df.Solar_MWh = sum(eachcol(df[!, SOLAR_COLS]))

    # DK1 + DK2 pr. time, sorteret stigende (CSV'en er sorteret faldende!)
    hours = combine(groupby(df, :HourUTC),
                    :Wind_MWh => sum => :Wind_MWh,
                    :Solar_MWh => sum => :Solar_MWh,
                    :GrossConsumptionMWh => sum => :Gross_MWh)
    sort!(hours, :HourUTC)
    T = nrow(hours)

    profile = hours.Gross_MWh ./ (sum(hours.Gross_MWh) / T)   # middelværdi 1
    d = DEMAND_PJ
    base_MWh = profile .* ((d.households + d.light_transport) * PJ_TO_MWH / T) .+
               ((d.industry + d.trucks) * PJ_TO_MWH / T)

    ws_2025    = hours.Wind_MWh .+ hours.Solar_MWh
    ws_profile = ws_2025 ./ sum(ws_2025)

    return (time = hours.HourUTC, T = T, base_MWh = base_MWh,
            ws_profile = ws_profile, ws_2025_MWh = sum(ws_2025),
            wind_2025 = hours.Wind_MWh, solar_2025 = hours.Solar_MWh)
end

"""Udskriver kontroltal, så man kan sammenligne med Python-notebooken."""
function check_data(data)
    println("Timer: $(data.T)   ($(first(data.time)) -> $(last(data.time)) UTC)")
    println("Fast forbrug:     $(round(sum(data.base_MWh) / PJ_TO_MWH, digits = 2)) PJ " *
            "(forventet 630), max $(round(maximum(data.base_MWh) / 1e3, digits = 2)) GW")
    println("Vind + sol 2025:  $(round(data.ws_2025_MWh / PJ_TO_MWH, digits = 2)) PJ " *
            "(Python: 83.26)")
end
