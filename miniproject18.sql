-- View: view_flight_schedule
CREATE VIEW view_flight_schedule AS
SELECT flight_id, airline, departure_airport, arrival_airport, flight_date
FROM flights;

-- Procedure: book_flight()
DELIMITER //
CREATE PROCEDURE book_flight(IN pass_id INT, IN flight_id INT)
BEGIN
  INSERT INTO bookings(passenger_id, flight_id, booking_date)
  VALUES (pass_id, flight_id, CURDATE());

  SELECT CONCAT('PNR-', LAST_INSERT_ID()) AS pnr;
END;
//
DELIMITER ;

-- Function: get_passenger_count()
DELIMITER //
CREATE FUNCTION get_passenger_count(f_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
  DECLARE total INT;
  SELECT COUNT(*) INTO total FROM bookings WHERE flight_id = f_id;
  RETURN total;
END;
//
DELIMITER ;

-- Trigger: after_checkin
DELIMITER //
CREATE TRIGGER after_checkin
AFTER INSERT ON checkins
FOR EACH ROW
BEGIN
  UPDATE passengers SET status = 'Boarded' WHERE passenger_id = NEW.passenger_id;
END;
//
DELIMITER ;
