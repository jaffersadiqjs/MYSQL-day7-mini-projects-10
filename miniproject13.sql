-- View: view_student_grades
CREATE VIEW view_student_grades AS
SELECT student_id, subject_name, marks
FROM grades;

-- Procedure: update_grade()
DELIMITER //
CREATE PROCEDURE update_grade(
  IN s_id INT, IN sub_id INT, IN new_marks INT
)
BEGIN
  UPDATE grades SET marks = new_marks
  WHERE student_id = s_id AND subject_id = sub_id;

  INSERT INTO grade_audit(student_id, subject_id, updated_at)
  VALUES (s_id, sub_id, NOW());
END;
//
DELIMITER ;

-- Function: calculate_gpa(student_id)
DELIMITER //
CREATE FUNCTION calculate_gpa(s_id INT)
RETURNS DECIMAL(4,2)
DETERMINISTIC
BEGIN
  DECLARE gpa DECIMAL(4,2);
  SELECT AVG(marks) INTO gpa FROM grades WHERE student_id = s_id;
  RETURN gpa;
END;
//
DELIMITER ;

-- Trigger: before_update_grades
DELIMITER //
CREATE TRIGGER before_update_grades
BEFORE UPDATE ON grades
FOR EACH ROW
BEGIN
  IF EXISTS (
    SELECT 1 FROM grade_locks WHERE student_id = OLD.student_id AND locked = 1
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Grades are locked';
  END IF;
END;
//
DELIMITER ;

-- View: view_final_results
CREATE VIEW view_final_results AS
SELECT student_id, subject_name, marks
FROM grades
WHERE final = 1;
