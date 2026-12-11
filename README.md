# Climate Shocks & Food Insecurity: Exploratory Data Analysis (SQL)

**Analytical question:** With this data, what information do we have to help us take the next steps on humanitarian funding and insurance payout triggers?

**Audience:** NGOs and agricultural insurance companies.

## Data
Three raw datasets, joined by year, quarter and region into one analysis view, covering 15 years (60 quarters, 2010–2024) across four regions:
- **NOAA Oceanic Niño Index (ONI):** monthly Niño 3.4 sea-surface temperature anomalies, averaged by quarter. ≥ 0.5 °C = El Niño, ≤ -0.5 °C = La Niña, otherwise stable.
- **CHIRPS / MODIS crop indicators:** rainfall anomaly, vegetation (NDVI) anomaly and estimated yield loss.
- **UN OCHA IPC food insecurity:** IPC phase, population in crisis or worse (Phase 3+) and humanitarian funding gap.

Regions: East Africa (Horn of Africa), Central America (Dry Corridor), South East Asia (Mekong) and Southern Africa (Zambezi).

## Key findings
- **El Niño is the most damaging climate event, but its effect differs by region.** Central America, South East Asia and Southern Africa all had more people in crisis or worse during El Niño.
- **East Africa is the exception.** The Horn of Africa gets more rain in El Niño and less in La Niña; the drier La Niña periods bring more crop loss and more people in crisis.
- **Southern Africa carries the heaviest burden.** It has the highest average crisis population, the highest average yield loss and the highest cumulative funding.
- **Frequency is not the same as severity.** South East Asia had the most quarters with an above-average crisis population, but the fewest at IPC Phase 3+.
- **A stable climate is not a safeguard.** Crises still occurred in neutral conditions, including a -28.19% rainfall deficit in Southern Africa.

| Region | Quarters above average crisis population (of 60) | Quarters at IPC Phase 3+ | Crisis quarters in stable climate | Main climate pattern |
|---|---|---|---|---|
| South East Asia | 25 | 8 | None | More people in crisis in El Niño |
| East Africa (Horn of Africa) | 19 | 12 | 2 | La Niña brings crop loss and crisis |
| Southern Africa | 17 | 14 | 2 | More people in crisis in El Niño; highest average yield loss |
| Central America | 16 | 14 | 1 | More people in crisis in El Niño |

## Recommendations
**For NGOs**
- Prioritise Southern Africa for food-security interventions.
- Track El Niño, La Niña and stable conditions alongside food-security indicators: El Niño as the alert for Central America, South East Asia and Southern Africa; dry La Niña as the alert for East Africa.
- Keep reserves that do not depend on a climate signal.
- Record when aid arrives relative to IPC phase changes.

**For agricultural insurers**
- Design payout triggers by region, using rainfall deviation and historical yield loss; tie East Africa to dry La Niña periods.
- Include local rainfall thresholds rather than waiting for an official El Niño or La Niña declaration.
- Test the link between rainfall deviation, crop loss and claims before pricing.

## Analysis in the SQL script
1. Build an analysis view joining climate, crop and food-insecurity data by year, quarter and region.
2. Compare rainfall, yield loss and crisis population under El Niño, La Niña and stable conditions, region by region.
3. Rank regional vulnerability by yield loss and funding.
4. Summarise crisis population and funding by IPC phase.
5. **Actuarial model:** simulate a parametric insurance portfolio (payout events, payout frequency and liability at US$1M per trigger) by region.
6. **Humanitarian model:** tier each region-quarter into Critical, Warning or Stable for early-warning action.

## Limitations
These are exploratory associations, not proof that any climate condition caused the food insecurity or yield losses. Funding data does not show whether aid arrived before or after a crisis, and insurance penetration is outside the dataset.

## Files
| File | What it is |
|---|---|
| [Weather.sql](Weather.sql) | Analysis view and all queries (MySQL) |
| [Climate EDA.docx](Climate%20EDA.docx) | Written report: situation, complication, resolution |

## Tools
MySQL · Microsoft Word
