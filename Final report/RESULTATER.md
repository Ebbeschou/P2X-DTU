# Resultater – 100 % grønt Danmark (P2X, gruppe 1)

*Opdateret 26. november 2026. Alle figurer ligger i `Final report/Figuer/`, alle tabeller i `Final report/Tabeller/`. Klik på en figur for at åbne den i fuld størrelse.*

## Hovedresultat

**Elektrolysen bestemmer prisen, ikke batteriet.** Med SOEC koster systemet ca. **45,3 €/MWh**, med AEL ca. **49,1 €/MWh**. Om batteriet er Li-ion eller Na-ion flytter under 0,1 €/MWh.

| | A: AEL + Li-ion | B: SOEC + Na-ion | C: SOEC + Li-ion | D: AEL + Na-ion |
|---|---|---|---|---|
| **LCOE [€/MWh]** | **49,1** | **45,4** | **45,3** | **49,1** |
| Samlet omkostning [mia. €/år] | 9,95 | 9,20 | 9,19 | 9,96 |
| Vind + sol [PJ/år] | 780 | 717 | 717 | 779 |
| Elektrolyse [GW el] | 15,4 | 11,7 | 11,7 | 15,4 |
| Batteri [GWh / GW] | 15,4 / 3,9 | 13,4 / 3,6 | 13,5 / 3,5 | 15,2 / 3,9 |
| Biomasse-kraftvarme [GW] | 18,0 | 18,3 | 18,4 | 17,9 |
| Strøm smidt væk [PJ/år] | 69 | 70 | 70 | 69 |

A og B er hovedscenarierne: modne teknologier (A) og nye teknologier (B). C og D er krydskombinationer. Alle fire bruger hele biomassen på 150 PJ og fanger 10,8 Mt CO₂, mens e-kerosen skal bruge 7,5 Mt.

**Tre pointer til rapporten:**
1. **SOEC sparer ca. 63 PJ vind + sol** og ca. 3,7 GW elektrolyse, fordi den laver samme brint af mindre strøm. Strømmen udgør ca. to tredjedele af omkostningen.
2. **Batteriet er lille i alle fire** (13–15 GWh, ca. 4 timer) og koster kun ca. 0,2 mia. €/år. Det udjævner timer, ikke uger.
3. **Biomassen dækker de lange vindstille perioder** (op til ca. 8 døgn), og elektrolysen tager vindtoppene.

**FT-biprodukter.** FT-anlægget laver 83 PJ væske, hvoraf 50 PJ er e-kerosen. De resterende 33 PJ (benzin og lette produkter) bruges i industrien og erstatter en del af dens elforbrug. Industrien skal under alle omstændigheder bruge benzin og gas til sine processer, og substitutionen er 1:1. At bruge dem til skibsfart i stedet ser ud til at kunne give en større besparelse, fordi der så skal laves mindre e-ammoniak. Omkostningen ved at omdanne produkterne til skibsbrændstof har dog ikke kunnet fastlægges.

---

## Figurer og tabeller til rapporten

### Figur 1 – udgangspunktet før teknologier, februar (trin 3)
**Fil:** `Figuer/Figure1b_february_before_P2X.png` · **Laves i:** `Data_analyse.ipynb`

![Figur 1](Figuer/Figure1b_february_before_P2X.png)

*Forslag til figurtekst:* Hourly supply (wind + solar scaled by a factor of 6.97, plus 150 PJ biomass spread evenly, 4.77 GW) versus demand in February 2025, before P2X and batteries are added. Blue = surplus (8.5 PJ), red = deficit (16.5 PJ), green = constant biomass.

### Figur 2 – februar time for time, scenarie A og B (trin 5)
**Fil:** `Figuer/Figure12_february_A_B_final.png` · **Laves i:** `Scenarier_med_Julia.ipynb`, afsnit 19

![Figur 2](Figuer/Figure12_february_A_B_final.png)

*Forslag til figurtekst (guidelines kræver kapaciteter i SI-enheder):* Hourly operation in February for scenario A (AEL + Li-ion) and B (SOEC + Na-ion). Battery: 15.4 GWh / 3.9 GW (A) and 13.4 GWh / 3.6 GW (B). Electrolysis: 15.4 GW (AEL) and 11.7 GW (SOEC). Biomass CHP: 18.0 GW (A) and 18.3 GW (B). Lower panels: battery state of charge.

### Figur 3 – LCOE og omkostninger, scenarie A–D (trin 6–7)
**Fil:** `Figuer/Figure13_LCOE_A-D_final.png` · **Laves i:** `Scenarier_med_Julia.ipynb`, afsnit 19

![Figur 3](Figuer/Figure13_LCOE_A-D_final.png)

### Figur 4 – Sankey-diagram, scenarie C (lavest LCOE)
**Fil:** `Figuer/Figure11_sankey_scenario_C_FT_to_industry.png` (interaktiv: `.html`) · **Laves i:** `Scenarier_med_Julia.ipynb`, afsnit 18

![Figur 4](Figuer/Figure11_sankey_scenario_C_FT_to_industry.png)

*Forslag til figurtekst:* Annual energy flows (PJ/year) in scenario C (SOEC + Li-ion), 45.3 €/MWh. Wind (590 PJ), solar (127 PJ) and biomass (150 PJ) supply 796 PJ of electricity and heat; 70 PJ of wind and solar is curtailed. Electrolysis uses 199 PJ and produces 174 PJ of hydrogen, giving 50 PJ e-ammonia (shipping), 50 PJ e-kerosene (aviation) and 33 PJ of other FT fuels used in industry. Conversion losses: 67 PJ. Wind and solar are split by the 2025 hourly solar share.

### Tabel 1 – kapaciteter i scenarie A–D
**Fil:** `Tabeller/table_capacities_final.tex` (LaTeX) og `.csv`. Elektrolyse (AEL/SOEC), batteri (Li-ion/Na-ion: energi, effekt, varighed), biomasse-kraftvarme, vind + sol og LCOE.

### Tabel 2 – virkningsgrader
**Fil:** `Tabeller/table_efficiencies.tex` (LaTeX) og `.csv`.

| Proces | Virkningsgrad | Kilde |
|---|---|---|
| AEL, el → H₂ | 66,0 % | DTU, Renew. Sustain. Energy Rev. 2024 |
| SOEC, el → H₂ | 87,3 % (70,4 % uden spildvarme) | Rizvandi et al., DTU 2022 |
| H₂ → e-ammoniak | 79,7 % | DEA Renewable Fuels |
| H₂ → FT-væsker | 75 % | DEA Renewable Fuels |
| H₂ → e-kerosen | 45 % (75 % × 60 %) | DEA Renewable Fuels |
| H₂ → FT-biprodukter (industri) | 30 % (75 % × 40 %) | DEA Renewable Fuels |
| Li-ion, round trip | 85 % | NREL 2024 |
| Na-ion, round trip | 90 % | Gruppens rapport, afsnit 3.3.6 |
| Biomasse → el + varme | 100 % (1:1) | Gruppens antagelse |
| CO₂-fangst | 90 % | Gruppens rapport, afsnit 3.3.2 |

LaTeX-tabellerne indsættes i Overleaf med `\input{table_capacities_final.tex}` eller ved at kopiere indholdet ind.

---

## Sådan er resultaterne lavet

- **Data:** Energinets *ProductionConsumptionSettlement* 2025, time for time, DK1 + DK2.
- **Forbrug:** husholdninger + let transport (400 PJ) følger dagens elprofil. Industri (180 PJ, hvoraf 33 PJ dækkes af FT-biprodukter) og lastbiler (50 PJ) er konstante. Skibe og fly (100 PJ) bliver e-ammoniak og e-kerosen fra elektrolyse.
- **Biomasse:** 150 PJ/år, gratis, talt 1:1 som leveret energi, og bruges fleksibelt som backup.
- **Optimering:** lineær model i Julia (`julia/`) finder samtidig den billigste størrelse af vind + sol, elektrolyse, batteri og biomasse-kraftvarme og den bedste drift i alle 8736 timer. LCOE = årlige omkostninger / 730 PJ leveret energi.
- **Priser:** Energistyrelsens teknologikataloger (2030), 4 % rente. Strøm fra vind + sol 0,03 €/kWh som i guidelines.
- **Opsætning:** frit valg af batteriets størrelse og ingen driftsgrænser for elektrolysen. Resultaterne ligger i `julia/results/scenario_X_FTind_*.csv`.

## Forbehold, der skal med i rapporten

1. Modellen kender hele årets vejr på forhånd, så LCOE er en nedre grænse.
2. Der er intet brintlager. Syntesen følger elektrolysen time for time.
3. Fast elpris og gratis biomasse. Det er hovedgrunden til, at batteriet bliver lille.
4. SOEC-fordelen kræver spildvarme over 800 °C.
5. Danmark er isoleret, og CO₂-fangstanlæg, tanke og elnet er ikke med i omkostningerne.
6. FT-biprodukterne antages brugt 1:1 i industrien.

## Mangler stadig
- Sammenligning med importeret metanol fra Brasilien.
- Erklæring om AI-brug.
