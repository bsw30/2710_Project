USE tiny_time;

DROP PROCEDURE IF EXISTS qa_expect;
DROP PROCEDURE IF EXISTS qa_check;
DROP TEMPORARY TABLE IF EXISTS qa_results;

CREATE TEMPORARY TABLE qa_results (
    seq          INT AUTO_INCREMENT PRIMARY KEY,
    test         VARCHAR(8),
    description  VARCHAR(200),
    expected     VARCHAR(300),
    actual       TEXT,
    result       VARCHAR(4)
);

DELIMITER $$

CREATE PROCEDURE qa_expect(
    IN p_test        VARCHAR(8),
    IN p_description VARCHAR(200),
    IN p_errno       INT,
    IN p_fragment    VARCHAR(200),
    IN p_sql         TEXT)
BEGIN
    DECLARE v_errno INT DEFAULT 0;
    DECLARE v_msg   TEXT DEFAULT NULL;

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        DECLARE v_n     INT DEFAULT 0;
        DECLARE v_i     INT DEFAULT 1;
        DECLARE v_state CHAR(5);
        DECLARE v_no    INT;
        DECLARE v_text  TEXT;
        IF v_errno = 0 THEN
            GET STACKED DIAGNOSTICS v_n = NUMBER;
            WHILE v_i <= v_n AND v_errno = 0 DO
                GET STACKED DIAGNOSTICS CONDITION v_i
                    v_state = RETURNED_SQLSTATE, v_no = MYSQL_ERRNO, v_text = MESSAGE_TEXT;
                IF LEFT(v_state, 2) NOT IN ('00', '01', '02') THEN
                    SET v_errno = v_no, v_msg = v_text;
                END IF;
                SET v_i = v_i + 1;
            END WHILE;
            IF v_errno = 0 THEN
                SET v_errno = -1, v_msg = 'Unrecognized error';
            END IF;
        END IF;
    END;

    SET @qa_sql = p_sql;
    PREPARE qa_stmt FROM @qa_sql;
    EXECUTE qa_stmt;
    DEALLOCATE PREPARE qa_stmt;

    INSERT INTO qa_results (test, description, expected, actual, result)
    VALUES (p_test,
            p_description,
            IF(p_errno = 0, 'Succeeds',
               CONCAT('Error ', p_errno, IF(p_fragment IS NULL, '', CONCAT(': ', p_fragment)))),
            IF(v_errno = 0, 'Succeeded', CONCAT('Error ', v_errno, ': ', v_msg)),
            IF(v_errno = p_errno
               AND (p_fragment IS NULL OR LOCATE(p_fragment, IFNULL(v_msg, '')) > 0),
               'PASS', 'FAIL'));
END$$

CREATE PROCEDURE qa_check(
    IN p_test        VARCHAR(8),
    IN p_description VARCHAR(200),
    IN p_expected    VARCHAR(300),
    IN p_actual      VARCHAR(300))
BEGIN
    INSERT INTO qa_results (test, description, expected, actual, result)
    VALUES (p_test, p_description, p_expected, IFNULL(p_actual, 'NULL'),
            IF(p_expected = IFNULL(p_actual, 'NULL'), 'PASS', 'FAIL'));
END$$
DELIMITER ;

SET @q0 = (SELECT stock FROM Product WHERE productId = 10),
    @orders0 = (SELECT COUNT(*) FROM Orders),
    @melinda0 = (SELECT COUNT(*) FROM CartItem WHERE cartId = 1);
CALL qa_check('T0', 'Fresh load: Quetzalcoatlus stock / orders / lines in Melinda''s cart',
              '4 / 30 / 2', CONCAT(@q0, ' / ', @orders0, ' / ', @melinda0));

CALL qa_expect('T1', 'Price must be greater than 0', 3819, 'chk_product_price',
    'INSERT INTO Product (name, category, price, cost, stock, adminId) VALUES (''Bad Price Dino'', ''Carnivore'', -1.00, 1.00, 5, 1)');
CALL qa_expect('T2', 'Product names must be unique', 1062, 'uq_product_name',
    'INSERT INTO Product (name, category, price, cost, stock, adminId) VALUES (''Triceratops'', ''Herbivore'', 7.00, 2.80, 5, 1)');
CALL qa_expect('T3', 'Stock can''t go below 0', 3819, 'chk_product_stock',
    'UPDATE Product SET stock = -5 WHERE productId = 1');
CALL qa_expect('T4', 'Product must belong to a real administrator', 1452, 'fk_product_admin',
    'INSERT INTO Product (name, category, price, cost, stock, adminId) VALUES (''Orphan Dino'', ''Carnivore'', 5.00, 2.00, 5, 99)');
CALL qa_expect('T5', 'Shipment must be at least 1 unit', 1644, 'Shipment quantity must be at least 1',
    'CALL sp_receive_shipment(1, 0)');
CALL qa_expect('T6', 'Shipment for a product that doesn''t exist', 1644, 'No product with ID 999',
    'CALL sp_receive_shipment(999, 10)');
CALL qa_expect('T7', 'Can''t delete a product that has been sold', 1451, 'fk_orderitem_product',
    'DELETE FROM Product WHERE productId = 1');

CALL qa_expect('T8', 'ZIP code must be 5 digits', 3819, 'chk_customer_zip',
    'CALL sp_register_customer(''Zip Test'', ''1 Main St'', ''Pittsburgh'', ''PA'', ''ABCDE'', ''home'', ''single'', ''male'', 30, 40000, NULL, NULL, @id)');
CALL qa_expect('T9', 'State must be 2 capital letters', 3819, 'chk_customer_state',
    'CALL sp_register_customer(''State Test'', ''1 Main St'', ''Pittsburgh'', ''P1'', ''15213'', ''home'', ''single'', ''male'', 30, 40000, NULL, NULL, @id)');
CALL qa_expect('T10', 'Home customer needs age (and other home details)', 1644, 'Home customers need',
    'CALL sp_register_customer(''No Age'', ''1 Main St'', ''Pittsburgh'', ''PA'', ''15213'', ''home'', ''single'', ''male'', NULL, 40000, NULL, NULL, @id)');
CALL qa_expect('T11', 'Business customer needs a business category', 1644, 'Business customers need',
    'CALL sp_register_customer(''No Category LLC'', ''1 Main St'', ''Pittsburgh'', ''PA'', ''15213'', ''business'', NULL, NULL, NULL, NULL, NULL, 100000, @id)');
CALL qa_expect('T12', 'Kind must be home or business', 1644, 'Customer kind must be home or business',
    'CALL sp_register_customer(''Kind Test'', ''1 Main St'', ''Pittsburgh'', ''PA'', ''15213'', ''school'', NULL, NULL, NULL, NULL, NULL, NULL, @id)');
CALL qa_expect('T13', 'Home customers must be 18 or older', 3819, 'chk_home_age',
    'CALL sp_register_customer(''Too Young'', ''1 Main St'', ''Pittsburgh'', ''PA'', ''15213'', ''home'', ''single'', ''female'', 16, 0, NULL, NULL, @id)');
SET @tooYoung = (SELECT COUNT(*) FROM Customer WHERE name = 'Too Young');
CALL qa_check('T13b', 'Failed registration left no partial customer behind', '0', @tooYoung);
CALL qa_expect('T14', 'Business details can''t go on a home customer', 1644, 'Business details can only be added to a business customer',
    'INSERT INTO Business (customerId, businessCategory, grossIncome) VALUES (1, ''Toy Store'', 1000)');
CALL qa_expect('T15', 'Customer kind can''t be changed', 1644, 'cannot be changed after registration',
    'UPDATE Customer SET kind = ''business'' WHERE customerId = 1');
CALL qa_expect('T16', 'Can''t delete a customer who has orders', 1451, 'fk_orders_customer',
    'DELETE FROM Customer WHERE customerId = 1');

CALL qa_expect('T17', 'Can''t add more to the cart than is in stock', 1644, 'Only 4 Quetzalcoatlus left in stock',
    'CALL sp_add_to_cart(2, 10, 5)');
CALL qa_expect('T18', 'Can''t add a retired product', 1644, 'Dilophosaurus is no longer sold',
    'CALL sp_add_to_cart(2, 13, 1)');
CALL qa_expect('T19', 'Cart for a customer who doesn''t exist', 1644, 'No customer with ID 999',
    'CALL sp_add_to_cart(999, 1, 1)');
CALL qa_expect('T20', 'Cart quantity must be at least 1', 1644, 'Quantity must be at least 1',
    'CALL sp_add_to_cart(2, 1, 0)');
CALL qa_expect('T21', 'Can''t change an item that isn''t in the cart', 1644, 'That product is not in the cart',
    'CALL sp_set_cart_quantity(2, 1, 3)');

CALL qa_expect('T22', 'Can''t check out an empty cart', 1644, 'The cart is empty',
    'CALL sp_checkout(2, 4, ''card'', @orderId)');
CALL qa_expect('T23', 'Salesperson must exist', 1644, 'Please choose a valid salesperson',
    'CALL sp_checkout(1, 99, ''card'', @orderId)');
CALL qa_expect('T24', 'Only business customers can pay by invoice', 1644, 'Only business customers can pay by invoice',
    'CALL sp_checkout(1, 2, ''invoice'', @orderId)');
SET @tri0 = (SELECT stock FROM Product WHERE productId = 2),
    @ptera0 = (SELECT stock FROM Product WHERE productId = 9),
    @lastOrder0 = (SELECT MAX(orderId) FROM Orders);
CALL qa_expect('T25', 'Unknown payment method cancels the whole checkout', 3819, 'chk_payment_meth',
    'CALL sp_checkout(1, 2, ''bitcoin'', @orderId)');
SET @tri1 = (SELECT stock FROM Product WHERE productId = 2),
    @ptera1 = (SELECT stock FROM Product WHERE productId = 9),
    @lastOrder1 = (SELECT MAX(orderId) FROM Orders),
    @melindaLines = (SELECT COUNT(*) FROM CartItem WHERE cartId = 1);
CALL qa_check('T25b', 'Rollback restored stock (Triceratops / Pteranodon)', CONCAT(@tri0, ' / ', @ptera0), CONCAT(@tri1, ' / ', @ptera1));
CALL qa_check('T25c', 'Rollback left no new order (latest order ID)', CONCAT(@lastOrder0), CONCAT(@lastOrder1));
CALL qa_check('T25d', 'Rollback kept Melinda''s cart (number of lines)', '2', @melindaLines);
CALL qa_expect('T26a', 'Katie adds 3 of the last 4 Quetzalcoatlus', 0, NULL,
    'CALL sp_add_to_cart(6, 10, 3)');
CALL qa_expect('T26b', 'Samuel also adds 3 Quetzalcoatlus', 0, NULL,
    'CALL sp_add_to_cart(7, 10, 3)');
CALL qa_expect('T26c', 'Samuel checks out first', 0, NULL,
    'CALL sp_checkout(7, 7, ''card'', @orderId)');
SET @quetzLeft = (SELECT stock FROM Product WHERE productId = 10);
CALL qa_check('T26d', 'Quetzalcoatlus left after Samuel''s order', '1', @quetzLeft);
CALL qa_expect('T26e', 'Katie''s checkout is refused: not enough stock', 1644, 'Not enough stock: Quetzalcoatlus (1 left)',
    'CALL sp_checkout(6, 4, ''card'', @orderId)');

CALL qa_expect('T27', 'Order lines can''t be edited', 1644, 'Order lines are a permanent record and cannot be changed',
    'UPDATE OrderItem SET quantity = 1 WHERE orderItemId = 1');
CALL qa_expect('T28', 'Order lines can''t be deleted', 1644, 'Order lines are a permanent record and cannot be deleted',
    'DELETE FROM OrderItem WHERE orderItemId = 1');
CALL qa_expect('T29', 'Order line must belong to a real order', 1452, 'fk_orderitem_order',
    'INSERT INTO OrderItem (orderId, productId, quantity, unitPrice, unitCost) VALUES (999, 1, 1, 6.00, 2.40)');
CALL qa_expect('T30', 'Order line quantity must be at least 1', 3819, 'chk_orderitem_qty',
    'INSERT INTO OrderItem (orderId, productId, quantity, unitPrice, unitCost) VALUES (1, 3, 0, 6.00, 2.30)');
CALL qa_expect('T31', 'Order line cost can''t be negative', 3819, 'chk_orderitem_unitcost',
    'INSERT INTO OrderItem (orderId, productId, quantity, unitPrice, unitCost) VALUES (1, 3, 1, 6.00, -2.30)');

CALL qa_expect('T32', 'Salesperson emails must be unique (copies Brianna Williams)', 1062, 'uq_salesperson_email',
    'INSERT INTO Salesperson (name, street, city, state, zip, email, jobTitle, salary, storeId) VALUES (''Copy Cat'', ''1 Main St'', ''Pittsburgh'', ''PA'', ''15213'', ''bwilliams@tinytime.co'', ''Sales Associate'', 38000, 1)');
CALL qa_expect('T33', 'One person can''t manage two stores', 1062, 'uq_store_manager',
    'UPDATE Store SET managerId = 2 WHERE storeId = 2');
CALL qa_expect('T34', 'Salary must be greater than 0', 3819, 'chk_salesperson_pay',
    'UPDATE Salesperson SET salary = 0 WHERE salespersonId = 3');

SELECT SUM(result = 'PASS') AS passed,
       SUM(result = 'FAIL') AS failed,
       COUNT(*)             AS total
  FROM qa_results;

SELECT test, description, expected, actual, result
  FROM qa_results
 ORDER BY seq;

DROP PROCEDURE IF EXISTS qa_expect;
DROP PROCEDURE IF EXISTS qa_check;
