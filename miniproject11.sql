-- View: view_patient_summary (hides billing details)
CREATE VIEW view_patient_summary AS
SELECT 
    p.name, 
    TIMESTAMPDIFF(YEAR, p.dob, CURDATE()) AS age, 
    (SELECT appointment_date FROM appointments a 
     WHERE a.patient_id = p.patient_id 
     ORDER BY appointment_date DESC LIMIT 1) AS latest_appointment
FROM patients p;

-- Stored Procedure: add_patient_visit()
DELIMITER //
CREATE PROCEDURE add_patient_visit(
    IN p_id INT, 
    IN doc_id INT, 
    IN visit_date DATE
)
BEGIN
    INSERT INTO appointments (patient_id, doctor_id, appointment_date)
    VALUES (p_id, doc_id, visit_date);
    
    INSERT INTO visit_log (patient_id, visit_date)
    VALUES (p_id, visit_date);
END;
//
DELIMITER ;

-- Function: get_doctor_schedule()
DELIMITER //
CREATE FUNCTION get_doctor_schedule(d_id INT)
RETURNS TEXT
DETERMINISTIC
BEGIN
    DECLARE schedule TEXT DEFAULT '';
    SELECT GROUP_CONCAT(appointment_date ORDER BY appointment_date)
    INTO schedule
    FROM appointments
    WHERE doctor_id = d_id;
    RETURN schedule;
END;
//
DELIMITER ;

-- Trigger: after_insert_appointment to update doctor availability
DELIMITER //
CREATE TRIGGER after_insert_appointment
AFTER INSERT ON appointments
FOR EACH ROW
BEGIN
    UPDATE doctors 
    SET availability = 'No'
    WHERE doctor_id = NEW.doctor_id;
END;
//
DELIMITER ;

-- Abstraction: Limit access to views only for non-admin users
-- Example: user 'reception' only gets access to view, not tables
-- (Assuming GRANTs are handled by admin)
-- REVOKE SELECT, INSERT, UPDATE ON patients FROM 'reception'@'localhost';
-- GRANT SELECT ON view_patient_summary TO 'reception'@'localhost';
