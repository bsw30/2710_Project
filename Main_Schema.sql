DROP DATABASE IF EXISTS tiny_time;
CREATE DATABASE tiny_time CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE tiny_time;

CREATE TABLE Region (
    regionId    INT          NOT NULL AUTO_INCREMENT,
    regionName  VARCHAR(50)  NOT NULL,
    managerId   INT          NULL,
    CONSTRAINT pk_region         PRIMARY KEY (regionId),
    CONSTRAINT uq_region_name    UNIQUE (regionName),
    CONSTRAINT uq_region_manager UNIQUE (managerId)
) ENGINE = InnoDB;

CREATE TABLE Store (
    storeId    INT           NOT NULL AUTO_INCREMENT,
    street     VARCHAR(100)  NOT NULL,
    city       VARCHAR(50)   NOT NULL,
    state      CHAR(2)       NOT NULL,
    zip        CHAR(5)       NOT NULL,
    managerId  INT           NULL,
    regionId   INT           NOT NULL,
    CONSTRAINT pk_store         PRIMARY KEY (storeId),
    CONSTRAINT uq_store_manager UNIQUE (managerId),
    CONSTRAINT fk_store_region  FOREIGN KEY (regionId) REFERENCES Region (regionId),
    CONSTRAINT chk_store_state  CHECK (REGEXP_LIKE(state, '^[A-Z]{2}$', 'c')),
    CONSTRAINT chk_store_zip    CHECK (REGEXP_LIKE(zip, '^[0-9]{5}$')),
    INDEX idx_store_region (regionId)
) ENGINE = InnoDB;

CREATE TABLE Salesperson (
    salespersonId  INT            NOT NULL AUTO_INCREMENT,
    name           VARCHAR(100)   NOT NULL,
    street         VARCHAR(100)   NOT NULL,
    city           VARCHAR(50)    NOT NULL,
    state          CHAR(2)        NOT NULL,
    zip            CHAR(5)        NOT NULL,
    email          VARCHAR(100)   NOT NULL,
    jobTitle       VARCHAR(50)    NOT NULL,
    salary         DECIMAL(10,2)  NOT NULL,
    storeId        INT            NOT NULL,
    CONSTRAINT pk_salesperson        PRIMARY KEY (salespersonId),
    CONSTRAINT uq_salesperson_email  UNIQUE (email),
    CONSTRAINT fk_salesperson_store  FOREIGN KEY (storeId) REFERENCES Store (storeId),
    CONSTRAINT chk_salesperson_state CHECK (REGEXP_LIKE(state, '^[A-Z]{2}$', 'c')),
    CONSTRAINT chk_salesperson_zip   CHECK (REGEXP_LIKE(zip, '^[0-9]{5}$')),
    CONSTRAINT chk_salesperson_email CHECK (email LIKE '%_@_%._%'),
    CONSTRAINT chk_salesperson_pay   CHECK (salary > 0),
    INDEX idx_salesperson_store (storeId)
) ENGINE = InnoDB;

ALTER TABLE Region
    ADD CONSTRAINT fk_region_manager FOREIGN KEY (managerId)
        REFERENCES Salesperson (salespersonId) ON DELETE SET NULL;

ALTER TABLE Store
    ADD CONSTRAINT fk_store_manager FOREIGN KEY (managerId)
        REFERENCES Salesperson (salespersonId) ON DELETE SET NULL;


CREATE TABLE Customer (
    customerId  INT           NOT NULL AUTO_INCREMENT,
    name        VARCHAR(100)  NOT NULL,
    street      VARCHAR(100)  NOT NULL,
    city        VARCHAR(50)   NOT NULL,
    state       CHAR(2)       NOT NULL,
    zip         CHAR(5)       NOT NULL,
    kind        VARCHAR(10)   NOT NULL,
    CONSTRAINT pk_customer        PRIMARY KEY (customerId),
    CONSTRAINT chk_customer_name  CHECK (CHAR_LENGTH(TRIM(name)) > 0),
    CONSTRAINT chk_customer_state CHECK (REGEXP_LIKE(state, '^[A-Z]{2}$', 'c')),
    CONSTRAINT chk_customer_zip   CHECK (REGEXP_LIKE(zip, '^[0-9]{5}$')),
    CONSTRAINT chk_customer_kind  CHECK (kind IN ('home', 'business')),
    INDEX idx_customer_kind (kind),
    INDEX idx_customer_location (state, city),
    INDEX idx_customer_name (name)
) ENGINE = InnoDB;

CREATE TABLE Home (
    customerId     INT            NOT NULL,
    maritalStatus  VARCHAR(20)    NOT NULL,
    gender         VARCHAR(20)    NOT NULL,
    age            INT            NOT NULL,
    income         DECIMAL(12,2)  NOT NULL,
    CONSTRAINT pk_home          PRIMARY KEY (customerId),
    CONSTRAINT fk_home_customer FOREIGN KEY (customerId)
        REFERENCES Customer (customerId) ON DELETE CASCADE,
    CONSTRAINT chk_home_marital CHECK (maritalStatus IN ('single', 'married', 'divorced', 'widowed', 'separated')),
    CONSTRAINT chk_home_gender  CHECK (gender IN ('female', 'male', 'non-binary', 'undisclosed')),
    CONSTRAINT chk_home_age     CHECK (age BETWEEN 18 AND 120),
    CONSTRAINT chk_home_income  CHECK (income >= 0)
) ENGINE = InnoDB;

CREATE TABLE Business (
    customerId        INT            NOT NULL,
    businessCategory  VARCHAR(50)    NOT NULL,
    grossIncome       DECIMAL(15,2)  NOT NULL,
    CONSTRAINT pk_business          PRIMARY KEY (customerId),
    CONSTRAINT fk_business_customer FOREIGN KEY (customerId)
        REFERENCES Customer (customerId) ON DELETE CASCADE,
    CONSTRAINT chk_business_income  CHECK (grossIncome >= 0),
    INDEX idx_business_category (businessCategory)
) ENGINE = InnoDB;

CREATE TABLE Administrator (
    adminId       INT           NOT NULL AUTO_INCREMENT,
    username      VARCHAR(50)   NOT NULL,
    email         VARCHAR(100)  NOT NULL,
    passwordHash  VARCHAR(255)  NOT NULL,   -- bcrypt hash, never plain text
    accessLevel   VARCHAR(20)   NOT NULL DEFAULT 'staff',
    CONSTRAINT pk_administrator     PRIMARY KEY (adminId),
    CONSTRAINT uq_admin_username    UNIQUE (username),
    CONSTRAINT uq_admin_email       UNIQUE (email),
    CONSTRAINT chk_admin_email      CHECK (email LIKE '%_@_%._%'),
    CONSTRAINT chk_admin_access     CHECK (accessLevel IN ('owner', 'manager', 'staff'))
) ENGINE = InnoDB;

CREATE TABLE Product (
    productId    INT           NOT NULL AUTO_INCREMENT,
    name         VARCHAR(100)  NOT NULL,
    category     VARCHAR(50)   NOT NULL,
    description  VARCHAR(500)  NULL,
    price        DECIMAL(8,2)  NOT NULL,
    cost         DECIMAL(8,2)  NOT NULL,
    stock        INT           NOT NULL DEFAULT 0,
    imageUrl     VARCHAR(255)  NULL,
    active       BOOLEAN       NOT NULL DEFAULT TRUE,
    adminId      INT           NOT NULL,
    CONSTRAINT pk_product        PRIMARY KEY (productId),
    CONSTRAINT uq_product_name   UNIQUE (name),
    CONSTRAINT fk_product_admin  FOREIGN KEY (adminId) REFERENCES Administrator (adminId),
    CONSTRAINT chk_product_name  CHECK (CHAR_LENGTH(TRIM(name)) > 0),
    CONSTRAINT chk_product_price CHECK (price > 0),
    CONSTRAINT chk_product_cost  CHECK (cost >= 0),
    CONSTRAINT chk_product_stock CHECK (stock >= 0),
    INDEX idx_product_browse (active, category, price),
    INDEX idx_product_price  (active, price),
    INDEX idx_product_admin  (adminId)
) ENGINE = InnoDB;

CREATE TABLE Cart (
    cartId      INT  NOT NULL AUTO_INCREMENT,
    customerId  INT  NOT NULL,
    CONSTRAINT pk_cart          PRIMARY KEY (cartId),
    CONSTRAINT uq_cart_customer UNIQUE (customerId),
    CONSTRAINT fk_cart_customer FOREIGN KEY (customerId)
        REFERENCES Customer (customerId) ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE CartItem (
    cartId     INT  NOT NULL,
    productId  INT  NOT NULL,
    quantity   INT  NOT NULL,
    CONSTRAINT pk_cartitem         PRIMARY KEY (cartId, productId),
    CONSTRAINT fk_cartitem_cart    FOREIGN KEY (cartId)
        REFERENCES Cart (cartId) ON DELETE CASCADE,
    CONSTRAINT fk_cartitem_product FOREIGN KEY (productId)
        REFERENCES Product (productId) ON DELETE CASCADE,
    CONSTRAINT chk_cartitem_qty    CHECK (quantity > 0),
    INDEX idx_cartitem_product (productId)
) ENGINE = InnoDB;

CREATE TABLE Orders (
    orderId        INT   NOT NULL AUTO_INCREMENT,
    orderDate      DATE  NOT NULL DEFAULT (CURRENT_DATE),
    customerId     INT   NOT NULL,
    salespersonId  INT   NOT NULL,
    CONSTRAINT pk_orders             PRIMARY KEY (orderId),
    CONSTRAINT fk_orders_customer    FOREIGN KEY (customerId)    REFERENCES Customer (customerId),
    CONSTRAINT fk_orders_salesperson FOREIGN KEY (salespersonId) REFERENCES Salesperson (salespersonId),
    INDEX idx_orders_customer_date (customerId, orderDate),
    INDEX idx_orders_salesperson   (salespersonId),
    INDEX idx_orders_date          (orderDate)
) ENGINE = InnoDB;

CREATE TABLE OrderItem (
    orderItemId  INT           NOT NULL AUTO_INCREMENT,
    quantity     INT           NOT NULL,
    unitPrice    DECIMAL(8,2)  NOT NULL,
    unitCost     DECIMAL(8,2)  NOT NULL,
    orderId      INT           NOT NULL,
    productId    INT           NOT NULL,
    CONSTRAINT pk_orderitem            PRIMARY KEY (orderItemId),
    CONSTRAINT uq_orderitem_line       UNIQUE (orderId, productId),
    CONSTRAINT fk_orderitem_order      FOREIGN KEY (orderId)   REFERENCES Orders (orderId),
    CONSTRAINT fk_orderitem_product    FOREIGN KEY (productId) REFERENCES Product (productId),
    CONSTRAINT chk_orderitem_qty       CHECK (quantity > 0),
    CONSTRAINT chk_orderitem_unitprice CHECK (unitPrice > 0),
    CONSTRAINT chk_orderitem_unitcost  CHECK (unitCost >= 0),
    INDEX idx_orderitem_product (productId)
) ENGINE = InnoDB;

CREATE TABLE Payment (
    paymentId    INT            NOT NULL AUTO_INCREMENT,
    orderId      INT            NOT NULL,
    amount       DECIMAL(10,2)  NOT NULL,
    method       VARCHAR(20)    NOT NULL,
    status       VARCHAR(20)    NOT NULL DEFAULT 'paid',
    paymentDate  DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_payment        PRIMARY KEY (paymentId),
    CONSTRAINT uq_payment_order  UNIQUE (orderId),
    CONSTRAINT fk_payment_order  FOREIGN KEY (orderId) REFERENCES Orders (orderId),
    CONSTRAINT chk_payment_amt   CHECK (amount > 0),
    CONSTRAINT chk_payment_meth  CHECK (method IN ('card', 'paypal', 'invoice')),
    CONSTRAINT chk_payment_stat  CHECK (status IN ('pending', 'paid', 'refunded')),
    INDEX idx_payment_status (status)
) ENGINE = InnoDB;
