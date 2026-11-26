# Optimering i Julia (JuMP + HiGHS)

Lineær optimering (LP) af hele systemet time for time (8736 timer). I stedet for regel-baseret dispatch og grid search (`Scenarier.ipynb` afsnit 13–14) finder solveren samtidig den **billigste størrelse** af vind + sol, elektrolyse, batteri (energi og effekt), biomasse-kraftvarme og syntese-anlæg, og den optimale drift.

| Fil | Indhold |
|---|---|
| `data.jl` | Læser `../ProductionConsumptionSettlement.csv` og skalerer som `Scenarier.ipynb` afsnit 5 |
| `model.jl` | Antagelser (virkningsgrader, priser), scenarie A og B, constraints og objekt |
| `run.jl` | Kører et eller flere scenarier og gemmer resultater i `results/` |

## Kør
```
cd "Final report/julia"
julia --project=. -e "using Pkg; Pkg.instantiate()"   # kun første gang
julia --project=. run.jl        # scenarie A
julia --project=. run.jl B      # scenarie B
```
Én kørsel tager ca. 1–2 min.

## Modellen
Variable: kapaciteter `WS` (årlig vind + sol), `P_ely`, `E_bat`, `P_bat`, `P_chp`, `C_NH3`, `C_FT` og driften pr. time.

Constraints for hver time *t*:
1. **Elbalance:** `WS·profil[t] + afladning + biomasse = fast forbrug + elektrolyse + opladning + curtailment`
2. **Elektrolyse:** `ely[t] ≤ P_ely`, H₂ = η·ely fordeles til NH₃ og FT, som er begrænset af deres kapacitet (intet H₂-lager)
3. **Brændstof:** årligt 50 PJ e-ammoniak og 50 PJ e-kerosen (lagres i tanke)
4. **Batteri:** `soc[t] = soc[t-1] + √η·ch − dis/√η`, cyklisk over året, `soc ≤ E_bat`, `ch, dis ≤ P_bat`
5. **Biomasse:** `bio[t] ≤ P_chp`, i alt ≤ 150 PJ

Objekt: samlede årlige omkostninger (annuiseret capex + fast O&M + el til 30 €/MWh), samme tal som `Scenarier.ipynb` afsnit 12.

`BATTERY_DURATION_H` i `run.jl`: `nothing` = solveren vælger effekt og energi frit; `4.0` = låst til 4 h som i notebooken.
