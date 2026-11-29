USE tiny_time;

INSERT INTO Region (regionId, regionName, managerId) VALUES
(1, 'Northeast', NULL),
(2, 'Midwest',   NULL),
(3, 'South',     NULL);

INSERT INTO Store (storeId, street, city, state, zip, managerId, regionId) VALUES
(1, '600 Grant St',         'Pittsburgh',   'PA', '15219', NULL, 1),
(2, '1500 Market St',       'Philadelphia', 'PA', '19102', NULL, 1),
(3, '200 Public Sq',        'Cleveland',    'OH', '44114', NULL, 2),
(4, '50 N High St',         'Columbus',     'OH', '43215', NULL, 2),
(5, '100 Peachtree St NW',  'Atlanta',      'GA', '30303', NULL, 3);

INSERT INTO Salesperson (salespersonId, name, street, city, state, zip, email, jobTitle, salary, storeId) VALUES
( 1, 'Brianna Williams', '22 Murray Ave',      'Pittsburgh',   'PA', '15217', 'bwilliams@tinytime.co', 'Regional Manager', 86000.00, 1),
( 2, 'Sarah Martino',    '1810 Penn Ave',      'Pittsburgh',   'PA', '15222', 'smartino@tinytime.co',    'Store Manager',    64000.00, 1),
( 3, 'Kelly Bench',  '415 S Craig St',     'Pittsburgh',   'PA', '15213', 'kbench@tinytime.co',  'Sales Associate',  39500.00, 1),
( 4, 'Anna Fitzgibbon','2100 Spruce St',     'Philadelphia', 'PA', '19103', 'afitzgibbon@tinytime.co','Store Manager',    65500.00, 2),
( 5, 'Tyler Regrut',    '930 N 2nd St',       'Philadelphia', 'PA', '19123', 'tregrut@tinytime.co',    'Sales Associate',  38000.00, 2),
( 6, 'Courtney Sheridan',   '3200 Lorain Ave',    'Cleveland',    'OH', '44113', 'csheridan@tinytime.co',   'Regional Manager', 84000.00, 3),
( 7, 'Joy Gimei',    '1400 W 25th St',     'Cleveland',    'OH', '44113', 'jgimei@tinytime.co',    'Store Manager',    61000.00, 3),
( 8, 'Lionel Deans',   '75 E Gay St',        'Columbus',     'OH', '43215', 'ldeans@tinytime.co',   'Store Manager',    62000.00, 4),
( 9, 'Yenok Admassu',  '880 Glenwood Ave SE','Atlanta',      'GA', '30316', 'yadmassu@tinytime.co',  'Regional Manager', 88000.00, 5),
(10, 'Ty Allen',    '455 Edgewood Ave SE','Atlanta',      'GA', '30312', 'tallen@tinytime.co',    'Store Manager',    63000.00, 5),
(11, 'Laiba Awan',    '1020 Piedmont Ave NE','Atlanta',     'GA', '30309', 'lawan@tinytime.co',    'Sales Associate',  41000.00, 5);

UPDATE Region SET managerId = 1 WHERE regionId = 1;
UPDATE Region SET managerId = 6 WHERE regionId = 2;
UPDATE Region SET managerId = 9 WHERE regionId = 3;

UPDATE Store SET managerId =  2 WHERE storeId = 1;
UPDATE Store SET managerId =  4 WHERE storeId = 2;
UPDATE Store SET managerId =  7 WHERE storeId = 3;
UPDATE Store SET managerId =  8 WHERE storeId = 4;
UPDATE Store SET managerId = 10 WHERE storeId = 5;

INSERT INTO Administrator (adminId, username, email, passwordHash, accessLevel) VALUES
(1, 'tinyadmin',   'admin@tinytime.co', '$2b$12$AhGP8ss/ER9q6pX.wG7Ok.ekwRQa27cXdkkF/8epkcgS/K4A6Lg6e', 'owner'),
(2, 'stockkeeper', 'stock@tinytime.co', '$2b$12$Pfq9j7ljMNakCoW8lYlJieP2yh/R0Phc8K3AkPZF8LPWZi8zcSKLG', 'staff');
-- UPDATE THIS WITH FINAL STOCK

INSERT INTO Product (productId, name, category, description, price, cost, stock, imageUrl, adminId) VALUES
( 1, 'Tyrannosaurus rex', 'Carnivore',  'The tiny tyrant with a big roar. Hand-painted 2-inch figure.',          6.00, 2.40, 40, 'images/tyran_01.jpg',                 1),  -- ends at 40
( 2, 'Triceratops',       'Herbivore', 'Three horns, one big heart. A sturdy shelf guardian.',                 7.00, 2.80, 35, 'images/tric_01.jpg',                     1),  -- ends at 35
( 3, 'Stegosaurus',       'Herbivore', 'Plates up, tail spikes ready. Gentle, but not a pushover.',            6.00, 2.30,  30, 'images/steg_01.jpg',                     1),  -- ends at 30
( 4, 'Velociraptor',      'Carnivore',  'Small, speedy, and always plotting something.',                        5.00, 1.90,  28, 'images/veloc_01.jpg',                 1),  -- ends at 28
( 5, 'Spinosaurus',       'Carnivore',  'Sail-backed river hunter with a flair for drama.',                     7.00, 2.90,  22, 'images/spino_01.jpg',                 2),  -- ends at 22
( 6, 'Brachiosaurus',     'Herbivore', 'The tallest little legend. Reaches the top shelf with ease.',          8.00, 3.40,  18, 'images/brachio_01.jpg',                 2),  -- ends at 18
( 7, 'Ankylosaurus',      'Herbivore', 'Armored from nose to club tail. Excellent desk bodyguard.',            6.00, 2.50,  25, 'images/ankylo_01.jpg',                 2),  -- ends at 25
( 8, 'Allosaurus',        'Carnivore',  'The Jurassic original apex Carnivore, now pocket-sized.',               6.00, 2.60,  20, 'images/allo_01.jpg',                 2),  -- ends at 20
( 9, 'Pteranodon',        'Flyer',     'Wings wide, crest high. Hangs out above the herd.',                    5.00, 1.80,  30, 'images/pteran_01.jpg',                 1),  -- ends at 30
(10, 'Quetzalcoatlus',    'Flyer',     'As tall as a giraffe in real life. Delightfully tiny here.',           7.00, 3.10,  4, 'images/quetz_01.jpg',                 1),  -- ends at 4  (low stock)
(11, 'Mosasaurus',        'Swimmer',   'Ruler of the ancient seas, now ruler of the bathtub.',                 8.00, 3.50,  9, 'images/mosas_01.jpg',                 2),  -- ends at 9  (low stock)
(12, 'Plesiosaurus',      'Swimmer',   'Long neck, four flippers, endless curiosity.',                         6.00, 2.40,  16, 'images/plesi_01.jpg',                 2),  -- ends at 16
(13, 'Dilophosaurus',     'Carnivore',  'Frilled and fabulous. Retired from the catalog in November.',          5.00, 2.00,  6, 'images/diloph_01.jpg',                 1);  -- ends at 6, then retired


INSERT INTO Customer (customerId, name, street, city, state, zip, kind) VALUES
( 1, 'Melinda Wedde',               '412 Forbes Ave',        'Pittsburgh',   'PA', '15213', 'home'),
( 2, 'Matt Bissert',                 '88 Walnut St',          'Philadelphia', 'PA', '19106', 'home'),
( 3, 'Lauren Carrier',                '1520 Euclid Ave',       'Cleveland',    'OH', '44115', 'home'),
( 4, 'Shivangi Tiwari',              '300 Peachtree St NE',   'Atlanta',      'GA', '30308', 'home'),
( 5, 'Jordan Rivera',                '17 Liberty Ave',        'Pittsburgh',   'PA', '15222', 'home'),
( 6, 'Katie Kim',                  '640 Market St',         'Philadelphia', 'PA', '19106', 'home'),
( 7, 'Samuel Onofrey',              '220 E 9th St',          'Cleveland',    'OH', '44114', 'home'),
( 8, 'PNC Financial Services',       '300 Fifth St',         'Pittsburgh',   'PA', '15222', 'business'),
( 9, 'University of Pittsburgh',   '4200 Fifth Ave',        'Pittsburgh',   'PA', '15260', 'business'),
(10, 'Goldman Saches',      '3550 Peachtree Rd. NE, Suite 1000','Atlanta',     'GA', '30326', 'business'),
(11, 'Cleveland Municipal Court',     '1200 Ontario Street',      'Cleveland',    'OH', '44113', 'business'),
(12, 'Motion House Fitness',     '1622 W Passyunk Ave',         'Philadelphia', 'PA', '19145', 'business');

INSERT INTO Home (customerId, maritalStatus, gender, age, income) VALUES
(1, 'single',   'female',     24,  38000.00),
(2, 'married',  'male',       41,  92000.00),
(3, 'married',  'female',     35,  76000.00),
(4, 'single',   'non-binary', 29,  54000.00),
(5, 'divorced', 'male',       52,  68000.00),
(6, 'married',   'female',     19,  15000.00),
(7, 'widowed',  'male',       67,  45000.00);

INSERT INTO Business (customerId, businessCategory, grossIncome) VALUES
( 8, 'Bank',        850000.00),
( 9, 'University', 2400000.00),
(10, 'Bank',   1200000.00),
(11, 'Judicial',        430000.00),
(12, 'Fitness',    610000.00);

INSERT INTO Cart (cartId, customerId) VALUES
(1, 1), (2, 2), (3, 3), (4, 4), (5, 5), (6, 6),
(7, 7), (8, 8), (9, 9), (10, 10), (11, 11), (12, 12);

INSERT INTO Orders (orderId, orderDate, customerId, salespersonId) VALUES
( 1, '2026-09-02',  1,  2),
( 2, '2026-09-05',  8,  3),
( 3, '2026-09-08',  2,  4),
( 4, '2026-09-12', 10, 10),
( 5, '2026-09-15',  3,  7),
( 6, '2026-09-19',  9,  1),
( 7, '2026-09-23',  4, 11),
( 8, '2026-09-27', 11,  6),
( 9, '2026-09-30', 12,  5),
(10, '2026-10-03',  5,  2),
(11, '2026-10-06',  8,  2),
(12, '2026-10-09',  6,  5),
(13, '2026-10-12',  7,  7),
(14, '2026-10-15', 10,  9),
(15, '2026-10-18',  1,  3),
(16, '2026-10-21',  9,  1),
(17, '2026-10-24',  3,  8),
(18, '2026-10-27', 11,  8),
(19, '2026-10-30',  2,  4),
(20, '2026-11-02', 12,  4),
(21, '2026-11-05',  4, 10),
(22, '2026-11-08',  8,  3),
(23, '2026-11-11',  5,  1),
(24, '2026-11-14', 10, 11),
(25, '2026-11-17',  7,  6),
(26, '2026-11-19',  9,  2),
(27, '2026-11-21',  6,  4),
(28, '2026-11-23', 11,  7),
(29, '2026-11-24',  1,  2),
(30, '2026-11-25',  3,  6);

INSERT INTO OrderItem (orderId, productId, quantity, unitPrice, unitCost) VALUES
( 1,  1,  2, 5.50, 2.20),
( 1,  2,  1, 7.00, 2.80),
( 2,  1, 20, 5.50, 2.20),
( 2,  2, 15, 7.00, 2.80),
( 2,  4, 12, 5.00, 1.90),
( 3,  3,  1, 6.00, 2.30),
( 3,  9,  2, 5.00, 1.80),
( 4,  9, 25, 5.00, 1.80),
( 4, 10, 10, 7.00, 3.10),
( 4,  4, 18, 5.00, 1.90),
( 5,  6,  1, 8.00, 3.40),
( 5,  7,  1, 6.00, 2.50),
( 6,  2, 12, 7.00, 2.80),
( 6,  3, 12, 6.00, 2.30),
( 6,  6, 10, 8.00, 3.40),
( 6, 11,  8, 8.00, 3.50),
( 7,  5,  2, 7.00, 2.90),
( 7,  1,  1, 5.50, 2.20),
( 8,  7, 15, 6.00, 2.50),
( 8,  3, 10, 6.00, 2.30),
( 9,  1, 15, 5.50, 2.20),
( 9,  8, 10, 6.00, 2.60),
( 9, 13, 10, 5.00, 2.00),
(10,  8,  1, 6.00, 2.60),
(10, 13,  1, 5.00, 2.00),
(11,  5, 10, 7.00, 2.90),
(11,  9, 10, 5.00, 1.80),
(11, 12,  8, 6.00, 2.40),
(12,  2,  1, 7.00, 2.80),
(13, 11,  1, 8.00, 3.50),
(13, 12,  1, 6.00, 2.40),
(14,  1, 24, 6.00, 2.40),
(14,  5, 12, 7.00, 2.90),
(14, 13,  8, 5.00, 2.00),
(15, 10,  1, 7.00, 3.10),
(15,  9,  1, 5.00, 1.80),
(16, 10,  6, 7.00, 3.10),
(16, 11, 10, 8.00, 3.50),
(16, 12, 10, 6.00, 2.40),
(17,  1,  2, 6.00, 2.40),
(17,  4,  2, 5.00, 1.90),
(18,  2, 10, 7.00, 2.80),
(18,  6,  6, 8.00, 3.40),
(19,  1,  3, 6.00, 2.40),
(19,  5,  1, 7.00, 2.90),
(19, 11,  1, 8.00, 3.50),
(20,  4, 12, 5.00, 1.90),
(20,  9, 12, 5.00, 1.80),
(20,  8,  6, 6.00, 2.60),
(21,  6,  1, 8.00, 3.40),
(21,  3,  2, 6.00, 2.30),
(22,  1, 18, 6.00, 2.40),
(22,  2, 12, 7.00, 2.80),
(22,  7, 10, 6.00, 2.50),
(23, 11,  2, 8.00, 3.50),
(24,  2, 15, 7.00, 2.80),
(24, 12, 10, 6.00, 2.40),
(24, 10,  5, 7.00, 3.10),
(25,  3,  1, 6.00, 2.30),
(25,  7,  1, 6.00, 2.50),
(25,  1,  1, 6.00, 2.40),
(26,  1, 12, 6.00, 2.40),
(26,  4, 10, 5.00, 1.90),
(26, 10,  8, 7.00, 3.10),
(27,  9,  2, 5.00, 1.80),
(27, 12,  1, 6.00, 2.40),
(28,  1, 10, 6.00, 2.40),
(28,  9,  8, 5.00, 1.80),
(29,  5,  1, 7.00, 2.90),
(29,  6,  1, 8.00, 3.40),
(30, 10,  1, 7.00, 3.10),
(30,  2,  2, 7.00, 2.80);

INSERT INTO Payment (orderId, amount, method, status, paymentDate)
SELECT o.orderId,
       SUM(oi.quantity * oi.unitPrice),
       CASE WHEN c.kind = 'business' THEN 'invoice'
            WHEN o.orderId % 2 = 0   THEN 'paypal'
            ELSE 'card' END,
       CASE WHEN c.kind = 'business' AND o.orderDate >= '2026-11-19' THEN 'pending'
            ELSE 'paid' END,
       TIMESTAMP(o.orderDate, '12:00:00')
  FROM Orders o
  JOIN OrderItem oi ON oi.orderId   = o.orderId
  JOIN Customer  c  ON c.customerId = o.customerId
 GROUP BY o.orderId, o.orderDate, c.kind;


UPDATE Product SET active = FALSE WHERE productId = 13;

INSERT INTO CartItem (cartId, productId, quantity) VALUES
(1, 2,  2),
(1, 9,  1),
(8, 1, 10);