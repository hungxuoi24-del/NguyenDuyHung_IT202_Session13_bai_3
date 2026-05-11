CREATE DATABASE session13_bai3;
USE session13_bai3;

CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    medicine_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock INT DEFAULT 0
);

CREATE TABLE Price_Changes_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_id INT,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    status_change VARCHAR(20),
    difference_amount DECIMAL(10,2)
);

INSERT INTO Medicines
VALUES
(1, 'Paracetamol', 10000, 50),
(2, 'Amoxicillin', 25000, 30),
(3, 'Vitamin C', 15000, 100);

DELIMITER //
CREATE TRIGGER trg_price_change
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
	IF NEW.price < 0 THEN 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Giá mới của thuốc không hợp lệ!';
	END IF;
    
    IF NEW.price > OLD.price THEN 
		INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, status_change, difference_amount)
        VALUES 
        (OLD.medicine_id, OLD.price, NEW.price, 'Tăng giá', NEW.price - OLD.price);
	ELSEIF NEW.price < OLD.price THEN 
		INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, status_change, difference_amount)
        VALUES
        (OLD.medicine_id, OLD.price, NEW.price, 'Giảm giá', OLD.price - NEW.price);
	END IF;
END //
DELIMITER ;

-- UPDATE tăng giá hợp lệ 
UPDATE Medicines
SET price = 20000
WHERE medicine_id = 1;

-- UPDATE giảm giá hợp lệ
UPDATE Medicines
SET price = 10000
WHERE medicine_id = 2;

-- UPDATE tồn kho (giá không đổi - khong sinh log)
UPDATE Medicines 
SET stock = 200
WHERE medicine_id = 1;

-- UPDATE giá mới là số âm
UPDATE Medicines 
SET price = -50000
WHERE medicine_id = 1;

SELECT * FROM Medicines;
SELECT * FROM Price_Changes_Log;
