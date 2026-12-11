SELECT *
FROM raw_chirps_crop_yield_anomalies;

SELECT *
FROM raw_noaa_oni_monthly_2010_2024;

SELECT *
FROM raw_un_ocha_ipc_food_insecurity;



-- Analysis proper

CREATE VIEW analysis_table AS(
WITH oni AS(
SELECT 
	YEAR oni_year,
	CASE WHEN MONTH BETWEEN 1 AND 3 THEN 'Q1'
	WHEN MONTH BETWEEN 4 AND 6 THEN 'Q2'
	WHEN MONTH BETWEEN 7 AND 9 THEN 'Q3'
	ELSE 'Q4'
	END fiscal_quarter,
	ROUND(AVG(NINO34_SST_ANOM_C),2) quarterly_NINO_ANOM
FROM raw_noaa_oni_monthly_2010_2024
GROUP BY 
	YEAR,
	CASE WHEN MONTH BETWEEN 1 AND 3 THEN 'Q1'
	WHEN MONTH BETWEEN 4 AND 6 THEN 'Q2'
	WHEN MONTH BETWEEN 7 AND 9 THEN 'Q3'
	ELSE 'Q4'
	END 
),
Assessments AS(
SELECT 
	assessment_year,
    CASE WHEN assessment_month BETWEEN 1 AND 3 THEN 'Q1'
	WHEN assessment_month BETWEEN 4 AND 6 THEN 'Q2'
    WHEN assessment_month BETWEEN 7 AND 9 THEN 'Q3'
    ELSE 'Q4'
    END fiscal_quarter,
    target_region,
    ipc_phase_level,
    pop_in_crisis_or_worse,
    humanitarian_funding_gap_usd
FROM raw_un_ocha_ipc_food_insecurity
),
Crop_yield_anomalies AS(
SELECT *
FROM raw_chirps_crop_yield_anomalies
)
SELECT 
	calendar_year,
    cya.fiscal_quarter,
    target_region region, 
	ipc_phase_level, 
    quarterly_NINO_ANOM,
	pop_in_crisis_or_worse, 
	chirps_precip_anomaly_pct, 
	modis_ndvi_anomaly, 
	estimated_yield_loss_pct, 
	humanitarian_funding_gap_usd
FROM crop_yield_anomalies cya
LEFT JOIN assessments a
	ON calendar_year = assessment_year
    AND cya.fiscal_quarter = a.fiscal_quarter
    AND admin_region_code = target_region
LEFT JOIN oni o
	ON oni_year = calendar_year
    AND o.fiscal_quarter = cya.fiscal_quarter
);

SELECT *
FROM analysis_table;

   


-- Climate impact
SELECT 
	CASE WHEN quarterly_NINO_ANOM >= 0.5 THEN 'El_Nino'
    WHEN quarterly_NINO_ANOM <= -0.5 THEN 'La_Nina'
    ELSE 'Stable'
    END Climate,
    COUNT(fiscal_quarter) frequency,
    ROUND(AVG(chirps_precip_anomaly_pct),2) average_rainfall,
    ROUND(AVG(estimated_yield_loss_pct),2) average_crops_lost,
    ROUND(AVG(pop_in_crisis_or_worse),2) average_population
FROM analysis_table
WHERE region LIKE 'East_Africa_HoA'
GROUP BY climate
ORDER BY average_population DESC, average_crops_lost DESC 
;
-- In East_Africa_HoA, the main climate issue is La_Nina 
-- More individuals are in crisis or worse then



-- Climate impact
SELECT 
	CASE WHEN quarterly_NINO_ANOM >= 0.5 THEN 'El_Nino'
    WHEN quarterly_NINO_ANOM <= -0.5 THEN 'La_Nina'
    ELSE 'Stable'
    END Climate,
    COUNT(fiscal_quarter) frequency,
    ROUND(AVG(chirps_precip_anomaly_pct),2) average_rainfall,
    ROUND(AVG(estimated_yield_loss_pct),2) average_crops_lost,
    ROUND(AVG(pop_in_crisis_or_worse),2) average_population
FROM analysis_table
WHERE region LIKE 'Central_America_DryCorridor'
GROUP BY climate
ORDER BY average_population DESC, average_crops_lost DESC 
;
-- In Central_America_DryCorridor, the main climate issue is El_Nino



-- Climate impact
SELECT 
	CASE WHEN quarterly_NINO_ANOM >= 0.5 THEN 'El_Nino'
    WHEN quarterly_NINO_ANOM <= -0.5 THEN 'La_Nina'
    ELSE 'Stable'
    END Climate,
    COUNT(fiscal_quarter) frequency,
    ROUND(AVG(chirps_precip_anomaly_pct),2) average_rainfall,
    ROUND(AVG(estimated_yield_loss_pct),2) average_crops_lost,
    ROUND(AVG(pop_in_crisis_or_worse),2) average_population
FROM analysis_table
WHERE region LIKE 'Southeast_Asia_Mekong'
GROUP BY climate
ORDER BY average_population DESC, average_crops_lost DESC 
;
-- In Southeast_Asia_Mekong, the main climate issue is El_Nino


-- Climate impact
SELECT 
	CASE WHEN quarterly_NINO_ANOM >= 0.5 THEN 'El_Nino'
    WHEN quarterly_NINO_ANOM <= -0.5 THEN 'La_Nina'
    ELSE 'Stable'
    END Climate,
    COUNT(fiscal_quarter) frequency,
    ROUND(AVG(chirps_precip_anomaly_pct),2) average_rainfall,
    ROUND(AVG(estimated_yield_loss_pct),2) average_crops_lost,
    ROUND(AVG(pop_in_crisis_or_worse),2) average_population
FROM analysis_table
WHERE region LIKE 'Southern_Africa_Zambezi'
GROUP BY climate
ORDER BY average_population DESC, average_crops_lost DESC 
;
-- In Southern_Africa_Zambezi, the main climate issue is El_Nino



SELECT 
	region,
	ROUND(AVG(chirps_precip_anomaly_pct),2) average_rainfall,
    ROUND(AVG(estimated_yield_loss_pct),2) average_crops_lost,
    ROUND(AVG(pop_in_crisis_or_worse),2) average_population
FROM analysis_table
WHERE quarterly_NINO_ANOM >= 0.5
GROUP BY region
ORDER BY average_population DESC, average_crops_lost DESC
;


-- Regional vulnerability ranking
SELECT 
	region,
    ROUND(AVG(estimated_yield_loss_pct),2) average_yield_loss,
    MAX(estimated_yield_loss_pct) highest_yield_loss,
    ROUND(SUM(humanitarian_funding_gap_usd),2) total_funding_received
FROM analysis_table
GROUP BY region
;


-- Severity of population in suffering according to various phases
SELECT 
	ipc_phase_level,
    COUNT(*) phase_frequency,
    ROUND(AVG(pop_in_crisis_or_worse), 0) average_population_in_crisis_or_worse,
    ROUND(AVG(humanitarian_funding_gap_usd),2) average_funding
FROM analysis_table
GROUP BY ipc_phase_level
ORDER BY ipc_phase_level
;




-- Actuarial model: parametric insurance portfolio simulation
SELECT
	region, 
    COUNT(*) total_quarters_evaluated,
    SUM(funding_trigger) total_payout_events,
    ROUND(100.0 * SUM(funding_trigger)/COUNT(*), 2) payout_frequency_pct,
    ROUND(AVG(estimated_yield_loss_pct),2) avg_yield_loss_during_trigger,
    SUM(funding_trigger) * 1000000 simulated_total_payout_liability_usd,
    ROUND(AVG(humanitarian_funding_gap_usd),2) average_funding
FROM analysis_table
GROUP BY region
ORDER BY simulated_total_payout_liability_usd DESC 
;



-- Humanitarian model: dynamic early warning risk tiering
SELECT 
	calendar_year,
    fiscal_quarter,
    region,
    quarterly_NINO_ANOM,
    ipc_phase_level,
    pop_in_crisis_or_worse,
    -- Dynamic risk categorization for NGO operations
    CASE WHEN ipc_phase_level >= 4 THEN 'CRITICAL: severe humanitarian emergency'
    WHEN quarterly_NINO_ANOM >= 1.0 AND ipc_phase_level >= 3 THEN 'CRITICAL: Climate driven shock & Pre-positioning'
    WHEN quarterly_NINO_ANOM >= 0.5 OR ipc_phase_level >= 2 THEN 'WARNING: Heightened monitoring required'
    ELSE 'STABLE: Normal operations'
    END earning_warning_action_plan
FROM analysis_table
ORDER BY calendar_year, fiscal_quarter, pop_in_crisis_or_worse DESC
;










