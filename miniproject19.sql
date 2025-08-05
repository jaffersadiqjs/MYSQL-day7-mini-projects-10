-- View: view_now_showing
CREATE VIEW view_now_showing AS
SELECT show_id, movie_title, show_time FROM shows WHERE status = 'Running';

-- Procedure: book_ticket()
DELIMITER //
CREATE PROCEDURE book_ticket(IN user_id INT, IN show_id INT, IN seat_no VARCHAR(10))
BEGIN
  INSERT INTO tickets(user_id, show_id, seat_no)
  VALUES (user_id, show_id, seat_no);

  UPDATE seats SET available = 0 WHERE show_id = show_id AND seat_no = seat_no;
END;
//
DELIMITER ;

-- Function: get_available_seats()
DELIMITER //
CREATE FUNCTION get_available_seats(s_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
  DECLARE count INT;
  SELECT COUNT(*) INTO count FROM seats WHERE show_id = s_id AND available = 1;
  RETURN count;
END;
//
DELIMITER ;

-- Trigger: before_booking
DELIMITER //
CREATE TRIGGER before_booking
BEFORE INSERT ON tickets
FOR EACH ROW
BEGIN
  IF (SELECT available FROM seats WHERE show_id = NEW.show_id AND seat_no = NEW.seat_no) = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Seat already booked';
  END IF;
END;
//
DELIMITER ;
