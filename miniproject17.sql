-- View: view_available_rooms
CREATE VIEW view_available_rooms AS
SELECT room_id, room_type, price FROM rooms WHERE maintenance = 0 AND available = 1;

-- Procedure: book_room()
DELIMITER //
CREATE PROCEDURE book_room(IN guest_id INT, IN room_id INT, IN checkin DATE, IN checkout DATE)
BEGIN
  INSERT INTO bookings(guest_id, room_id, check_in, check_out)
  VALUES (guest_id, room_id, checkin, checkout);

  UPDATE rooms SET available = 0 WHERE room_id = room_id;
END;
//
DELIMITER ;

-- Function: calculate_stay_cost()
DELIMITER //
CREATE FUNCTION calculate_stay_cost(rate DECIMAL(10,2), checkin DATE, checkout DATE)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
  RETURN DATEDIFF(checkout, checkin) * rate;
END;
//
DELIMITER ;

-- Trigger: after_booking
DELIMITER //
CREATE TRIGGER after_booking
AFTER INSERT ON bookings
FOR EACH ROW
BEGIN
  UPDATE rooms SET available = 0 WHERE room_id = NEW.room_id;
END;
//
DELIMITER ;
