CREATE DATABASE biodiversity_db;
USE biodiversity_db;
CREATE TABLE species (
    species_id INT PRIMARY KEY,
    scientific_name VARCHAR(100),
    common_name VARCHAR(100),
    genus VARCHAR(50),
    family VARCHAR(50),
    discovery_year INT,
    extinction_flag BOOLEAN,
    avg_lifespan INT,
    avg_weight FLOAT,
    trophic_level VARCHAR(20),
    reproduction_rate FLOAT,
    migration_pattern VARCHAR(50),
    endemic_flag BOOLEAN,
    climate_sensitivity_index FLOAT,
    genetic_diversity_index FLOAT,
    habitat_specialization_index FLOAT,
    conservation_priority_score FLOAT
); 



CREATE TABLE region (
    region_id INT PRIMARY KEY,
    name VARCHAR(100),
    country VARCHAR(100),
    continent VARCHAR(50),
    climate_zone VARCHAR(50),
    avg_temperature FLOAT,
    avg_rainfall FLOAT,
    biodiversity_index FLOAT,
    pollution_index FLOAT,
    deforestation_rate FLOAT,
    human_population_density FLOAT,
    protected_area_flag BOOLEAN
);CREATE TABLE location (
    location_id INT PRIMARY KEY,
    latitude DOUBLE,
    longitude DOUBLE,
    altitude FLOAT,
    region_id INT,
    habitat_type VARCHAR(50),
    soil_type VARCHAR(50),
    water_availability_index FLOAT,
    urban_proximity FLOAT,
    risk_zone_flag BOOLEAN,
    FOREIGN KEY (region_id) REFERENCES region(region_id)
);


CREATE TABLE researcher (
    researcher_id INT PRIMARY KEY,
    name VARCHAR(100),
    institution VARCHAR(100),
    country VARCHAR(100),
    specialization VARCHAR(100),
    experience_years INT,
    publications_count INT,
    h_index INT,
    field_expertise_score FLOAT
);CREATE TABLE observation (
    observation_id INT PRIMARY KEY,
    species_id INT,
    researcher_id INT,
    location_id INT,
    date DATE,
    time VARCHAR(20),
    method VARCHAR(50),
    device_used VARCHAR(50),
    count_observed INT,
    behavior_observed VARCHAR(50),
    confidence_score FLOAT,
    environmental_noise FLOAT,
    observer_notes TEXT,
    FOREIGN KEY (species_id) REFERENCES species(species_id),
    FOREIGN KEY (researcher_id) REFERENCES researcher(researcher_id),
    FOREIGN KEY (location_id) REFERENCES location(location_id)
);CREATE TABLE population_record (
    species_id INT,
    location_id INT,
    year INT,
    population_count INT,
    birth_rate FLOAT,
    death_rate FLOAT,
    migration_rate FLOAT,
    growth_rate FLOAT,
    confidence_score FLOAT,
    data_source VARCHAR(50),
    PRIMARY KEY (species_id, location_id, year),
    FOREIGN KEY (species_id) REFERENCES species(species_id),
    FOREIGN KEY (location_id) REFERENCES location(location_id)
);CREATE TABLE weather (
    location_id INT,
    date DATE,
    temperature FLOAT,
    humidity FLOAT,
    rainfall FLOAT,
    wind_speed FLOAT,
    pressure FLOAT,
    solar_radiation FLOAT,
    extreme_event_flag BOOLEAN,
    PRIMARY KEY (location_id, date),
    FOREIGN KEY (location_id) REFERENCES location(location_id)
);CREATE TABLE noaa_data (
    location_id INT,
    date DATE,
    ocean_temp FLOAT,
    salinity FLOAT,
    sea_level FLOAT,
    chlorophyll_index FLOAT,
    current_speed FLOAT,
    wave_height FLOAT,
    anomaly_index FLOAT,
    PRIMARY KEY (location_id, date),
    FOREIGN KEY (location_id) REFERENCES location(location_id)
);CREATE TABLE program (
    program_id INT PRIMARY KEY,
    name VARCHAR(100),
    organization VARCHAR(100),
    budget FLOAT,
    start_date DATE,
    end_date DATE,
    success_rate FLOAT
);CREATE TABLE threat (
    threat_id INT PRIMARY KEY,
    name VARCHAR(100),
    type VARCHAR(50),
    severity_scale INT,
    human_induced_flag BOOLEAN
);CREATE TABLE policy (
    policy_id INT PRIMARY KEY,
    name VARCHAR(100),
    organization VARCHAR(100),
    enforcement_level VARCHAR(50),
    implementation_date DATE,
    effectiveness_score FLOAT
);

CREATE TABLE policy_rule (
    rule_id INT PRIMARY KEY,
    policy_id INT,
    description TEXT,
    penalty FLOAT,
    FOREIGN KEY (policy_id) REFERENCES policy(policy_id)
);


CREATE TABLE species_threat (
    species_id INT,
    threat_id INT,
    severity INT,
    exposure_level FLOAT,
    mitigation_status VARCHAR(50),
    PRIMARY KEY (species_id, threat_id),
    FOREIGN KEY (species_id) REFERENCES species(species_id),
    FOREIGN KEY (threat_id) REFERENCES threat(threat_id)
);

CREATE TABLE species_policy (
    species_id INT,
    policy_id INT,
    compliance_status VARCHAR(50),
    enforcement_priority INT,
    PRIMARY KEY (species_id, policy_id),
    FOREIGN KEY (species_id) 
    
    REFERENCES species(species_id),
    FOREIGN KEY (policy_id) REFERENCES policy(policy_id)
);


CREATE TABLE program_region (
    program_id INT,
    region_id INT,
    budget_allocated FLOAT,
    effectiveness_score FLOAT,
    PRIMARY KEY (program_id, region_id),
    FOREIGN KEY (program_id) REFERENCES program(program_id),
    FOREIGN KEY (region_id) REFERENCES region(region_id)
);

CREATE TABLE alert (
    alert_id INT PRIMARY KEY,
    species_id INT,
    region_id INT,
    alert_type VARCHAR(50),
    severity INT,
    trigger_condition VARCHAR(100),
    triggered_on DATE,
    resolved_flag BOOLEAN,
    FOREIGN KEY (species_id) REFERENCES species(species_id),
    FOREIGN KEY (region_id) REFERENCES region(region_id)
);

SELECT COUNT(*) FROM species;
SELECT COUNT(*) FROM observation;
SELECT COUNT(*) FROM species_threat;
SELECT COUNT(*) FROM program_species;

ALTER TABLE program_species 
MODIFY monitoring_frequency VARCHAR(50);

DROP TABLE program_species;

CREATE TABLE program_species (
    program_id INT,
    species_id INT,
    impact_score FLOAT,
    monitoring_frequency VARCHAR(50),
    intervention_type VARCHAR(50),
    PRIMARY KEY (program_id, species_id),
    FOREIGN KEY (program_id) REFERENCES program(program_id),
    FOREIGN KEY (species_id) REFERENCES species(species_id)
);

CREATE TABLE species_threat (
    species_id INT,
    threat_id INT,
    impact_level INT,
    PRIMARY KEY (species_id, threat_id),
    FOREIGN KEY (species_id) REFERENCES species(species_id),
    FOREIGN KEY (threat_id) REFERENCES threat(threat_id)
);
SET FOREIGN_KEY_CHECKS = 0;

SELECT 'species' AS table_name, COUNT(*) FROM species
UNION ALL
SELECT 'region', COUNT(*) FROM region
UNION ALL
SELECT 'location', COUNT(*) FROM location
UNION ALL
SELECT 'researcher', COUNT(*) FROM researcher
UNION ALL
SELECT 'observation', COUNT(*) FROM observation
UNION ALL
SELECT 'population_record', COUNT(*) FROM population_record
UNION ALL
SELECT 'weather', COUNT(*) FROM weather
UNION ALL
SELECT 'noaa_data', COUNT(*) FROM noaa_data
UNION ALL
SELECT 'threat', COUNT(*) FROM threat
UNION ALL
SELECT 'policy', COUNT(*) FROM policy
UNION ALL
SELECT 'program', COUNT(*) FROM program
UNION ALL
SELECT 'species_threat', COUNT(*) FROM species_threat
UNION ALL
SELECT 'species_policy', COUNT(*) FROM species_policy
UNION ALL
SELECT 'program_species', COUNT(*) FROM program_species
UNION ALL
SELECT 'program_region', COUNT(*) FROM program_region
UNION ALL
SELECT 'policy_rule', COUNT(*) FROM policy_rule
UNION ALL
SELECT 'alert', COUNT(*) FROM alert;
select * from policy_rule;

TRUNCATE TABLE policy_rule;
SET FOREIGN_KEY_CHECKS = 0;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE genus AS
SELECT 
    genus,
    COUNT(*) AS species_count,
    AVG(avg_weight) AS avg_weight,
    AVG(genetic_diversity_index) AS diversity_index
FROM species
GROUP BY genus;

CREATE TABLE family AS
SELECT 
    family,
    COUNT(*) AS species_count,
    AVG(avg_lifespan) AS avg_lifespan,
    AVG(conservation_priority_score) AS avg_priority
FROM species
GROUP BY family;

CREATE TABLE habitat AS
SELECT 
    habitat_type,
    AVG(water_availability_index) AS avg_water_availability,
    AVG(urban_proximity) AS urban_pressure,
    COUNT(*) AS location_count
FROM location
GROUP BY habitat_type;

CREATE TABLE habitat_vegetation AS
SELECT 
    habitat_type,
    CASE 
        WHEN AVG(water_availability_index) > 0.6 THEN 'dense'
        WHEN AVG(water_availability_index) > 0.3 THEN 'moderate'
        ELSE 'sparse'
    END AS vegetation_type,
    AVG(water_availability_index) * 100 AS coverage_percentage
FROM location
GROUP BY habitat_type;


CREATE TABLE species_distribution AS
SELECT
    o.species_id,
    l.region_id,
    COUNT(*) AS observation_count,
    AVG(o.count_observed) AS avg_density,
    AVG(o.confidence_score) AS avg_confidence,
    MAX(o.date) AS last_seen
FROM observation o
JOIN location l ON o.location_id = l.location_id
GROUP BY o.species_id, l.region_id;

CREATE TABLE species_region_status AS
SELECT
    p.species_id,
    l.region_id,
    AVG(p.population_count) AS population_estimate,
    AVG(p.growth_rate) AS avg_growth_rate,
    CASE
        WHEN AVG(p.growth_rate) > 0 THEN 'increasing'
        ELSE 'declining'
    END AS trend,
    MAX(p.year) AS last_recorded_year
FROM population_record p
JOIN location l ON p.location_id = l.location_id
GROUP BY p.species_id, l.region_id;

CREATE TABLE species_interaction AS
SELECT
    o1.species_id,
    o2.species_id AS related_species_id,
    COUNT(*) AS interaction_strength,
    AVG(o1.confidence_score) AS avg_confidence,
    COUNT(DISTINCT o1.location_id) AS shared_locations
FROM observation o1
JOIN observation o2
ON o1.location_id = o2.location_id
AND o1.species_id <> o2.species_id
GROUP BY o1.species_id, o2.species_id
LIMIT 50000;


CREATE TABLE policy_region AS
SELECT
    pr.program_id,
    pr.region_id,
    AVG(pr.effectiveness_score) AS avg_effectiveness,
    COUNT(*) AS program_count
FROM program_region pr
GROUP BY pr.region_id, pr.program_id;


CREATE TABLE alert_policy AS
SELECT
    a.alert_id,
    p.policy_id,
    a.severity,
    p.effectiveness_score,
    CASE 
        WHEN a.severity > 7 THEN 'immediate_action'
        ELSE 'monitor'
    END AS action_taken
FROM alert a
JOIN policy p
ON p.policy_id = a.region_id
LIMIT 1000;

CREATE TABLE data_source (
    source_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    type VARCHAR(50),
    reliability_score FLOAT
);


CREATE TABLE data_log AS
SELECT
    1 AS source_id,
    'observation' AS table_name,
    COUNT(*) AS record_count,
    NOW() AS last_updated
FROM observation;

SELECT 'species' AS table_name, COUNT(*) FROM species
UNION ALL
SELECT 'region', COUNT(*) FROM region
UNION ALL
SELECT 'location', COUNT(*) FROM location
UNION ALL
SELECT 'researcher', COUNT(*) FROM researcher
UNION ALL
SELECT 'observation', COUNT(*) FROM observation
UNION ALL
SELECT 'population_record', COUNT(*) FROM population_record
UNION ALL
SELECT 'weather', COUNT(*) FROM weather
UNION ALL
SELECT 'noaa_data', COUNT(*) FROM noaa_data
UNION ALL
SELECT 'program', COUNT(*) FROM program
UNION ALL
SELECT 'threat', COUNT(*) FROM threat
UNION ALL
SELECT 'policy', COUNT(*) FROM policy
UNION ALL
SELECT 'species_threat', COUNT(*) FROM species_threat
UNION ALL
SELECT 'species_policy', COUNT(*) FROM species_policy
UNION ALL
SELECT 'program_species', COUNT(*) FROM program_species
UNION ALL
SELECT 'program_region', COUNT(*) FROM program_region
UNION ALL
SELECT 'policy_rule', COUNT(*) FROM policy_rule
UNION ALL
SELECT 'alert', COUNT(*) FROM alert

-- DERIVED TABLES
UNION ALL
SELECT 'genus', COUNT(*) FROM genus
UNION ALL
SELECT 'family', COUNT(*) FROM family
UNION ALL
SELECT 'habitat', COUNT(*) FROM habitat
UNION ALL
SELECT 'habitat_vegetation', COUNT(*) FROM habitat_vegetation
UNION ALL
SELECT 'species_distribution', COUNT(*) FROM species_distribution
UNION ALL
SELECT 'species_region_status', COUNT(*) FROM species_region_status
UNION ALL
SELECT 'species_interaction', COUNT(*) FROM species_interaction
UNION ALL
SELECT 'policy_region', COUNT(*) FROM policy_region
UNION ALL
SELECT 'alert_policy', COUNT(*) FROM alert_policy
UNION ALL
SELECT 'data_source', COUNT(*) FROM data_source
UNION ALL
SELECT 'data_log', COUNT(*) FROM data_log;

DROP TABLE habitat;

CREATE TABLE habitat AS
SELECT 
    habitat_type,
    COUNT(*) AS location_count,
    AVG(water_availability_index) AS avg_water,
    AVG(urban_proximity) AS urban_pressure,
    AVG(altitude) AS avg_altitude
FROM location
GROUP BY habitat_type;
DROP TABLE IF EXISTS habitat_vegetation;
DROP TABLE IF EXISTS alert_policy;
DROP TABLE IF EXISTS data_log;
DROP TABLE IF EXISTS data_source;



CREATE TABLE habitat_vegetation AS
SELECT 
    l.habitat_type,
    v.vegetation_type,
    ROUND(RAND()*100,2) AS coverage_percentage
FROM location l
JOIN (
    SELECT 'dense' AS vegetation_type
    UNION ALL SELECT 'moderate'
    UNION ALL SELECT 'sparse'
    UNION ALL SELECT 'grassland'
    UNION ALL SELECT 'forest'
) V;

CREATE TABLE alert_policy AS
SELECT 
    a.alert_id,
    p.policy_id,
    a.severity,
    p.effectiveness_score,
    CASE 
        WHEN a.severity > 7 THEN 'critical'
        ELSE 'monitor'
    END AS action_taken
FROM alert a
JOIN policy p
ON MOD(a.alert_id, (SELECT COUNT(*) FROM policy)) = p.policy_id;

CREATE TABLE data_source (
    source_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    type VARCHAR(50),
    reliability_score FLOAT
);

INSERT INTO data_source (name, type, reliability_score)
SELECT 
    CONCAT('Source_', ROW_NUMBER() OVER()),
    'generated',
    ROUND(0.7 + RAND()*0.3,2)
FROM species
LIMIT 20;

CREATE TABLE data_log AS
SELECT 
    FLOOR(1 + RAND()*5) AS source_id,
    table_name,
    record_count,
    NOW() AS last_updated
FROM (
    SELECT 'species' AS table_name, COUNT(*) AS record_count FROM species
    UNION ALL
    SELECT 'observation', COUNT(*) FROM observation
    UNION ALL
    SELECT 'population_record', COUNT(*) FROM population_record
    UNION ALL
    SELECT 'weather', COUNT(*) FROM weather
    UNION ALL
    SELECT 'noaa_data', COUNT(*) FROM noaa_data
    UNION ALL
    SELECT 'alert', COUNT(*) FROM alert
    UNION ALL
    SELECT 'policy_rule', COUNT(*) FROM policy_rule
) t;

CREATE TABLE data_source (
    source_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    type VARCHAR(50),
    reliability_score FLOAT
);



SELECT 'species' AS table_name, COUNT(*) FROM species
UNION ALL
SELECT 'region', COUNT(*) FROM region
UNION ALL
SELECT 'location', COUNT(*) FROM location
UNION ALL
SELECT 'researcher', COUNT(*) FROM researcher
UNION ALL
SELECT 'observation', COUNT(*) FROM observation
UNION ALL
SELECT 'population_record', COUNT(*) FROM population_record
UNION ALL
SELECT 'weather', COUNT(*) FROM weather
UNION ALL
SELECT 'noaa_data', COUNT(*) FROM noaa_data
UNION ALL
SELECT 'program', COUNT(*) FROM program
UNION ALL
SELECT 'threat', COUNT(*) FROM threat
UNION ALL
SELECT 'policy', COUNT(*) FROM policy
UNION ALL
SELECT 'policy_rule', COUNT(*) FROM policy_rule
UNION ALL
SELECT 'alert', COUNT(*) FROM alert

-- RELATION TABLES
UNION ALL
SELECT 'program_species', COUNT(*) FROM program_species
UNION ALL
SELECT 'program_region', COUNT(*) FROM program_region
UNION ALL
SELECT 'species_policy', COUNT(*) FROM species_policy
UNION ALL
SELECT 'species_threat', COUNT(*) FROM species_threat

-- DERIVED / EXTRA TABLES
UNION ALL
SELECT 'genus', COUNT(*) FROM genus
UNION ALL
SELECT 'family', COUNT(*) FROM family
UNION ALL
SELECT 'habitat', COUNT(*) FROM habitat
UNION ALL
SELECT 'habitat_vegetation', COUNT(*) FROM habitat_vegetation
UNION ALL
SELECT 'species_distribution', COUNT(*) FROM species_distribution
UNION ALL
SELECT 'species_region_status', COUNT(*) FROM species_region_status
UNION ALL
SELECT 'species_interaction', COUNT(*) FROM species_interaction
UNION ALL
SELECT 'policy_region', COUNT(*) FROM policy_region
UNION ALL
SELECT 'alert_policy', COUNT(*) FROM alert_policy
UNION ALL
SELECT 'data_source', COUNT(*) FROM data_source
UNION ALL
SELECT 'data_log', COUNT(*) FROM data_log;


INSERT INTO data_source (name, type, reliability_score) VALUES
('Field Survey', 'primary', 0.92),
('Satellite Imaging', 'remote sensing', 0.88),
('NOAA Ocean Data', 'external', 0.95),
('Research Publications', 'secondary', 0.85),
('NGO Biodiversity Reports', 'secondary', 0.80),
('Government Database', 'official', 0.90),
('Sensor Network', 'iot', 0.87);

CREATE TABLE species_status (
    species_id INT PRIMARY KEY,
    status VARCHAR(50),
    calculated_on DATETIME,
    risk_score FLOAT
);



SELECT 'species_status', COUNT(*) FROM species_status;

