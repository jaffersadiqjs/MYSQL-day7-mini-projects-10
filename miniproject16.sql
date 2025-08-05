-- View: view_attendance_summary
CREATE VIEW view_attendance_summary AS
SELECT a.member_id, s.session_date, t.name AS trainer_name
FROM attendance a
JOIN sessions s ON a.session_id = s.session_id
JOIN trainers t ON s.trainer_id = t.trainer_id;

-- Procedure: log_attendance()
DELIMITER //
CREATE PROCEDURE log_attendance(IN member_id INT, IN session_id INT)
BEGIN
  INSERT INTO attendance(member_id, session_id, attended_at)
  VALUES (member_id, session_id, NOW());
END;
//
DELIMITER ;

-- Function: get_monthly_visits()
DELIMITER //
CREATE FUNCTION get_monthly_visits(member_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
  DECLARE total INT;
  SELECT COUNT(*) INTO total FROM attendance
  WHERE member_id = member_id AND MONTH(attended_at) = MONTH(CURDATE());
  RETURN total;
END;
//
DELIMITER ;

-- Trigger: after_attendance
DELIMITER //
CREATE TRIGGER after_attendance
AFTER INSERT ON attendance
FOR EACH ROW
BEGIN
  UPDATE members SET points = points + 10 WHERE member_id = NEW.member_id;
END;
//
DELIMITER ;

-- Public Dashboard View
CREATE VIEW view_active_members AS
SELECT member_id, name, points FROM members WHERE points > 100;
