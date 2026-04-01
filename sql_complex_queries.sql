USE biodiversity_db;

DELIMITER $$

CREATE FUNCTION compute_risk_score(
    avg_pop FLOAT,
    avg_growth FLOAT,
    threat_count INT
)
RETURNS FLOAT
DETERMINISTIC
BEGIN
    RETURN (1000 / avg_pop) 
         + ABS(avg_growth * 10) 
         + (threat_count * 2);
END$$

DELIMITER ;

DELIMITER $$

CREATE FUNCTION classify_status(
    avg_pop FLOAT,
    avg_growth FLOAT
)
RETURNS VARCHAR(50)
DETERMINISTIC
BEGIN
    IF avg_pop < 500 OR avg_growth < -0.2 THEN
        RETURN 'Endangered';
    ELSEIF avg_pop < 2000 OR avg_growth < 0 THEN
        RETURN 'Vulnerable';
    ELSE
        RETURN 'Stable';
    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE run_full_analysis()
BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        INSERT INTO data_log(table_name, record_count, last_updated)
        VALUES ('ERROR_RUN_FULL_ANALYSIS', 0, NOW());
    END;
    INSERT INTO species_status
    SELECT 
        p.species_id,
        classify_status(
            AVG(p.population_count),
            AVG(p.growth_rate)
        ),
        NOW(),
        compute_risk_score(
            AVG(p.population_count),
            AVG(p.growth_rate),
            COUNT(st.threat_id)
        )
    FROM population_record p
    LEFT JOIN species_threat st 
        ON p.species_id = st.species_id
    GROUP BY p.species_id
    ON DUPLICATE KEY UPDATE
        status = VALUES(status),
        risk_score = VALUES(risk_score),
        calculated_on = NOW();
END$$

DELIMITER ;

CALL run_full_analysis();

SELECT COUNT(*) FROM species_status;
SELECT * FROM species_status LIMIT 10;

SELECT * 
FROM species_status 
ORDER BY risk_score DESC 
LIMIT 10;

SELECT 
    s.species_id,
    s.common_name,
    COUNT(DISTINCT l.region_id) AS regions,
    AVG(p.population_count) AS avg_population,
    AVG(p.growth_rate) AS avg_growth,
    COUNT(DISTINCT st.threat_id) AS threat_count,
    compute_risk_score(
        AVG(p.population_count),
        AVG(p.growth_rate),
        COUNT(st.threat_id)
    ) AS risk_score,
    classify_status(
        AVG(p.population_count),
        AVG(p.growth_rate)
    ) AS status
FROM species s
JOIN population_record p ON s.species_id = p.species_id
JOIN location l ON p.location_id = l.location_id
LEFT JOIN species_threat st ON s.species_id = st.species_id
GROUP BY s.species_id
HAVING risk_score > (
    SELECT AVG(1000 / population_count) 
    FROM population_record
)
ORDER BY risk_score DESC
LIMIT 10;


SELECT 
    species_id,
    AVG(growth_rate) AS avg_growth,
    CASE 
        WHEN AVG(growth_rate) > 0 THEN 'Increasing'
        ELSE 'Declining'
    END AS trend
FROM population_record
GROUP BY species_id
ORDER BY avg_growth;


SELECT 
    l.region_id,
    COUNT(DISTINCT p.species_id) AS species_count,
    AVG(p.population_count) AS avg_population,
    SUM(
        CASE 
            WHEN p.population_count < 1000 THEN 1 
            ELSE 0 
        END
    ) AS endangered_species
FROM population_record p
JOIN location l ON p.location_id = l.location_id
GROUP BY l.region_id
HAVING avg_population < (
    SELECT AVG(population_count) 
    FROM population_record
);

SELECT st.species_id
FROM species_threat st
INNER JOIN species_policy sp 
ON st.species_id = sp.species_id
LIMIT 10;

SELECT * 
FROM alert 
ORDER BY triggered_on DESC 
LIMIT 10;

SELECT * FROM data_log;

WITH risk_data AS (
    SELECT 
        species_id,
        AVG(population_count) AS avg_pop,
        AVG(growth_rate) AS growth
    FROM population_record
    GROUP BY species_id
)
SELECT 
    species_id,
    avg_pop,
    growth,
    CASE 
        WHEN growth < -0.2 THEN 'High Future Risk'
        ELSE 'Low Risk'
    END AS prediction
FROM risk_data;

DELIMITER $$

DROP PROCEDURE IF EXISTS cursor_species_analysis $$

CREATE PROCEDURE cursor_species_analysis()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE sid INT;

    DECLARE avg_pop FLOAT;
    DECLARE avg_growth FLOAT;

    DECLARE cur CURSOR FOR 
        SELECT species_id FROM species LIMIT 100;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;
     DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        INSERT INTO data_log(table_name, record_count, last_updated)
        VALUES ('ERROR_CURSOR', 0, NOW());
    END;
    OPEN cur;

    read_loop: LOOP
        FETCH cur INTO sid;
        IF done THEN
            LEAVE read_loop;
        END IF;

        -- REAL ANALYSIS
        SELECT 
            AVG(population_count), 
            AVG(growth_rate)
        INTO avg_pop, avg_growth
        FROM population_record
        WHERE species_id = sid;

        -- INSERT RESULT
        INSERT INTO data_log(table_name, record_count, last_updated)
        VALUES (
            CONCAT('species_', sid),
            avg_pop,
            NOW()
        );

    END LOOP;

    CLOSE cur;
END $$

DELIMITER ;

CALL cursor_species_analysis();
SELECT * FROM data_log LIMIT 10;

CREATE OR REPLACE VIEW high_risk_species AS
SELECT 
    s.species_id,
    s.common_name,
    ss.risk_score,
    ss.status,
    ss.calculated_on
FROM species_status ss
JOIN species s ON s.species_id = ss.species_id
WHERE ss.risk_score > 50;


SELECT 
    s.species_id,
    s.common_name,
    COUNT(DISTINCT l.region_id) AS regions_present,
    AVG(p.population_count) AS avg_population,
    AVG(p.growth_rate) AS avg_growth,
    AVG(w.temperature) AS avg_temp,
    AVG(n.sea_level) AS avg_sea,
    COUNT(DISTINCT st.threat_id) AS threat_count,
    compute_risk_score(
        AVG(p.population_count),
        AVG(p.growth_rate),
        COUNT(st.threat_id)
    ) AS risk_score,
    classify_status(
        AVG(p.population_count),
        AVG(p.growth_rate)
    ) AS status
FROM species s
JOIN population_record p ON s.species_id = p.species_id
JOIN location l ON p.location_id = l.location_id
LEFT JOIN weather w ON l.location_id = w.location_id
LEFT JOIN noaa_data n ON l.location_id = n.location_id
LEFT JOIN species_threat st ON s.species_id = st.species_id
GROUP BY s.species_id
HAVING risk_score > (
    SELECT AVG(risk_score) FROM species_status
)
ORDER BY risk_score DESC
LIMIT 20;


SELECT 
    r.region_id,
    r.name,
    AVG(n.sea_level) AS avg_sea_level,
    AVG(w.temperature) AS avg_temp,
    COUNT(DISTINCT s.species_id) AS biodiversity,
    SUM(CASE WHEN p.growth_rate < 0 THEN 1 ELSE 0 END) AS declining_species
FROM region r
JOIN location l ON r.region_id = l.region_id
JOIN population_record p ON l.location_id = p.location_id
JOIN species s ON p.species_id = s.species_id
LEFT JOIN weather w ON l.location_id = w.location_id
LEFT JOIN noaa_data n ON l.location_id = n.location_id
GROUP BY r.region_id
HAVING declining_species > 20
ORDER BY avg_sea_level DESC;

SELECT 
    a.alert_id,
    s.common_name,
    r.name AS region,
    a.severity,
    (
        SELECT AVG(pr.penalty)
        FROM policy_rule pr
        WHERE pr.policy_id IN (
            SELECT policy_id 
            FROM species_policy sp 
            WHERE sp.species_id = s.species_id
        )
    ) AS avg_penalty
FROM alert a
JOIN species s ON a.species_id = s.species_id
JOIN region r ON a.region_id = r.region_id
WHERE a.severity > (
    SELECT AVG(severity) FROM alert
)
ORDER BY a.severity DESC;


SELECT 
    s.species_id,
    s.common_name,
    MAX(w.temperature) AS max_temp,
    MIN(w.temperature) AS min_temp,
    AVG(p.population_count) AS avg_pop
FROM species s
JOIN population_record p ON s.species_id = p.species_id
JOIN location l ON p.location_id = l.location_id
JOIN weather w ON l.location_id = w.location_id
GROUP BY s.species_id
HAVING max_temp > 40 OR min_temp < 5;


SELECT 
    p.policy_id,
    COUNT(DISTINCT sp.species_id) AS species_covered,
    AVG(pr.penalty) AS avg_penalty,
    AVG(prs.population_estimate) AS avg_population
FROM policy p
JOIN species_policy sp ON p.policy_id = sp.policy_id
JOIN policy_rule pr ON p.policy_id = pr.policy_id
JOIN species_region_status prs ON sp.species_id = prs.species_id
GROUP BY p.policy_id
ORDER BY avg_population DESC;


SELECT 
    si.species_id,
    SUM(si.interaction_strength) AS total_interaction,
    ss.risk_score
FROM species_interaction si
JOIN species_status ss ON si.species_id = ss.species_id
GROUP BY si.species_id
ORDER BY total_interaction DESC;


/*CREATE TABLE temp_species_location AS
SELECT DISTINCT location_id, species_id
FROM population_record;*/

SELECT 
    l.habitat_type,
    COUNT(DISTINCT p.species_id) AS species_count,
    AVG(ss.risk_score) AS avg_risk
FROM location l
JOIN population_record p 
    ON l.location_id = p.location_id
JOIN species_status ss 
    ON p.species_id = ss.species_id
WHERE l.habitat_type IS NOT NULL
GROUP BY l.habitat_type
LIMIT 50;


SELECT 
    s.species_id,
    s.common_name,
    COUNT(DISTINCT l.region_id) AS regions,
    AVG(p.population_count) AS avg_pop,
    AVG(w.temperature) AS avg_temp,
    AVG(n.sea_level) AS sea_level,
    COUNT(DISTINCT st.threat_id) AS threats,
    compute_risk_score(
        AVG(p.population_count),
        AVG(p.growth_rate),
        COUNT(st.threat_id)
    ) AS risk,
    CASE 
        WHEN AVG(p.growth_rate) < -0.2 THEN 'Critical Future'
        ELSE 'Stable Future'
    END AS prediction
FROM species s
JOIN population_record p ON s.species_id = p.species_id
JOIN location l ON p.location_id = l.location_id
LEFT JOIN weather w ON l.location_id = w.location_id
LEFT JOIN noaa_data n ON l.location_id = n.location_id
LEFT JOIN species_threat st ON s.species_id = st.species_id
GROUP BY s.species_id
ORDER BY risk DESC
LIMIT 20;

DELIMITER $$

DROP TRIGGER IF EXISTS population_alert_trigger $$

CREATE TRIGGER population_alert_trigger
AFTER INSERT ON population_record
FOR EACH ROW
BEGIN
    IF NEW.growth_rate < -0.3 THEN
        INSERT INTO alert (
            alert_id,
            species_id,
            region_id,
            alert_type,
            severity,
            trigger_condition,
            triggered_on,
            resolved_flag
        )
        VALUES (
            FLOOR(RAND()*100000),
            NEW.species_id,
            1,
            'Population Decline',
            9,
            'Auto-detected',
            NOW(),
            FALSE
        );
    END IF;
END $$

DELIMITER ;

SELECT 
    r.researcher_id,
    r.name,
    COUNT(o.observation_id) AS total_observations,
    AVG(o.confidence_score) AS avg_confidence,
    AVG(o.count_observed) AS avg_count
FROM researcher r
JOIN observation o ON r.researcher_id = o.researcher_id
GROUP BY r.researcher_id
ORDER BY total_observations DESC
LIMIT 10;

SELECT 
    g.genus,
    f.family,
    g.species_count,
    f.avg_priority
FROM genus g
JOIN family f ON g.genus IS NOT NULL
ORDER BY g.species_count DESC
LIMIT 10;

SELECT 
    ds.name,
    ds.type,
    AVG(dl.record_count) AS avg_records
FROM data_source ds
JOIN data_log dl ON ds.source_id = dl.source_id
GROUP BY ds.source_id
ORDER BY avg_records DESC;

SELECT 
    p.program_id,
    p.name,
    COUNT(ps.species_id) AS species_covered,
    AVG(pr.effectiveness_score) AS avg_effectiveness
FROM program p
JOIN program_species ps ON p.program_id = ps.program_id
JOIN program_region pr ON p.program_id = pr.program_id
GROUP BY p.program_id
ORDER BY avg_effectiveness DESC;




#FOR UI
SELECT species_id FROM species_threat
UNION
SELECT species_id FROM species_policy;
SELECT COUNT(*) FROM species;
SELECT COUNT(*) FROM alert;
SELECT AVG(risk_score) FROM species_status;
SELECT region_id, COUNT(*) 
FROM species_region_status
GROUP BY region_id;
SELECT * FROM alert ORDER BY triggered_on DESC;
SELECT species_id, AVG(growth_rate)
FROM population_record
GROUP BY species_id;
SELECT * FROM high_risk_species LIMIT 20;
SELECT COUNT(*) FROM species;
SELECT COUNT(*) FROM population_record;
SELECT COUNT(*) FROM observation;
SELECT COUNT(*) FROM species_status;
SELECT * FROM species_status LIMIT 10;
SELECT * 
FROM species_status 
ORDER BY risk_score DESC 
LIMIT 10;
