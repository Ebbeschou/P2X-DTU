# Resultater – 100 % grønt Danmark (P2X, gruppe 1)

*Opdateret 26. november 2026. Alle figurer ligger i mappen `Final report/Figuer/` i dette repository. Klik på en figur for at åbne den i fuld størrelse, og download den derfra til rapporten.*

## Det vigtigste på én linje

**Elektrolysen bestemmer prisen, ikke batteriet.** Med SOEC koster systemet ca. **47,5 €/MWh**, med AEL ca. **51,2 €/MWh**. Om batteriet er Li-ion eller Na-ion flytter under 0,1 €/MWh.

## Resultater for de fire scenarier

| | A: AEL + Li-ion | D: AEL + Na-ion | B: SOEC + Na-ion | C: SOEC + Li-ion |
|---|---|---|---|---|
| **LCOE [€/MWh]** | **51,2** | **51,3** | **47,6** | **47,5** |
| Samlet omkostning [mia. €/år] | 10,39 | 10,40 | 9,65 | 9,64 |
| Vind + sol [PJ] | 817 | 816 | 754 | 755 |
| Elektrolyse [GW el] | 16,0 | 16,0 | 12,3 | 12,3 |
| Batteri [GWh / GW] | 16,5 / 4,1 | 16,3 / 4,1 | 14,5 / 3,8 | 14,6 / 3,7 |
| Biomasse-kraftvarme [GW] | 18,8 | 18,8 | 19,2 | 19,2 |
| Strøm smidt væk [PJ] | 73 | 72 | 74 | 74 |

A og B er vores to hovedscenarier: modne teknologier (A) og nye teknologier (B). C og D er krydskombinationer, der viser, at det er elektrolysen og ikke batteriet, der gør forskellen.

Alle fire bruger hele biomassen på 150 PJ og fanger 10,8 Mt CO₂. e-kerosen skal bruge 7,5 Mt, så der er nok.

**Tre pointer til rapporten:**
1. **SOEC sparer ca. 62 PJ vind + sol**, fordi den laver samme brint af mindre strøm. Strømmen er ca. to tredjedele af omkostningen.
2. **Batteriet er lille i alle fire** (ca. 15 GWh, 4 timer) og koster kun ca. 0,2 mia. €/år.
3. **Biomassen dækker de lange vindstille perioder** (op til ca. 8 døgn), og elektrolysen tager vindtoppene.

---

## Figurer til rapporten

### Figur 1 – udgangspunktet før teknologier (trin 3)
**Fil:** `Final report/Figuer/Figure1_monthly_production_demand.png` · **Laves i:** `Data_analyse.ipynb`

![Figur 1](Figuer/Figure1_monthly_production_demand.png)

*Forslag til figurtekst:* Hourly supply (wind + solar scaled by a factor of 6.97, plus 150 PJ biomass spread evenly, 4.77 GW) versus demand (730 PJ) for each month of 2025. Blue = surplus, red = deficit.

### Figur 1b – februar før teknologier (valgfri)
**Fil:** `Final report/Figuer/Figure1b_february_before_P2X.png` · **Laves i:** `Data_analyse.ipynb`

![Figur 1b](Figuer/Figure1b_february_before_P2X.png)

### Figur 2 – februar time for time efter optimering (trin 5)
**Fil:** `Final report/Figuer/Figure7_julia_zoom_february.png` · **Laves i:** `Scenarier_med_Julia.ipynb`, afsnit 16

![Figur 2](Figuer/Figure7_julia_zoom_february.png)

*Forslag til figurtekst (guidelines kræver kapaciteter i SI-enheder):* Hourly operation in February for the four scenarios. Battery: 16.5 GWh / 4.1 GW (A), 14.5 GWh / 3.8 GW (B), 14.6 GWh / 3.7 GW (C), 16.3 GWh / 4.1 GW (D). Electrolysis: 16.0 GW (AEL) and 12.3 GW (SOEC). Biomass CHP: 18.8–19.2 GW.

### Figur 3 – omkostninger og LCOE (trin 6–7)
**Fil:** `Final report/Figuer/Figure5_julia_cost_breakdown.png` · **Laves i:** `Scenarier_med_Julia.ipynb`, afsnit 16

![Figur 3](Figuer/Figure5_julia_cost_breakdown.png)

### Figur 4 – hele året som døgngennemsnit
**Fil:** `Final report/Figuer/Figure8_julia_year_overview_4_scenarios.png` · **Laves i:** `Scenarier_med_Julia.ipynb`, afsnit 16

![Figur 4](Figuer/Figure8_julia_year_overview_4_scenarios.png)

### Figur 5 – Sankey-diagram, scenarie C (SOEC + Li-ion, lavest LCOE)
**Fil:** `Final report/Figuer/Figure9_sankey_scenario_C.png` (interaktiv udgave: `Figure9_sankey_scenario_C.html`) · **Laves i:** `Scenarier_med_Julia.ipynb`, afsnit 17

![Figur 5](Figuer/Figure9_sankey_scenario_C.png)

*Forslag til figurtekst:* Annual energy flows (PJ/year) in scenario C (SOEC + Li-ion), the lowest-cost system (47.5 €/MWh). Wind 621 PJ and solar 134 PJ (of which 74 PJ curtailed) and 150 PJ biomass supply 829 PJ; 199 PJ goes to SOEC electrolysis, giving 174 PJ hydrogen, 50 PJ e-ammonia (shipping) and 50 PJ e-kerosene (aviation); "Other FT fuels" are the non-kerosene Fischer–Tropsch products. Conversion losses total 67 PJ.

### Figur 6 – løsning C: de andre FT-brændstoffer bruges i industrien
FT-anlægget laver 83 PJ væske, men kun 50 PJ er kerosen. De resterende 33 PJ (benzin og lette produkter) blev før ikke brugt. I løsning C går de til industrien som råvare eller brændsel og erstatter 33 PJ af industriens elforbrug.

**Resultat: LCOE falder ca. 2,2 €/MWh i alle fire scenarier.** Scenarie C ender på **45,3 €/MWh** (før 47,5). Der skal bruges ca. 37 PJ mindre vind + sol.

**Filer:** `Final report/Figuer/Figure10_LCOE_FT_to_industry.png` (LCOE før/efter) og `Figure11_sankey_scenario_C_FT_to_industry.png` (Sankey) · **Laves i:** `Scenarier_med_Julia.ipynb`, afsnit 18

![Figur 6](Figuer/Figure10_LCOE_FT_to_industry.png)

![Figur 6b](Figuer/Figure11_sankey_scenario_C_FT_to_industry.png)

| | A | B | C | D |
|---|---|---|---|---|
| LCOE før [€/MWh] | 51,2 | 47,6 | 47,5 | 51,3 |
| **LCOE med FT → industri [€/MWh]** | **49,1** | **45,4** | **45,3** | **49,1** |

*Antagelse, der skal stå i rapporten:* benzin og lette FT-produkter kan bruges i industrien, fx i kemiindustrien, 1:1 i stedet for el.

### Til bilag
| Fil | Viser |
|---|---|
| `Figuer/Figure6_julia_scenario_A_monthly.png` | Scenarie A, alle 12 måneder time for time |
| `Figuer/Figure6_julia_scenario_B_monthly.png` | Scenarie B, alle 12 måneder |
| `Figuer/Figure6_julia_scenario_C_monthly.png` | Scenarie C, alle 12 måneder |
| `Figuer/Figure6_julia_scenario_D_monthly.png` | Scenarie D, alle 12 måneder |

`Figure2`–`Figure4_...` er fra vores tidlige forsøg (mindste batteri og grid search). Brug dem kun, hvis I beskriver, hvordan metoden udviklede sig.

---

## Sådan er resultaterne lavet

- **Data:** Energinets *ProductionConsumptionSettlement* 2025, time for time, DK1 + DK2.
- **Forbrug:** husholdninger + let transport (400 PJ) følger dagens elprofil. Industri (180 PJ) og lastbiler (50 PJ) er konstante. Skibe og fly (100 PJ) bliver e-ammoniak og e-kerosen fra elektrolyse.
- **Optimering:** en lineær model i Julia (`Final report/julia/`) finder samtidig den billigste størrelse af vind + sol, elektrolyse, batteri og biomasse-kraftvarme og den bedste drift i alle 8736 timer. LCOE = årlige omkostninger / 730 PJ.
- **Virkningsgrader:** fra vores rapport, afsnit 3.3 (AEL 66 %, SOEC 87,3 %, NH₃ 79,7 %, e-kerosen 45 %, Li-ion 85 %, Na-ion 90 %). Priser fra Energistyrelsens teknologikataloger. Strøm 0,03 €/kWh som i guidelines.

## Forbehold, der skal med i rapporten

1. Modellen kender hele årets vejr på forhånd, så LCOE er en nedre grænse.
2. Der er intet brintlager. Syntesen følger elektrolysen time for time, og det kan et rigtigt Haber–Bosch-anlæg ikke.
3. Fast elpris og gratis biomasse. Det er hovedgrunden til, at batteriet bliver lille.
4. SOEC-fordelen kræver spildvarme over 800 °C. Uden den er virkningsgraden 70,4 %.
5. Danmark er isoleret, og CO₂-fangstanlæg, tanke og elnet er ikke med i omkostningerne.

## Mangler stadig
- Sankey-diagram for de andre scenarier (C er lavet, se Figur 5).
- Sammenligning med importeret metanol fra Brasilien.
- Erklæring om AI-brug.
