INSERT INTO customers VALUES
(1, 'Mr Migo', 'migo1@gmail.com', 1000.00);

INSERT INTO customers VALUES
(2, 'Mrs Migo', 'migo2@gmail.com', 1100.00);

INSERT INTO customers VALUES
(3, 'Migo jr', 'migo3@gmail.com', 1200.00);

INSERT INTO accounts
(iban, cust_id, balance, currency, account_type, status)
VALUES
('GR1601101250000000012300695', 1, 1500.00, 'EUR', 'CHECKING', 'ACTIVE');

INSERT INTO accounts
(iban, cust_id, balance, currency, account_type, status)
VALUES
('GR1601101250000000012300696', 1, 1000.00, 'USD', 'SAVINGS', 'ACTIVE');

INSERT INTO accounts
(iban, cust_id, balance, currency, account_type, status)
VALUES
('GR1601101250000000012300697', 2, 1100.00, 'EUR', 'LOAN', 'FROZEN');

INSERT INTO accounts
(iban, cust_id, balance, currency, account_type, status)
VALUES
('GR1601101250000000012300698', 2, 1200.00, 'EUR', 'CHECKING', 'ACTIVE');

INSERT INTO accounts
(iban, cust_id, balance, currency, account_type, status)
VALUES
('GR1601101250000000012300699', 3, 500.00, 'USD', 'SAVINGS', 'CLOSED');

INSERT INTO accounts
(iban, cust_id, balance, currency, account_type, status)
VALUES
('GR1601101250000000012300700', 3, 3200.00, 'EUR', 'LOAN', 'ACTIVE');

COMMIT;