# PtX – Final report (DTU kursus 47211, gruppe 1)

Kode, data og resultater til vores rapport om et 100 % vedvarende Danmark med Power-to-X.

**➡️ Resultaterne, figurerne og tabellerne til rapporten står i [`RESULTATER.md`](RESULTATER.md).**

## Mapper og filer
| Fil / mappe | Indhold |
|---|---|
| `RESULTATER.md` | Resultater, figurer og tabeller til rapporten, med forslag til figurtekster |
| `Data_analyse.ipynb` | Data fra Energinet, skalering og Figur 1 (udgangspunktet før teknologier) |
| `Scenarier_med_Julia.ipynb` | Virkningsgrader, scenarier og alle resultatfigurer. Afsnit 18–19 = den endelige opsætning |
| `julia/` | Optimeringsmodellen (JuMP + HiGHS): `run.jl`, `model.jl`, `data.jl`. Se `julia/README.md` |
| `julia/results/` | Resultater time for time og opsummeringer for hvert scenarie |
| `Figuer/` | Alle figurer |
| `Tabeller/` | Tabeller som LaTeX (`.tex`) og CSV |
| `ProductionConsumptionSettlement.csv` | Rådata fra Energinet (Energi Data Service), 2025, time for time |
| `requirements.txt` | Python-pakker |

## Kom i gang
```bash
pip install -r requirements.txt
jupyter notebook Scenarier_med_Julia.ipynb
```
Julia-modellen køres fra mappen `julia`:
```bash
julia --project=. -e "using Pkg; Pkg.instantiate()"   # kun første gang
julia --project=. run.jl A B C D
```
Indstillingerne (fx `FT_BYPRODUCTS_TO_INDUSTRY`, batteriets varighed og driftsgrænser) står øverst i `julia/run.jl`.

## Sådan arbejder vi sammen
1. **Pull** altid, før du begynder at rette.
2. Aftal, hvem der retter i `julia/model.jl`, `julia/run.jl` og notebooks. To personer i samme fil giver merge-konflikter.
3. Luk notebooks i VS Code uden at gemme, hvis en anden har ændret dem, så du ikke overskriver deres version.
4. **Commit** ofte med en kort besked, og **push** når du er færdig.
