CREATE TABLE talent_match_results (
    id INT IDENTITY(1,1) PRIMARY KEY,
    employee_id VARCHAR(50),
    fullname NVARCHAR(255),
    directorate NVARCHAR(255),
    position NVARCHAR(255),
    grade NVARCHAR(50),
    motivation_and_drive FLOAT,
    leadership_and_influence FLOAT,
    creativity_and_innovation_orientation FLOAT,
    social_orientation_and_collaboration FLOAT,
    adaptability_and_stress_tolerance FLOAT,
    conscientiousness_and_reliability FLOAT,
    cognitive_complexity_and_problem_solving FLOAT,
    cultural_and_values_urgency FLOAT,
    final_match_rate FLOAT,
)

DROP PROCEDURE IF EXISTS sp_calculate_talent_match;