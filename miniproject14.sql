-- View: view_menu_items
CREATE VIEW view_menu_items AS
SELECT item_id, item_name, price, available FROM menu WHERE available = 1;

-- Procedure: place_food_order()
DELIMITER //
CREATE PROCEDURE place_food_order(
  IN user_id INT, IN item_id INT, IN qty INT
)
BEGIN
  DECLARE receipt_id INT;

  INSERT INTO orders(user_id, order_date)
  VALUES (user_id, NOW());

  SET receipt_id = LAST_INSERT_ID();

  INSERT INTO order_items(order_id, item_id, quantity)
  VALUES (receipt_id, item_id, qty);

  UPDATE inventory SET stock = stock - qty WHERE item_id = item_id;

  SELECT receipt_id AS receipt;
END;
//
DELIMITER ;

-- Function: get_delivery_eta()
DELIMITER //
CREATE FUNCTION get_delivery_eta(order_id INT)
RETURNS VARCHAR(100)
DETERMINISTIC
BEGIN
  RETURN CONCAT('Estimated delivery by ', DATE_ADD(NOW(), INTERVAL 45 MINUTE));
END;
//
DELIMITER ;

-- Trigger: after_order_placed
DELIMITER //
CREATE TRIGGER after_order_placed
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
  INSERT INTO delivery_queue(order_id, status) VALUES (NEW.order_id, 'Queued');
END;
//
DELIMITER ;

-- Role abstraction: grant view_menu_items to customers only
