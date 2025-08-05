-- View: view_account_summary
CREATE VIEW view_account_summary AS
SELECT customer_id, account_no, balance FROM accounts;

-- Procedure: transfer_funds()
DELIMITER //
CREATE PROCEDURE transfer_funds(
  IN from_ac INT, IN to_ac INT, IN amount DECIMAL(10,2)
)
BEGIN
  DECLARE from_balance DECIMAL(10,2);
  SELECT balance INTO from_balance FROM accounts WHERE account_id = from_ac;

  IF from_balance < amount THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient balance';
  ELSE
    UPDATE accounts SET balance = balance - amount WHERE account_id = from_ac;
    UPDATE accounts SET balance = balance + amount WHERE account_id = to_ac;

    INSERT INTO transactions(account_id, type, amount) VALUES (from_ac, 'debit', amount);
    INSERT INTO transactions(account_id, type, amount) VALUES (to_ac, 'credit', amount);
  END IF;
END;
//
DELIMITER ;

-- Function: get_transaction_count()
DELIMITER //
CREATE FUNCTION get_transaction_count(account_id INT)
RETURNS INT
DETERMINISTIC
BEGIN
  DECLARE count INT;
  SELECT COUNT(*) INTO count FROM transactions WHERE account_id = account_id;
  RETURN count;
END;
//
DELIMITER ;

-- Trigger: before_transfer (as part of procedure logic above)
