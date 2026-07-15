CREATE DATABASE session_X;
use session_X;
-- BAI1

CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    balance DECIMAL(10,2) NOT NULL
);

CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    from_account_id INT NOT NULL,
    to_account_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    transaction_date DATETIME NOT NULL,
    FOREIGN KEY (from_account_id) REFERENCES accounts(account_id),
    FOREIGN KEY (to_account_id) REFERENCES accounts(account_id)
);

INSERT INTO accounts (
    account_id,
    balance
)
VALUES
    (1, 5000000),
    (2, 7500000),
    (3, 3200000),
    (4, 9800000),
    (5, 4500000),
    (6, 6100000),
    (7, 8700000),
    (8, 2900000),
    (9, 12000000),
    (10, 5300000);

SELECT *
FROM accounts
WHERE account_id = 1;
START TRANSACTION;
UPDATE accounts
SET balance = balance + 1000000
WHERE account_id = 1;
COMMIT;
-- BAI2
UPDATE accounts
SET balance = 300000
WHERE account_id = 2;
DELIMITER $$

CREATE PROCEDURE withdraw_money(
    IN p_account_id INT,
    IN p_amount DECIMAL(10,2)
)
BEGIN
    DECLARE v_balance DECIMAL(10,2);

    START TRANSACTION;

    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_account_id;

    SELECT balance
    INTO v_balance
    FROM accounts
    WHERE account_id = p_account_id;

    IF v_balance < 0 THEN
        ROLLBACK;

        SELECT 'Số dư không đủ' AS message;
    ELSE
        COMMIT;

        SELECT 'Rút tiền thành công' AS message;
    END IF;
END $$

DELIMITER ;
-- BAI3
CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY AUTO_INCREMENT,
    account_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    log_message VARCHAR(255) NOT NULL,
    transaction_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
	FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);
DELIMITER $$

CREATE PROCEDURE deposit_with_logging(
    IN p_account_id INT,
    IN p_amount DECIMAL(10,2)
)
BEGIN
    BEGIN
        ROLLBACK;

        SELECT
            'Giao dịch thất bại, toàn bộ thay đổi đã được hoàn tác'
            AS message;
    END;

    START TRANSACTION;

    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_account_id;
    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Tài khoản không tồn tại';
    END IF;


    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Số tiền nạp phải lớn hơn 0';
    END IF;

    INSERT INTO transactions (
        account_id,
        amount,
        log_message
    )
    VALUES (
        p_account_id,
        p_amount,
        'Nạp tiền vào tài khoản'
    );

    COMMIT;

    SELECT
        'Nạp tiền và ghi lịch sử giao dịch thành công'
        AS message;
END $$

DELIMITER ;




