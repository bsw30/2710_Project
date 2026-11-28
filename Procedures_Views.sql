USE tiny_time;

DROP PROCEDURE IF EXISTS sp_assert_can_sell;
DROP PROCEDURE IF EXISTS sp_register_customer;
DROP PROCEDURE IF EXISTS sp_add_to_cart;
DROP PROCEDURE IF EXISTS sp_set_cart_quantity;
DROP PROCEDURE IF EXISTS sp_checkout;
DROP PROCEDURE IF EXISTS sp_receive_shipment;

DROP TRIGGER IF EXISTS trg_home_kind_bi;
DROP TRIGGER IF EXISTS trg_home_kind_bu;
DROP TRIGGER IF EXISTS trg_business_kind_bi;
DROP TRIGGER IF EXISTS trg_business_kind_bu;
DROP TRIGGER IF EXISTS trg_customer_kind_bu;
DROP TRIGGER IF EXISTS trg_cartitem_stock_bi;
DROP TRIGGER IF EXISTS trg_cartitem_stock_bu;
DROP TRIGGER IF EXISTS trg_orderitem_stock_bi;
DROP TRIGGER IF EXISTS trg_orderitem_stock_ai;
DROP TRIGGER IF EXISTS trg_orderitem_lock_bu;
DROP TRIGGER IF EXISTS trg_orderitem_lock_bd;
DROP TRIGGER IF EXISTS trg_product_retire_au;

DELIMITER $$

CREATE PROCEDURE sp_assert_can_sell(IN p_productId INT, IN p_quantity INT)
BEGIN
    DECLARE v_name   VARCHAR(100);
    DECLARE v_stock  INT;
    DECLARE v_active BOOLEAN;
    DECLARE v_msg    VARCHAR(255);
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_name = NULL;

    SELECT name, stock, active INTO v_name, v_stock, v_active
      FROM Product
     WHERE productId = p_productId;

    IF v_name IS NULL THEN
        SET v_msg = CONCAT('Product ', IFNULL(p_productId, 'NULL'), ' does not exist.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    ELSEIF NOT v_active THEN
        SET v_msg = LEFT(CONCAT(v_name, ' is no longer sold.'), 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    ELSEIF p_quantity > v_stock THEN
        SET v_msg = LEFT(CONCAT('Only ', v_stock, ' ', v_name, ' left in stock.'), 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;
END$$

CREATE PROCEDURE sp_register_customer(
    IN  p_name             VARCHAR(100),
    IN  p_street           VARCHAR(100),
    IN  p_city             VARCHAR(50),
    IN  p_state            VARCHAR(10),
    IN  p_zip              VARCHAR(10),
    IN  p_kind             VARCHAR(10),
    IN  p_maritalStatus    VARCHAR(20),
    IN  p_gender           VARCHAR(20),
    IN  p_age              INT,
    IN  p_income           DECIMAL(12,2),
    IN  p_businessCategory VARCHAR(50),
    IN  p_grossIncome      DECIMAL(15,2),
    OUT p_customerId       INT)
BEGIN
    DECLARE v_kind VARCHAR(10);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_customerId = NULL;
    SET v_kind = LOWER(TRIM(p_kind));

    IF v_kind IS NULL OR v_kind NOT IN ('home', 'business') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer kind must be home or business.';
    ELSEIF v_kind = 'home' AND (p_maritalStatus IS NULL OR p_gender IS NULL
                                OR p_age IS NULL OR p_income IS NULL) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Home customers need marital status, gender, age, and income.';
    ELSEIF v_kind = 'business' AND (p_businessCategory IS NULL OR TRIM(p_businessCategory) = ''
                                    OR p_grossIncome IS NULL) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Business customers need a business category and gross annual income.';
    END IF;

    START TRANSACTION;

    INSERT INTO Customer (name, street, city, state, zip, kind)
    VALUES (TRIM(p_name), TRIM(p_street), TRIM(p_city), UPPER(TRIM(p_state)), TRIM(p_zip), v_kind);

    SET p_customerId = LAST_INSERT_ID();

    IF v_kind = 'home' THEN
        INSERT INTO Home (customerId, maritalStatus, gender, age, income)
        VALUES (p_customerId, LOWER(TRIM(p_maritalStatus)), LOWER(TRIM(p_gender)), p_age, p_income);
    ELSE
        INSERT INTO Business (customerId, businessCategory, grossIncome)
        VALUES (p_customerId, TRIM(p_businessCategory), p_grossIncome);
    END IF;

    INSERT INTO Cart (customerId) VALUES (p_customerId);

    COMMIT;
END$$

CREATE PROCEDURE sp_add_to_cart(IN p_customerId INT, IN p_productId INT, IN p_quantity INT)
BEGIN
    DECLARE v_cartId INT;
    DECLARE v_msg    VARCHAR(255);
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_cartId = NULL;

    IF p_quantity IS NULL OR p_quantity < 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantity must be at least 1.';
    END IF;

    SELECT cartId INTO v_cartId FROM Cart WHERE customerId = p_customerId;

    IF v_cartId IS NULL THEN
        SET v_msg = CONCAT('No customer with ID ', IFNULL(p_customerId, 'NULL'), '.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- The CartItem triggers check stock and catalog status.
    IF EXISTS (SELECT 1 FROM CartItem WHERE cartId = v_cartId AND productId = p_productId) THEN
        UPDATE CartItem
           SET quantity = quantity + p_quantity
         WHERE cartId = v_cartId AND productId = p_productId;
    ELSE
        INSERT INTO CartItem (cartId, productId, quantity)
        VALUES (v_cartId, p_productId, p_quantity);
    END IF;
END$$

CREATE PROCEDURE sp_set_cart_quantity(IN p_customerId INT, IN p_productId INT, IN p_quantity INT)
BEGIN
    DECLARE v_cartId INT;
    DECLARE v_msg    VARCHAR(255);
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_cartId = NULL;

    IF p_quantity IS NULL OR p_quantity < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantity cannot be negative.';
    END IF;

    SELECT cartId INTO v_cartId FROM Cart WHERE customerId = p_customerId;

    IF v_cartId IS NULL THEN
        SET v_msg = CONCAT('No customer with ID ', IFNULL(p_customerId, 'NULL'), '.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM CartItem WHERE cartId = v_cartId AND productId = p_productId) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'That product is not in the cart.';
    END IF;

    IF p_quantity = 0 THEN
        DELETE FROM CartItem WHERE cartId = v_cartId AND productId = p_productId;
    ELSE
        UPDATE CartItem
           SET quantity = p_quantity
         WHERE cartId = v_cartId AND productId = p_productId;
    END IF;
END$$

CREATE PROCEDURE sp_checkout(
    IN  p_customerId    INT,
    IN  p_salespersonId INT,
    IN  p_paymentMethod VARCHAR(20),
    OUT p_orderId       INT)
BEGIN
    DECLARE v_kind    VARCHAR(10);
    DECLARE v_method  VARCHAR(20);
    DECLARE v_cartId  INT;
    DECLARE v_lines   INT DEFAULT 0;
    DECLARE v_short   INT DEFAULT 0;
    DECLARE v_retired INT DEFAULT 0;
    DECLARE v_total   DECIMAL(10,2);
    DECLARE v_msg     VARCHAR(2000);
    DECLARE v_pid     INT;
    DECLARE v_qty     INT;
    DECLARE v_price   DECIMAL(8,2);
    DECLARE v_cost    DECIMAL(8,2);
    DECLARE v_done    BOOLEAN DEFAULT FALSE;

    DECLARE cur_lines CURSOR FOR
        SELECT ci.productId, ci.quantity, p.price, p.cost
          FROM CartItem ci
          JOIN Product  p ON p.productId = ci.productId
         WHERE ci.cartId = v_cartId;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET p_orderId = NULL;
    SET v_method = LOWER(TRIM(p_paymentMethod));

    SELECT kind INTO v_kind FROM Customer WHERE customerId = p_customerId;
    IF v_kind IS NULL THEN
        SET v_msg = CONCAT('No customer with ID ', IFNULL(p_customerId, 'NULL'), '.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM Salesperson WHERE salespersonId = p_salespersonId) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Please choose a valid salesperson.';
    END IF;

    IF v_method = 'invoice' AND v_kind <> 'business' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only business customers can pay by invoice.';
    END IF;

    START TRANSACTION;

    SELECT cartId INTO v_cartId FROM Cart WHERE customerId = p_customerId FOR UPDATE;

    SELECT COUNT(*),
           COALESCE(SUM(ci.quantity > p.stock), 0),
           COALESCE(SUM(p.active = FALSE), 0)
      INTO v_lines, v_short, v_retired
      FROM CartItem ci
      JOIN Product  p ON p.productId = ci.productId
     WHERE ci.cartId = v_cartId
       FOR UPDATE;

    IF v_lines = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'The cart is empty.';
    END IF;

    IF v_retired > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Your cart has a product that is no longer sold. Please remove it.';
    END IF;

    IF v_short > 0 THEN
        SELECT GROUP_CONCAT(CONCAT(p.name, ' (', p.stock, ' left)') ORDER BY p.name SEPARATOR ', ')
          INTO v_msg
          FROM CartItem ci
          JOIN Product  p ON p.productId = ci.productId
         WHERE ci.cartId = v_cartId
           AND ci.quantity > p.stock;
        SET v_msg = LEFT(CONCAT('Not enough stock: ', v_msg), 128);
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    INSERT INTO Orders (orderDate, customerId, salespersonId)
    VALUES (CURRENT_DATE, p_customerId, p_salespersonId);

    SET p_orderId = LAST_INSERT_ID();

    SET v_done = FALSE;
    OPEN cur_lines;
    copy_lines: LOOP
        FETCH cur_lines INTO v_pid, v_qty, v_price, v_cost;
        IF v_done THEN
            LEAVE copy_lines;
        END IF;
        INSERT INTO OrderItem (quantity, unitPrice, unitCost, orderId, productId)
        VALUES (v_qty, v_price, v_cost, p_orderId, v_pid);
    END LOOP;
    CLOSE cur_lines;

    SELECT SUM(quantity * unitPrice) INTO v_total
      FROM OrderItem
     WHERE orderId = p_orderId;

    INSERT INTO Payment (orderId, amount, method, status)
    VALUES (p_orderId, v_total, v_method, IF(v_method = 'invoice', 'pending', 'paid'));

    DELETE FROM CartItem WHERE cartId = v_cartId;

    COMMIT;
END$$

CREATE PROCEDURE sp_receive_shipment(IN p_productId INT, IN p_quantity INT)
BEGIN
    DECLARE v_msg VARCHAR(255);

    IF p_quantity IS NULL OR p_quantity < 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Shipment quantity must be at least 1.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM Product WHERE productId = p_productId) THEN
        SET v_msg = CONCAT('No product with ID ', IFNULL(p_productId, 'NULL'), '.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    UPDATE Product SET stock = stock + p_quantity WHERE productId = p_productId;
END$$

CREATE TRIGGER trg_home_kind_bi BEFORE INSERT ON Home
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Customer WHERE customerId = NEW.customerId AND kind = 'home') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Home details can only be added to a home customer.';
    END IF;
END$$

CREATE TRIGGER trg_home_kind_bu BEFORE UPDATE ON Home
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Customer WHERE customerId = NEW.customerId AND kind = 'home') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Home details can only belong to a home customer.';
    END IF;
END$$

CREATE TRIGGER trg_business_kind_bi BEFORE INSERT ON Business
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Customer WHERE customerId = NEW.customerId AND kind = 'business') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Business details can only be added to a business customer.';
    END IF;
END$$

CREATE TRIGGER trg_business_kind_bu BEFORE UPDATE ON Business
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Customer WHERE customerId = NEW.customerId AND kind = 'business') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Business details can only belong to a business customer.';
    END IF;
END$$

CREATE TRIGGER trg_customer_kind_bu BEFORE UPDATE ON Customer
FOR EACH ROW
BEGIN
    IF NEW.kind <> OLD.kind
       AND (EXISTS (SELECT 1 FROM Home     WHERE customerId = OLD.customerId)
         OR EXISTS (SELECT 1 FROM Business WHERE customerId = OLD.customerId)) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A customer''s kind (home/business) cannot be changed after registration.';
    END IF;
END$$

CREATE TRIGGER trg_cartitem_stock_bi BEFORE INSERT ON CartItem
FOR EACH ROW
BEGIN
    CALL sp_assert_can_sell(NEW.productId, NEW.quantity);
END$$

CREATE TRIGGER trg_cartitem_stock_bu BEFORE UPDATE ON CartItem
FOR EACH ROW
BEGIN
    IF NEW.quantity > OLD.quantity OR NEW.productId <> OLD.productId THEN
        CALL sp_assert_can_sell(NEW.productId, NEW.quantity);
    END IF;
END$$

CREATE TRIGGER trg_orderitem_stock_bi BEFORE INSERT ON OrderItem
FOR EACH ROW
BEGIN
    CALL sp_assert_can_sell(NEW.productId, NEW.quantity);
END$$

CREATE TRIGGER trg_orderitem_stock_ai AFTER INSERT ON OrderItem
FOR EACH ROW
BEGIN
    UPDATE Product
       SET stock = stock - NEW.quantity
     WHERE productId = NEW.productId;
END$$

CREATE TRIGGER trg_orderitem_lock_bu BEFORE UPDATE ON OrderItem
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order lines are a permanent record and cannot be changed.';
END$$

CREATE TRIGGER trg_orderitem_lock_bd BEFORE DELETE ON OrderItem
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order lines are a permanent record and cannot be deleted.';
END$$

CREATE TRIGGER trg_product_retire_au AFTER UPDATE ON Product
FOR EACH ROW
BEGIN
    IF OLD.active = TRUE AND NEW.active = FALSE THEN
        DELETE FROM CartItem WHERE productId = NEW.productId;
    END IF;
END$$

DELIMITER ;

CREATE OR REPLACE VIEW v_order_totals AS
SELECT o.orderId,
       o.orderDate,
       o.customerId,
       o.salespersonId,
       SUM(oi.quantity)                AS itemCount,
       SUM(oi.quantity * oi.unitPrice) AS orderTotal
  FROM Orders o
  JOIN OrderItem oi ON oi.orderId = o.orderId
 GROUP BY o.orderId, o.orderDate, o.customerId, o.salespersonId;

CREATE OR REPLACE VIEW v_transaction_detail AS
SELECT o.orderId,
       o.orderDate,
       c.customerId,
       c.name                                AS customerName,
       c.kind                                AS customerKind,
       c.city                                AS customerCity,
       c.state                               AS customerState,
       sp.salespersonId,
       sp.name                               AS salespersonName,
       st.storeId,
       r.regionId,
       r.regionName,
       p.productId,
       p.name                                AS productName,
       p.category,
       oi.quantity,
       oi.unitPrice,
       oi.quantity * oi.unitPrice            AS lineRevenue,
       oi.quantity * (oi.unitPrice - oi.unitCost) AS lineProfit
  FROM Orders      o
  JOIN Customer    c  ON c.customerId     = o.customerId
  JOIN Salesperson sp ON sp.salespersonId = o.salespersonId
  JOIN Store       st ON st.storeId       = sp.storeId
  JOIN Region      r  ON r.regionId       = st.regionId
  JOIN OrderItem   oi ON oi.orderId       = o.orderId
  JOIN Product     p  ON p.productId      = oi.productId;

CREATE OR REPLACE VIEW v_product_sales AS
SELECT p.productId,
       p.name                                             AS productName,
       p.category,
       p.active,
       COALESCE(SUM(oi.quantity), 0)                      AS unitsSold,
       COALESCE(SUM(oi.quantity * oi.unitPrice), 0)       AS revenue,
       COALESCE(SUM(oi.quantity * (oi.unitPrice - oi.unitCost)), 0) AS profit
  FROM Product p
  LEFT JOIN OrderItem oi ON oi.productId = p.productId
 GROUP BY p.productId, p.name, p.category, p.active;

CREATE OR REPLACE VIEW v_category_sales AS
SELECT category,
       COUNT(*)       AS products,
       SUM(unitsSold) AS unitsSold,
       SUM(revenue)   AS revenue,
       SUM(profit)    AS profit,
       RANK() OVER (ORDER BY SUM(revenue) DESC) AS revenueRank
  FROM v_product_sales
 GROUP BY category;

CREATE OR REPLACE VIEW v_region_sales AS
SELECT r.regionId,
       r.regionName,
       m.name                                       AS regionManager,
       COUNT(DISTINCT st.storeId)                   AS stores,
       COUNT(DISTINCT o.orderId)                    AS orders,
       COALESCE(SUM(oi.quantity), 0)                AS unitsSold,
       COALESCE(SUM(oi.quantity * oi.unitPrice), 0) AS revenue,
       RANK() OVER (ORDER BY COALESCE(SUM(oi.quantity * oi.unitPrice), 0) DESC) AS revenueRank
  FROM Region r
  LEFT JOIN Salesperson m  ON m.salespersonId  = r.managerId
  LEFT JOIN Store       st ON st.regionId      = r.regionId
  LEFT JOIN Salesperson sp ON sp.storeId       = st.storeId
  LEFT JOIN Orders      o  ON o.salespersonId  = sp.salespersonId
  LEFT JOIN OrderItem   oi ON oi.orderId       = o.orderId
 GROUP BY r.regionId, r.regionName, m.name;

CREATE OR REPLACE VIEW v_business_product_purchases AS
SELECT p.productId,
       p.name                          AS productName,
       c.customerId,
       c.name                          AS businessName,
       b.businessCategory,
       COUNT(DISTINCT o.orderId)       AS orders,
       SUM(oi.quantity)                AS unitsBought,
       SUM(oi.quantity * oi.unitPrice) AS amountSpent,
       RANK() OVER (PARTITION BY p.productId ORDER BY SUM(oi.quantity) DESC) AS rankForProduct
  FROM Business  b
  JOIN Customer  c  ON c.customerId = b.customerId
  JOIN Orders    o  ON o.customerId = c.customerId
  JOIN OrderItem oi ON oi.orderId   = o.orderId
  JOIN Product   p  ON p.productId  = oi.productId
 GROUP BY p.productId, p.name, c.customerId, c.name, b.businessCategory;

CREATE OR REPLACE VIEW v_store_summary AS
SELECT st.storeId,
       st.street,
       st.city,
       st.state,
       st.zip,
       r.regionName,
       m.name                  AS managerName,
       COUNT(sp.salespersonId) AS numSalespersons
  FROM Store st
  JOIN Region           r  ON r.regionId       = st.regionId
  LEFT JOIN Salesperson m  ON m.salespersonId  = st.managerId
  LEFT JOIN Salesperson sp ON sp.storeId       = st.storeId
 GROUP BY st.storeId, st.street, st.city, st.state, st.zip, r.regionName, m.name;