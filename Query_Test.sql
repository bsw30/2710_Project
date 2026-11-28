SELECT productName, category, unitsSold, revenue, profit
  FROM v_product_sales
 ORDER BY revenue DESC, productName;

SELECT revenueRank, category, products, unitsSold, revenue, profit
  FROM v_category_sales
 ORDER BY revenueRank;

SELECT revenueRank, regionName, regionManager, stores, orders, unitsSold, revenue
  FROM v_region_sales
 ORDER BY revenueRank;

SET @productId = 1;
SELECT rankForProduct, businessName, businessCategory, orders, unitsBought, amountSpent
  FROM v_business_product_purchases
 WHERE productId = @productId
 ORDER BY rankForProduct, businessName;

SELECT productName, businessName, businessCategory, unitsBought, amountSpent
  FROM v_business_product_purchases
 WHERE rankForProduct = 1
 ORDER BY unitsBought DESC, productName;

SELECT DATE_FORMAT(orderDate, '%Y-%m') AS month,
       COUNT(DISTINCT orderId)         AS orders,
       SUM(quantity)                   AS unitsSold,
       SUM(lineRevenue)                AS revenue,
       SUM(lineProfit)                 AS profit
  FROM v_transaction_detail
 GROUP BY month
 ORDER BY month;

SELECT RANK() OVER (ORDER BY COALESCE(SUM(oi.quantity * oi.unitPrice), 0) DESC) AS salesRank,
       sp.name, sp.jobTitle,
       CONCAT(st.city, ', ', st.state)              AS store,
       r.regionName,
       COUNT(DISTINCT o.orderId)                    AS orders,
       COALESCE(SUM(oi.quantity * oi.unitPrice), 0) AS revenue
  FROM Salesperson sp
  JOIN Store  st ON st.storeId = sp.storeId
  JOIN Region r  ON r.regionId = st.regionId
  LEFT JOIN Orders    o  ON o.salespersonId = sp.salespersonId
  LEFT JOIN OrderItem oi ON oi.orderId      = o.orderId
 GROUP BY sp.salespersonId, sp.name, sp.jobTitle, st.city, st.state, r.regionName
 ORDER BY salesRank, sp.name;

SELECT customerKind,
       COUNT(DISTINCT customerId)                           AS buyingCustomers,
       COUNT(DISTINCT orderId)                              AS orders,
       SUM(quantity)                                        AS unitsSold,
       SUM(lineRevenue)                                     AS revenue,
       ROUND(SUM(lineRevenue) / COUNT(DISTINCT orderId), 2) AS avgOrderValue
  FROM v_transaction_detail
 GROUP BY customerKind;

WITH regionProduct AS (
    SELECT regionName, productName,
           SUM(quantity) AS unitsSold,
           ROW_NUMBER() OVER (PARTITION BY regionName
                              ORDER BY SUM(quantity) DESC, productName) AS rn
      FROM v_transaction_detail
     GROUP BY regionName, productName
)
SELECT regionName, productName, unitsSold
  FROM regionProduct
 WHERE rn = 1
 ORDER BY regionName;

SELECT CASE WHEN h.age < 25 THEN '18-24'
            WHEN h.age < 35 THEN '25-34'
            WHEN h.age < 50 THEN '35-49'
            ELSE '50+' END             AS ageGroup,
       COUNT(DISTINCT h.customerId)    AS customers,
       COUNT(DISTINCT t.orderId)       AS orders,
       COALESCE(SUM(t.lineRevenue), 0) AS revenue
  FROM Home h
  LEFT JOIN v_transaction_detail t ON t.customerId = h.customerId
 GROUP BY ageGroup
 ORDER BY MIN(h.age);

SET @q = 'rex', @category = '', @maxPrice = NULL, @sort = 'name';
SELECT productId, name, category, description, price, imageUrl,
       stock,
       stock > 0 AS inStock
  FROM Product
 WHERE active = TRUE
   AND (@q = ''        OR name LIKE CONCAT('%', @q, '%') OR description LIKE CONCAT('%', @q, '%'))
   AND (@category = '' OR category = @category)
   AND (@maxPrice IS NULL OR price <= @maxPrice)
 ORDER BY
       CASE WHEN @sort = 'price_asc'  THEN price END ASC,
       CASE WHEN @sort = 'price_desc' THEN price END DESC,
       name ASC;

SELECT category,
       COUNT(*)   AS dinos,
       MIN(price) AS fromPrice,
       MAX(price) AS toPrice
  FROM Product
 WHERE active = TRUE
 GROUP BY category
 ORDER BY category;

SELECT ps.productId, ps.productName, ps.category, p.price, ps.unitsSold
  FROM v_product_sales ps
  JOIN Product p ON p.productId = ps.productId
 WHERE p.active = TRUE AND p.stock > 0
 ORDER BY ps.unitsSold DESC
 LIMIT 3;

SET @productId = 2;
SELECT productId, name, category, description, price, imageUrl, stock
  FROM Product
 WHERE productId = @productId AND active = TRUE;

SET @customerId = 8;
SELECT c.customerId, c.name, c.street, c.city, c.state, c.zip, c.kind,
       h.maritalStatus, h.gender, h.age, h.income,
       b.businessCategory, b.grossIncome
  FROM Customer c
  LEFT JOIN Home     h ON h.customerId = c.customerId
  LEFT JOIN Business b ON b.customerId = c.customerId
 WHERE c.customerId = @customerId;

SELECT ot.orderId, ot.orderDate, ot.itemCount, ot.orderTotal,
       sp.name    AS salesperson,
       pay.method AS paymentMethod,
       pay.status AS paymentStatus
  FROM v_order_totals ot
  JOIN Salesperson  sp  ON sp.salespersonId = ot.salespersonId
  LEFT JOIN Payment pay ON pay.orderId      = ot.orderId
 WHERE ot.customerId = @customerId
 ORDER BY ot.orderDate DESC, ot.orderId DESC;

SELECT orderId, orderDate, productName, category, quantity, unitPrice, lineRevenue AS lineTotal
  FROM v_transaction_detail
 WHERE customerId = @customerId
 ORDER BY orderDate DESC, orderId DESC, productName;

SET @customerId = 1;
SELECT p.productId, p.name, p.category, p.imageUrl, p.price,
       ci.quantity,
       ci.quantity * p.price AS lineTotal,
       p.stock               AS inStock
  FROM Cart c
  JOIN CartItem ci ON ci.cartId   = c.cartId
  JOIN Product  p  ON p.productId = ci.productId
 WHERE c.customerId = @customerId
 ORDER BY p.name;

SELECT COALESCE(SUM(ci.quantity), 0)           AS items,
       COALESCE(SUM(ci.quantity * p.price), 0) AS cartTotal
  FROM Cart c
  JOIN CartItem ci ON ci.cartId   = c.cartId
  JOIN Product  p  ON p.productId = ci.productId
 WHERE c.customerId = @customerId;

SELECT sp.salespersonId,
       sp.name,
       sp.jobTitle,
       CONCAT(st.city, ', ', st.state) AS store,
       r.regionName
  FROM Salesperson sp
  JOIN Store  st ON st.storeId = sp.storeId
  JOIN Region r  ON r.regionId = st.regionId
 ORDER BY r.regionName, st.city, sp.name;

SET @username = 'tinyadmin';
SELECT adminId, username, passwordHash, accessLevel
  FROM Administrator
 WHERE username = @username;

SELECT productId, name, category, price, cost, stock, active
  FROM Product
 ORDER BY active DESC, productId;

SELECT DISTINCT category FROM Product ORDER BY category;

SET @lowStock = 10;
SELECT productId, name, category, stock
  FROM Product
 WHERE active = TRUE AND stock < @lowStock
 ORDER BY stock;

SELECT ot.orderId, ot.orderDate,
       c.name  AS customer, c.kind,
       sp.name AS salesperson,
       ot.itemCount, ot.orderTotal,
       pay.method, pay.status
  FROM v_order_totals ot
  JOIN Customer     c   ON c.customerId     = ot.customerId
  JOIN Salesperson  sp  ON sp.salespersonId = ot.salespersonId
  LEFT JOIN Payment pay ON pay.orderId      = ot.orderId
 ORDER BY ot.orderDate DESC, ot.orderId DESC
 LIMIT 25;

SELECT * FROM v_store_summary ORDER BY regionName, city;

CALL sp_register_customer('Lena Brooks', '55 Smallman St', 'Pittsburgh', 'PA', '15222', 'home',
                          'married', 'female', 33, 71000,
                          NULL, NULL, @newCustomerId);
SELECT @newCustomerId AS newHomeCustomerId;

CALL sp_register_customer('Dino Depot Hobby Shop', '900 Carson St', 'Pittsburgh', 'PA', '15203', 'business',
                          NULL, NULL, NULL, NULL,
                          'Hobby Store', 520000, @newCustomerId);
SELECT @newCustomerId AS newBusinessCustomerId;

SET @customerId = 1;
CALL sp_add_to_cart(@customerId, 4, 2);
CALL sp_set_cart_quantity(@customerId, 4, 1);
CALL sp_add_to_cart(@customerId, 3, 1);
CALL sp_set_cart_quantity(@customerId, 3, 0);
CALL sp_checkout(@customerId, 2, 'card', @orderId);

SELECT t.orderId, t.orderDate, t.customerName, t.salespersonName,
       t.productName, t.quantity, t.unitPrice, t.lineRevenue AS lineTotal,
       pay.amount AS orderTotal, pay.method, pay.status
  FROM v_transaction_detail t
  JOIN Payment pay ON pay.orderId = t.orderId
 WHERE t.orderId = @orderId
 ORDER BY t.productName;

CALL sp_receive_shipment(10, 24);

SET @productId = 10;
UPDATE Product
   SET price = 7.50, cost = 3.30, description = 'As taller as a giraffe in real life. Delightfully tiny here.'
 WHERE productId = @productId;

SELECT p.name, p.cost AS currentCost,
       oi.unitCost AS costWhenSold, SUM(oi.quantity) AS units
  FROM Product p
  JOIN OrderItem oi ON oi.productId = p.productId
 WHERE p.productId = @productId
 GROUP BY p.name, p.cost, oi.unitCost;

UPDATE Product SET active = FALSE WHERE productId = @productId;
UPDATE Product SET active = TRUE  WHERE productId = @productId;

SET @orderId = 26;
UPDATE Payment SET status = 'paid', paymentDate = NOW()
 WHERE orderId = @orderId AND method = 'invoice' AND status = 'pending';

SET @adminId = 1;
INSERT INTO Product (name, category, description, price, cost, stock, imageUrl, adminId)
SELECT 'Parasaurolophus', 'Herbivore', 'Trumpet-crested and always humming.', 6.00, 2.40, 40, NULL, @adminId
  FROM DUAL
 WHERE NOT EXISTS (SELECT 1 FROM Product WHERE name = 'Parasaurolophus');
SELECT productId, name, stock FROM Product WHERE name = 'Parasaurolophus';
