-- View: view_order_summary
CREATE VIEW view_order_summary AS
SELECT o.order_id, c.name AS customer_name,
       (SELECT SUM(price * quantity) FROM order_items WHERE order_id = o.order_id) AS total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- Procedure: place_order()
DELIMITER //
CREATE PROCEDURE place_order(
  IN cust_id INT, IN prod_id INT, IN qty INT
)
BEGIN
  DECLARE ord_id INT;

  INSERT INTO orders (customer_id, order_date)
  VALUES (cust_id, CURDATE());

  SET ord_id = LAST_INSERT_ID();

  INSERT INTO order_items (order_id, product_id, quantity, price)
  SELECT ord_id, product_id, qty, price FROM products WHERE product_id = prod_id;
END;
//
DELIMITER ;

-- Function: get_order_total(order_id)
DELIMITER //
CREATE FUNCTION get_order_total(o_id INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
  DECLARE total DECIMAL(10,2);
  SELECT SUM(price * quantity) INTO total FROM order_items WHERE order_id = o_id;
  RETURN total;
END;
//
DELIMITER ;

-- Trigger: after_order_insert
DELIMITER //
CREATE TRIGGER after_order_insert
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
  INSERT INTO order_audit(order_id, log_time)
  VALUES (NEW.order_id, NOW());
END;
//
DELIMITER ;

-- Abstraction: Use view for employees
-- REVOKE SELECT ON customers FROM 'employee'@'localhost';
-- GRANT SELECT ON view_order_summary TO 'employee'@'localhost';
