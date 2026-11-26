# Optimering i Julia (JuMP + HiGHS)

Lineær optimering (LP) af hele systemet time for time (8736 timer). Solveren finder samtidig den **billigste størrelse** (laveste LCOE) af vind + sol, elektrolyse, batteri (energi og effekt), biomasse-kraftvarme og syntese-anlæg, og den optimale drift i hver time.

## Filerne – du kører kun `run.jl`
| Fil | Indhold | Skal du rette i den? |
|---|---|---|
| `run.jl` | **Den fil du kører.** Øverst er sektionen `INDSTILLINGER` | Ja, kun i `INDSTILLINGER` |
| `data.jl` | Læser `../ProductionConsumptionSettlement.csv` og skalerer som `Scenarier.ipynb` afsnit 5 | Nej |
| `model.jl` | Antagelser (virkningsgrader, priser), scenarierne A–D, constraints og objekt | Kun hvis I ændrer antagelser |
| `Project.toml`, `Manifest.toml` | Liste over Julia-pakker (JuMP, HiGHS, CSV, DataFrames) | Nej |

`run.jl` henter selv `data.jl` og `model.jl` med `include(...)`.

## Sådan kører du (PowerShell)
1. Åbn PowerShell og gå til mappen:
   ```
   cd "$HOME\Documents\GitHub\P2X-DTU\Final report\julia"
   ```
2. **Kun første gang** på en computer, installér pakkerne (tager et par minutter):
   ```
   julia --project=. -e "using Pkg; Pkg.instantiate()"
   ```
3. Kør:
   ```
   julia --project=. run.jl
   ```
   Det kører scenarierne i `SCENARIER_DER_KOERES`. Du kan også skrive scenarierne direkte: `julia --project=. run.jl B` eller `julia --project=. run.jl A B C D`.

`--project=.` er vigtig: den fortæller Julia, at pakkerne står i `Project.toml` i denne mappe.

Et scenarie tager ca. 2–6 min uden driftsgrænser og længere med. Resultaterne skrives i terminalen og gemmes i `results/`:
* `scenario_X_summary.csv`: kapaciteter, LCOE osv.
* `scenario_X_hourly.csv`: drift time for time (kan læses i Python/Excel og plottes)

## Scenarier
| | Elektrolyse | Batteri |
|---|---|---|
| A | AEL | Li-ion |
| B | SOEC | Na-ion |
| C | SOEC | Li-ion |
| D | AEL | Na-ion |

## Indstillinger i `run.jl`
| Indstilling | Betydning | Eksempel |
|---|---|---|
| `SCENARIER_DER_KOERES` | Hvilke scenarier der køres | `["A", "C"]` |
| `BATTERY_DURATION_H` | `nothing` = frit valg af effekt og energi, `4.0` = effekt = energi/4 h | `nothing` |
| `DRIFTSGRAENSER_PAA` | `true` = brug `ELY_DRIFT`, `false` = helt fri drift | `true` |
| `ELY_DRIFT` | Driftsgrænser pr. teknologi (se nedenfor) | |

### Elektrolysens drift (`ELY_DRIFT`)
Elektrolysen ses som en flåde af mange moduler. I hver time **producerer** en del af kapaciteten brint, og resten står i **varm standby**. Den er aldrig kold.

| Parameter | Betydning | SOEC | AEL |
|---|---|---|---|
| `standby` | Strøm til varm standby, andel af kapaciteten. Laver ingen brint | 0.05 (2–10 %) | 0.03 (1–5 %) |
| `min_load` | Mindste last for den del, der producerer | 0.15 (10–20 %) | 0.20 (15–20 %) |
| `ramp` | Max ændring i last pr. time. `nothing` = fri | 0.3 (skøn) | `nothing` |
| `min_up_h` | Minimum driftstid efter start, i timer. `1` = ingen grænse | 4 (skøn) | 1 |

Resultatfilerne får et tillæg efter indstillingerne, fx `scenario_B_drift_bat4h_summary.csv` (`_drift` = driftsgrænser slået til, `_bat4h` = batteri låst til 4 h). Så overskriver kørsler med forskellige indstillinger ikke hinanden.

## Modellen
Variable: kapaciteter `WS` (årlig vind + sol), `P_ely`, `E_bat`, `P_bat`, `P_chp`, `C_NH3`, `C_FT` og driften pr. time.

Constraints for hver time *t*:
1. **Elbalance:** `WS·profil[t] + afladning + biomasse = fast forbrug + elektrolyse + standby + opladning + curtailment`
2. **Elektrolyse:** H₂ = η·ely fordeles til NH₃ og FT, som er begrænset af deres kapacitet (intet H₂-lager). Med driftsgrænser:
   * producerende kapacitet: `P_on[t] ≤ P_ely`, resten står i standby
   * last: `min_load·P_on[t] ≤ ely[t] ≤ P_on[t]`
   * standby-strøm: `standby·(P_ely − P_on[t])`
   * rampe: `|ely[t] − ely[t−1]| ≤ ramp·P_ely`
   * min. driftstid: `su[t] ≥ P_on[t] − P_on[t−1]` og `P_on[t] ≥ Σ su[t−k]` for k = 0 … min_up_h−1
3. **Brændstof:** årligt 50 PJ e-ammoniak og 50 PJ e-kerosen (lagres i tanke)
4. **Batteri:** `soc[t] = soc[t-1] + √η·ch − dis/√η`, cyklisk over året, `soc ≤ E_bat`, `ch, dis ≤ P_bat`
5. **Biomasse:** `bio[t] ≤ P_chp`, i alt ≤ 150 PJ

Objekt: samlede årlige omkostninger (annuiseret capex + fast O&M + el til 30 €/MWh), samme tal som `Scenarier.ipynb` afsnit 12. Da den leverede energi altid er 730 PJ, svarer det til at minimere LCOE.
