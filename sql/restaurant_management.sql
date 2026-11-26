
-- PART 2 - QUESTION 1: CREATE DATABASE

CREATE DATABASE restaurant_management;
USE restaurant_management; 

-- PART 2 - QUESTION 2: CREATE TABLES

CREATE TABLE CUSTOMER (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Phone VARCHAR(20),
    Email VARCHAR(100)
) ENGINE=InnoDB;
CREATE TABLE EMPLOYEE (
    EmployeeID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Role VARCHAR(50) NOT NULL,
    Phone VARCHAR(20)
) ENGINE=InnoDB;
CREATE TABLE DINING_TABLE (
    TableID INT AUTO_INCREMENT PRIMARY KEY,
    TableNumber INT NOT NULL UNIQUE,
    Capacity INT NOT NULL,
    Status VARCHAR(20) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE MENU_ITEM (
    MenuItemID INT AUTO_INCREMENT PRIMARY KEY,
    ItemName VARCHAR(100) NOT NULL,
    Description VARCHAR(255),
    Price DECIMAL(10,2) NOT NULL,
    Availability BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;
CREATE TABLE RESTAURANT_ORDER (
    OrderID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    EmployeeID INT NOT NULL,
    TableID INT NOT NULL,
    OrderDateTime DATETIME NOT NULL,
    Status VARCHAR(30) NOT NULL,

    CONSTRAINT fk_order_customer
        FOREIGN KEY (CustomerID)
        REFERENCES CUSTOMER(CustomerID),

    CONSTRAINT fk_order_employee
        FOREIGN KEY (EmployeeID)
        REFERENCES EMPLOYEE(EmployeeID),

    CONSTRAINT fk_order_table
        FOREIGN KEY (TableID)
        REFERENCES DINING_TABLE(TableID)
) ENGINE=InnoDB;
CREATE TABLE ORDER_ITEM (
    OrderID INT NOT NULL,
    MenuItemID INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPriceAtOrder DECIMAL(10,2) NOT NULL,

    PRIMARY KEY (OrderID, MenuItemID),

    CONSTRAINT fk_orderitem_order
        FOREIGN KEY (OrderID)
        REFERENCES RESTAURANT_ORDER(OrderID),

    CONSTRAINT fk_orderitem_menuitem
        FOREIGN KEY (MenuItemID)
        REFERENCES MENU_ITEM(MenuItemID),

    CONSTRAINT chk_orderitem_quantity
        CHECK (Quantity > 0),

    CONSTRAINT chk_orderitem_price
        CHECK (UnitPriceAtOrder >= 0)
) ENGINE=InnoDB;
CREATE TABLE PAYMENT (
    PaymentID INT AUTO_INCREMENT PRIMARY KEY,
    OrderID INT NOT NULL UNIQUE,
    PaymentDateTime DATETIME NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    PaymentMethod VARCHAR(30) NOT NULL,

    CONSTRAINT fk_payment_order
        FOREIGN KEY (OrderID)
        REFERENCES RESTAURANT_ORDER(OrderID),

    CONSTRAINT chk_payment_amount
        CHECK (Amount >= 0)
) ENGINE=InnoDB;

USE restaurant_management;

DELIMITER //

CREATE TRIGGER trg_after_payment_insert
AFTER INSERT ON PAYMENT
FOR EACH ROW
BEGIN
    UPDATE RESTAURANT_ORDER
    SET Status = 'Paid'
    WHERE OrderID = NEW.OrderID;
END//

DELIMITER ;

SHOW TABLES;

-- PART 2 - QUESTION 3: INSERT DATA

INSERT INTO CUSTOMER (FirstName, LastName, Phone, Email)
VALUES
('Guilherme', 'Lima', '11987654321', 'guilherme.lima@email.com'),
('Beatriz', 'Demetrio', '11987654322', 'beatriz.demetrio@email.com'),
('Andre', 'Demetrio', '11987654323', 'andre.demetrio@email.com'),
('Gustavo', 'Lima', '11987654324', 'gustavo.lima@email.com'),
('Victor', 'Lima', '11987654325', 'victor.lima@email.com'),
('Cristina', 'Teixeira', '11987654326', 'cristina.teixeira@email.com'),
('Luciana', 'Teixeira', '11987654327', 'luciana.teixeira@email.com'),
('Zenayde', 'Teixeira', '11987654328', 'zenayde.teixeira@email.com'),
('Joao Vitor', 'Ramos', '11987654329', 'joao.ramos@email.com'),
('Alexandre', 'Marques', '11987654330', 'alexandre.marques@email.com');
INSERT INTO EMPLOYEE (FirstName, LastName, Role, Phone)
VALUES
('Pedro', 'Almeida', 'Manager', '11987654001'),
('Amanda', 'Souza', 'Waiter', '11987654002'),
('Thiago', 'Costa', 'Waiter', '11987654003'),
('Renata', 'Oliveira', 'Chef', '11987654004'),
('Marcelo', 'Ferreira', 'Cashier', '11987654005');
INSERT INTO DINING_TABLE (TableNumber, Capacity, Status)
VALUES
(1, 2, 'Available'),
(2, 2, 'Available'),
(3, 4, 'Available'),
(4, 4, 'Available'),
(5, 4, 'Available'),
(6, 6, 'Available'),
(7, 6, 'Available'),
(8, 8, 'Available');
INSERT INTO MENU_ITEM (ItemName, Description, Price, Availability)
VALUES
('Feijoada', 'Traditional Brazilian black bean stew', 18.50, TRUE),
('Picanha', 'Grilled Brazilian beef steak', 24.90, TRUE),
('Chicken Stroganoff', 'Brazilian style chicken stroganoff', 16.50, TRUE),
('Escondidinho', 'Cassava puree with shredded beef', 17.00, TRUE),
('Pao de Queijo', 'Brazilian cheese bread', 6.50, TRUE),
('Coxinha', 'Brazilian chicken croquette', 5.50, TRUE),
('Brigadeiro', 'Brazilian chocolate dessert', 4.50, TRUE),
('Pudim', 'Brazilian condensed milk pudding', 6.00, TRUE),
('Guarana', 'Brazilian soft drink', 3.50, TRUE),
('Caipirinha', 'Brazilian lime cocktail', 9.50, TRUE),
('Fresh Orange Juice', 'Freshly squeezed orange juice', 4.50, TRUE),
('Acai Bowl', 'Acai berry bowl with banana and granola', 8.50, TRUE);
SELECT CustomerID, FirstName, LastName FROM CUSTOMER;

SELECT EmployeeID, FirstName, LastName FROM EMPLOYEE;

SELECT TableID, TableNumber FROM DINING_TABLE;

SELECT MenuItemID, ItemName, Price FROM MENU_ITEM;
INSERT INTO RESTAURANT_ORDER
(CustomerID, EmployeeID, TableID, OrderDateTime, Status)
VALUES
(1, 1, 1, '2026-01-15 12:30:00', 'Completed'),
(2, 2, 2, '2026-02-18 13:15:00', 'Completed'),
(3, 3, 3, '2026-03-12 19:00:00', 'Completed'),
(4, 4, 4, '2026-04-20 20:15:00', 'Completed'),
(5, 5, 5, '2026-05-10 18:30:00', 'Completed'),
(6, 1, 6, '2026-06-22 12:45:00', 'Completed'),
(7, 2, 7, '2026-07-14 19:30:00', 'Completed'),
(8, 3, 8, '2026-08-09 13:00:00', 'Completed'),
(9, 4, 1, '2026-09-17 20:00:00', 'Completed'),
(10, 5, 2, '2026-10-25 18:45:00', 'Completed'),
(1, 1, 3, '2026-11-15 12:15:00', 'Completed'),
(2, 2, 4, '2026-12-10 19:15:00', 'Completed');
INSERT INTO ORDER_ITEM
(OrderID, MenuItemID, Quantity, UnitPriceAtOrder)
VALUES
(1, 1, 2, 18.50),
(1, 5, 3, 6.50),
(2, 2, 1, 24.90),
(2, 9, 2, 3.50),
(3, 3, 2, 16.50),
(3, 7, 2, 4.50),
(4, 4, 1, 17.00),
(4, 6, 3, 5.50),
(5, 2, 2, 24.90),
(5, 8, 2, 6.00),
(6, 1, 3, 18.50),
(6, 11, 2, 4.50),
(7, 3, 1, 16.50),
(7, 12, 2, 8.50),
(8, 5, 4, 6.50),
(8, 9, 3, 3.50),
(9, 2, 1, 24.90),
(9, 7, 3, 4.50),
(10, 4, 2, 17.00),
(10, 10, 2, 9.50),
(11, 1, 2, 18.50),
(11, 6, 2, 5.50),
(12, 3, 2, 16.50),
(12, 8, 2, 6.00);
INSERT INTO PAYMENT
(OrderID, PaymentDateTime, Amount, PaymentMethod)
VALUES
(1, '2026-01-15 13:00:00', 56.50, 'Card'),
(2, '2026-02-18 13:40:00', 31.90, 'Cash'),
(3, '2026-03-12 19:30:00', 42.00, 'Card'),
(4, '2026-04-20 20:45:00', 33.50, 'Card'),
(5, '2026-05-10 19:00:00', 61.80, 'Cash'),
(6, '2026-06-22 13:15:00', 64.50, 'Card'),
(7, '2026-07-14 20:00:00', 33.50, 'Card'),
(8, '2026-08-09 13:30:00', 36.50, 'Cash'),
(9, '2026-09-17 20:30:00', 38.40, 'Card'),
(10, '2026-10-25 19:15:00', 53.00, 'Card'),
(11, '2026-11-15 12:45:00', 48.00, 'Cash'),
(12, '2026-12-10 19:45:00', 45.00, 'Card');
SELECT
    o.OrderID,
    SUM(oi.Quantity * oi.UnitPriceAtOrder) AS OrderTotal,
    p.Amount AS PaymentAmount,
    CASE
        WHEN SUM(oi.Quantity * oi.UnitPriceAtOrder) = p.Amount
        THEN 'Correct'
        ELSE 'Check'
    END AS Validation
FROM RESTAURANT_ORDER o
JOIN ORDER_ITEM oi ON o.OrderID = oi.OrderID
JOIN PAYMENT p ON o.OrderID = p.OrderID
GROUP BY o.OrderID, p.Amount
ORDER BY o.OrderID;

USE restaurant_management;

-- PART 2 - QUESTION 4: LARGE DATA SET (STORED PROCEDURE)

DROP PROCEDURE IF EXISTS GenerateRestaurantData2026;

DELIMITER //

CREATE PROCEDURE GenerateRestaurantData2026()
BEGIN
    DECLARE v_i INT DEFAULT 1;
    DECLARE v_order_datetime DATETIME;
    DECLARE v_customer_id INT;
    DECLARE v_employee_id INT;
    DECLARE v_table_id INT;
    DECLARE v_menu_item_id1 INT;
    DECLARE v_menu_item_id2 INT;
    DECLARE v_quantity1 INT;
    DECLARE v_quantity2 INT;
    DECLARE v_price1 DECIMAL(10,2);
    DECLARE v_price2 DECIMAL(10,2);
    DECLARE v_new_order_id INT;
    DECLARE v_total DECIMAL(10,2);

    WHILE v_i <= 488 DO

        SET v_order_datetime =
            DATE_ADD('2026-01-01 10:00:00',
            INTERVAL MOD(v_i * 37, 365) DAY);

        SET v_customer_id = MOD(v_i - 1, 10) + 1;
        SET v_employee_id = MOD(v_i - 1, 5) + 1;
        SET v_table_id = MOD(v_i - 1, 8) + 1;

        SET v_menu_item_id1 = MOD(v_i - 1, 12) + 1;
        SET v_menu_item_id2 = MOD(v_i + 4, 12) + 1;

        SET v_quantity1 = MOD(v_i, 3) + 1;
        SET v_quantity2 = MOD(v_i + 1, 3) + 1;

        SELECT Price
        INTO v_price1
        FROM MENU_ITEM
        WHERE MenuItemID = v_menu_item_id1;

        SELECT Price
        INTO v_price2
        FROM MENU_ITEM
        WHERE MenuItemID = v_menu_item_id2;

        SET v_total =
            (v_quantity1 * v_price1) +
            (v_quantity2 * v_price2);

        INSERT INTO RESTAURANT_ORDER
        (CustomerID, EmployeeID, TableID, OrderDateTime, Status)
        VALUES
        (v_customer_id, v_employee_id, v_table_id,
         v_order_datetime, 'Completed');

        SET v_new_order_id = LAST_INSERT_ID();

        INSERT INTO ORDER_ITEM
        (OrderID, MenuItemID, Quantity, UnitPriceAtOrder)
        VALUES
        (v_new_order_id, v_menu_item_id1,
         v_quantity1, v_price1),
        (v_new_order_id, v_menu_item_id2,
         v_quantity2, v_price2);

        INSERT INTO PAYMENT
        (OrderID, PaymentDateTime, Amount, PaymentMethod)
        VALUES
        (v_new_order_id,
         DATE_ADD(v_order_datetime, INTERVAL 30 MINUTE),
         v_total,
         CASE
             WHEN MOD(v_i, 2) = 0 THEN 'Card'
             ELSE 'Cash'
         END);

        SET v_i = v_i + 1;

    END WHILE;
END //

DELIMITER ;
SHOW PROCEDURE STATUS
WHERE Db = 'restaurant_management'
AND Name = 'GenerateRestaurantData2026';
CALL GenerateRestaurantData2026();
SELECT 'CUSTOMER' AS TableName, COUNT(*) AS Total FROM CUSTOMER
UNION ALL
SELECT 'EMPLOYEE', COUNT(*) FROM EMPLOYEE
UNION ALL
SELECT 'DINING_TABLE', COUNT(*) FROM DINING_TABLE
UNION ALL
SELECT 'MENU_ITEM', COUNT(*) FROM MENU_ITEM
UNION ALL
SELECT 'RESTAURANT_ORDER', COUNT(*) FROM RESTAURANT_ORDER
UNION ALL
SELECT 'ORDER_ITEM', COUNT(*) FROM ORDER_ITEM
UNION ALL
SELECT 'PAYMENT', COUNT(*) FROM PAYMENT;
SELECT
    MONTH(OrderDateTime) AS OrderMonth,
    COUNT(*) AS TotalOrders
FROM RESTAURANT_ORDER
WHERE OrderDateTime >= '2026-01-01'
  AND OrderDateTime < '2027-01-01'
GROUP BY MONTH(OrderDateTime)
ORDER BY MONTH(OrderDateTime);
SELECT
    COUNT(*) AS TotalOrders,
    MIN(OrderDateTime) AS FirstOrder,
    MAX(OrderDateTime) AS LastOrder,
    SUM(
        CASE
            WHEN OrderDateTime < '2026-01-01'
              OR OrderDateTime >= '2027-01-01'
            THEN 1
            ELSE 0
        END
    ) AS OrdersOutside2026
FROM RESTAURANT_ORDER;
SELECT
    COUNT(*) AS TotalPayments,
    SUM(
        CASE
            WHEN p.Amount = order_totals.OrderTotal
            THEN 1
            ELSE 0
        END
    ) AS CorrectPayments,
    SUM(
        CASE
            WHEN p.Amount <> order_totals.OrderTotal
            THEN 1
            ELSE 0
        END
    ) AS IncorrectPayments
FROM PAYMENT p
JOIN (
    SELECT
        OrderID,
        SUM(Quantity * UnitPriceAtOrder) AS OrderTotal
    FROM ORDER_ITEM
    GROUP BY OrderID
) AS order_totals
ON p.OrderID = order_totals.OrderID;

-- PART 3 - QUESTION 1: UPDATE A COLUMN

UPDATE MENU_ITEM
SET Availability = FALSE
WHERE MenuItemID = 12;

-- Verify the update

SELECT MenuItemID, ItemName, Availability
FROM MENU_ITEM
WHERE MenuItemID = 12;


-- PART 3 - QUESTION 2: DELETE A COLUMN

ALTER TABLE MENU_ITEM
DROP COLUMN Description;

-- Verify the table structure

DESCRIBE MENU_ITEM;

-- PART 3 - QUESTION 3A: TOTAL TRANSACTIONS

SELECT COUNT(*) AS TotalTransactions
FROM RESTAURANT_ORDER;

-- PART 3 - QUESTION 3B: MOST SOLD MENU ITEM

SELECT
    m.MenuItemID,
    m.ItemName,
    SUM(oi.Quantity) AS TotalSold
FROM MENU_ITEM m
JOIN ORDER_ITEM oi
    ON m.MenuItemID = oi.MenuItemID
GROUP BY m.MenuItemID, m.ItemName
ORDER BY TotalSold DESC
LIMIT 1;

-- PART 3 - QUESTION 4: GROUP BY AND ORDER BY

SELECT
    e.EmployeeID,
    e.FirstName,
    e.LastName,
    COUNT(o.OrderID) AS TotalOrders
FROM EMPLOYEE e
JOIN RESTAURANT_ORDER o
    ON e.EmployeeID = o.EmployeeID
GROUP BY
    e.EmployeeID,
    e.FirstName,
    e.LastName
ORDER BY TotalOrders DESC;


-- PART 3 - QUESTION 5: PATTERN MATCHING WITH LIKE

SELECT
    CustomerID,
    FirstName,
    LastName,
    Email
FROM CUSTOMER
WHERE FirstName LIKE 'A%';

-- PART 3 - QUESTION 6: JOIN THREE TABLES

SELECT
    o.OrderID,
    o.OrderDateTime,
    c.FirstName AS CustomerFirstName,
    c.LastName AS CustomerLastName,
    e.FirstName AS EmployeeFirstName,
    e.LastName AS EmployeeLastName
FROM RESTAURANT_ORDER o
JOIN CUSTOMER c
    ON o.CustomerID = c.CustomerID
JOIN EMPLOYEE e
    ON o.EmployeeID = e.EmployeeID
ORDER BY o.OrderDateTime
LIMIT 10;

-- PART 3 - QUESTION 7: CREATE VIEW

CREATE VIEW vw_top_7_selling_items AS
SELECT
    m.MenuItemID,
    m.ItemName,
    SUM(oi.Quantity) AS TotalSold
FROM MENU_ITEM m
JOIN ORDER_ITEM oi
    ON m.MenuItemID = oi.MenuItemID
GROUP BY
    m.MenuItemID,
    m.ItemName
ORDER BY TotalSold DESC
LIMIT 7;

-- Display the 7 most sold menu items

SELECT *
FROM vw_top_7_selling_items
ORDER BY TotalSold DESC;

-- PART 3 - QUESTION 8A: TOTAL TRANSACTIONS BY MONTH

SELECT
    MONTH(OrderDateTime) AS OrderMonth,
    COUNT(*) AS TotalTransactions
FROM RESTAURANT_ORDER
WHERE OrderDateTime >= '2026-01-01'
  AND OrderDateTime < '2027-01-01'
GROUP BY MONTH(OrderDateTime)
ORDER BY MONTH(OrderDateTime);

-- PART 3 - QUESTION 8B: CUSTOMER PURCHASE VALUE PER MONTH

SELECT
    MONTH(o.OrderDateTime) AS OrderMonth,
    c.CustomerID,
    c.FirstName,
    c.LastName,
    SUM(p.Amount) AS TotalSpent
FROM CUSTOMER c
JOIN RESTAURANT_ORDER o
    ON c.CustomerID = o.CustomerID
JOIN PAYMENT p
    ON o.OrderID = p.OrderID
WHERE o.OrderDateTime >= '2026-01-01'
  AND o.OrderDateTime < '2027-01-01'
GROUP BY
    MONTH(o.OrderDateTime),
    c.CustomerID,
    c.FirstName,
    c.LastName
ORDER BY
    MONTH(o.OrderDateTime),
    TotalSpent DESC;

-- PART 3 - QUESTION 8C: PRODUCTS SOLD PER MONTH

SELECT
    MONTH(o.OrderDateTime) AS OrderMonth,
    m.MenuItemID,
    m.ItemName,
    SUM(oi.Quantity) AS TotalSold
FROM RESTAURANT_ORDER o
JOIN ORDER_ITEM oi
    ON o.OrderID = oi.OrderID
JOIN MENU_ITEM m
    ON oi.MenuItemID = m.MenuItemID
WHERE o.OrderDateTime >= '2026-01-01'
  AND o.OrderDateTime < '2027-01-01'
GROUP BY
    MONTH(o.OrderDateTime),
    m.MenuItemID,
    m.ItemName
ORDER BY
    MONTH(o.OrderDateTime),
    TotalSold DESC;

-- Check triggers
SHOW TRIGGERS
FROM restaurant_management;
