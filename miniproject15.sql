-- View: view_book_availability
CREATE VIEW view_book_availability AS
SELECT book_id, title, available_copies FROM books WHERE available_copies > 0;

-- Procedure: issue_book()
DELIMITER //
CREATE PROCEDURE issue_book(IN member_id INT, IN book_id INT)
BEGIN
  INSERT INTO issues(member_id, book_id, issue_date)
  VALUES (member_id, book_id, CURDATE());

  UPDATE books SET available_copies = available_copies - 1 WHERE book_id = book_id;
END;
//
DELIMITER ;

-- Function: get_due_date()
DELIMITER //
CREATE FUNCTION get_due_date(issue_date DATE)
RETURNS DATE
DETERMINISTIC
BEGIN
  RETURN DATE_ADD(issue_date, INTERVAL 14 DAY);
END;
//
DELIMITER ;

-- Trigger: after_issue
DELIMITER //
CREATE TRIGGER after_issue
AFTER INSERT ON issues
FOR EACH ROW
BEGIN
  UPDATE books SET available_copies = available_copies - 1
  WHERE book_id = NEW.book_id;
END;
//
DELIMITER ;

-- Abstraction: views hide supplier & price from members
