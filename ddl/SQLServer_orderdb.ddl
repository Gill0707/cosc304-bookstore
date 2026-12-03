IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'orders')
BEGIN
  CREATE DATABASE orders;
END;
go

USE orders;
go

DROP TABLE IF EXISTS review;
DROP TABLE IF EXISTS shipment;
DROP TABLE IF EXISTS productinventory;
DROP TABLE IF EXISTS warehouse;
DROP TABLE IF EXISTS orderproduct;
DROP TABLE IF EXISTS incart;
DROP TABLE IF EXISTS product;
DROP TABLE IF EXISTS category;
DROP TABLE IF EXISTS ordersummary;
DROP TABLE IF EXISTS paymentmethod;
DROP TABLE IF EXISTS customer;
go

CREATE TABLE customer (
    customerId          INT IDENTITY,
    firstName           VARCHAR(40),
    lastName            VARCHAR(40),
    email               VARCHAR(50),
    phonenum            VARCHAR(20),
    address             VARCHAR(50),
    city                VARCHAR(40),
    state               VARCHAR(20),
    postalCode          VARCHAR(20),
    country             VARCHAR(40),
    userid              VARCHAR(20),
    password            VARCHAR(30),
    emailVerified       BIT DEFAULT 0,
    verificationToken   VARCHAR(64),
    resetToken          VARCHAR(64),
    resetTokenExpiry    DATETIME,
    PRIMARY KEY (customerId)
);

CREATE TABLE paymentmethod (
    paymentMethodId     INT IDENTITY,
    paymentType         VARCHAR(20),
    paymentNumber       VARCHAR(30),
    paymentExpiryDate   DATE,
    customerId          INT,
    PRIMARY KEY (paymentMethodId),
    FOREIGN KEY (customerId) REFERENCES customer(customerid)
        ON UPDATE CASCADE ON DELETE CASCADE 
);

CREATE TABLE ordersummary (
    orderId             INT IDENTITY,
    orderDate           DATETIME,
    totalAmount         DECIMAL(10,2),
    shiptoAddress       VARCHAR(50),
    shiptoCity          VARCHAR(40),
    shiptoState         VARCHAR(20),
    shiptoPostalCode    VARCHAR(20),
    shiptoCountry       VARCHAR(40),
    customerId          INT,
    PRIMARY KEY (orderId),
    FOREIGN KEY (customerId) REFERENCES customer(customerid)
        ON UPDATE CASCADE ON DELETE CASCADE 
);

CREATE TABLE category (
    categoryId          INT IDENTITY,
    categoryName        VARCHAR(50),    
    PRIMARY KEY (categoryId)
);

CREATE TABLE product (
    productId           INT IDENTITY,
    productName         VARCHAR(40),
    productPrice        DECIMAL(10,2),
    productImageURL     VARCHAR(100),
    productImage        VARBINARY(MAX),
    productDesc         VARCHAR(1000),
    categoryId          INT,
    PRIMARY KEY (productId),
    FOREIGN KEY (categoryId) REFERENCES category(categoryId)
);

CREATE TABLE orderproduct (
    orderId             INT,
    productId           INT,
    quantity            INT,
    price               DECIMAL(10,2),  
    PRIMARY KEY (orderId, productId),
    FOREIGN KEY (orderId) REFERENCES ordersummary(orderId)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    FOREIGN KEY (productId) REFERENCES product(productId)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE incart (
    orderId             INT,
    productId           INT,
    quantity            INT,
    price               DECIMAL(10,2),  
    PRIMARY KEY (orderId, productId),
    FOREIGN KEY (orderId) REFERENCES ordersummary(orderId)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    FOREIGN KEY (productId) REFERENCES product(productId)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE warehouse (
    warehouseId         INT IDENTITY,
    warehouseName       VARCHAR(30),    
    PRIMARY KEY (warehouseId)
);

CREATE TABLE shipment (
    shipmentId          INT IDENTITY,
    shipmentDate        DATETIME,   
    shipmentDesc        VARCHAR(100),   
    warehouseId         INT, 
    PRIMARY KEY (shipmentId),
    FOREIGN KEY (warehouseId) REFERENCES warehouse(warehouseId)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE productinventory ( 
    productId           INT,
    warehouseId         INT,
    quantity            INT,
    price               DECIMAL(10,2),  
    PRIMARY KEY (productId, warehouseId),   
    FOREIGN KEY (productId) REFERENCES product(productId)
        ON UPDATE CASCADE ON DELETE NO ACTION,
    FOREIGN KEY (warehouseId) REFERENCES warehouse(warehouseId)
        ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE review (
    reviewId            INT IDENTITY,
    reviewRating        INT,
    reviewDate          DATETIME,   
    customerId          INT,
    productId           INT,
    reviewComment       VARCHAR(1000),          
    PRIMARY KEY (reviewId),
    FOREIGN KEY (customerId) REFERENCES customer(customerId)
        ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (productId) REFERENCES product(productId)
        ON UPDATE CASCADE ON DELETE CASCADE
);

INSERT INTO category(categoryName) VALUES ('Fiction');
INSERT INTO category(categoryName) VALUES ('Non-Fiction');
INSERT INTO category(categoryName) VALUES ('Science Fiction');
INSERT INTO category(categoryName) VALUES ('Mystery & Thriller');
INSERT INTO category(categoryName) VALUES ('Romance');
INSERT INTO category(categoryName) VALUES ('Biography');
INSERT INTO category(categoryName) VALUES ('Children');
INSERT INTO category(categoryName) VALUES ('Self-Help');

INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('The Midnight Library', 1, 'A novel about the choices that go into a life well lived', 16.99);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Project Hail Mary', 3, 'A lone astronaut must save the earth from disaster', 18.50);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Atomic Habits', 8, 'Tiny changes, remarkable results', 15.75);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('The Silent Patient', 4, 'A woman''s act of violence against her husband', 14.99);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Educated', 6, 'A memoir of a young woman who leaves her survivalist family', 17.25);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Where the Crawdads Sing', 1, 'A mystery and coming-of-age story set in the marshes', 16.50);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Dune', 3, 'The classic science fiction epic of politics and ecology', 19.99);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Becoming', 6, 'Michelle Obama''s memoir', 18.00);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('The Seven Husbands of Evelyn Hugo', 5, 'A reclusive Hollywood icon tells her story', 15.99);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Sapiens', 2, 'A brief history of humankind', 20.50);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('The Alchemist', 1, 'A magical story about following your dreams', 12.99);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('1984', 1, 'George Orwell''s dystopian classic', 11.50);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('To Kill a Mockingbird', 1, 'Harper Lee''s timeless novel of justice', 13.75);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('The Subtle Art of Not Giving a F*ck', 8, 'A counterintuitive approach to living a good life', 16.25);
INSERT product(productName, categoryId, productDesc, productPrice) VALUES ('Harry Potter and the Sorcerer''s Stone', 7, 'The first adventure of the boy wizard', 14.50);

INSERT INTO warehouse(warehouseName) VALUES ('Main warehouse');
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (1, 1, 5, 18);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (2, 1, 10, 19);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (3, 1, 3, 10);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (4, 1, 2, 22);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (5, 1, 6, 21.35);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (6, 1, 3, 25);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (7, 1, 1, 30);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (8, 1, 0, 40);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (9, 1, 2, 97);
INSERT INTO productInventory(productId, warehouseId, quantity, price) VALUES (10, 1, 3, 31);

INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password) VALUES ('Arnold', 'Anderson', 'a.anderson@gmail.com', '204-111-2222', '103 AnyWhere Street', 'Winnipeg', 'MB', 'R3X 45T', 'Canada', 'arnold' , '304Arnold!');
INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password) VALUES ('Bobby', 'Brown', 'bobby.brown@hotmail.ca', '572-342-8911', '222 Bush Avenue', 'Boston', 'MA', '22222', 'United States', 'bobby' , '304Bobby!');
INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password) VALUES ('Candace', 'Cole', 'cole@charity.org', '333-444-5555', '333 Central Crescent', 'Chicago', 'IL', '33333', 'United States', 'candace' , '304Candace!');
INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password) VALUES ('Darren', 'Doe', 'oe@doe.com', '250-807-2222', '444 Dover Lane', 'Kelowna', 'BC', 'V1V 2X9', 'Canada', 'darren' , '304Darren!');
INSERT INTO customer (firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password) VALUES ('Elizabeth', 'Elliott', 'engel@uiowa.edu', '555-666-7777', '555 Everwood Street', 'Iowa City', 'IA', '52241', 'United States', 'beth' , '304Beth!');

-- Order 1 can be shipped as have enough inventory
DECLARE @orderId int
INSERT INTO ordersummary (customerId, orderDate, totalAmount) VALUES (1, '2026-10-15 10:25:55', 50.23)
SELECT @orderId = @@IDENTITY
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 1, 1, 16.99)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 3, 1, 15.75)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 5, 1, 17.25);

INSERT INTO ordersummary (customerId, orderDate, totalAmount) VALUES (2, '2026-10-16 18:00:00', 78.75)
SELECT @orderId = @@IDENTITY
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 3, 5, 15.75);

INSERT INTO ordersummary (customerId, orderDate, totalAmount) VALUES (3, '2026-10-15 03:30:22', 66.49)
SELECT @orderId = @@IDENTITY
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 6, 2, 16.50)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 7, 1, 19.99)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 9, 1, 15.99);

INSERT INTO ordersummary (customerId, orderDate, totalAmount) VALUES (5, '2026-10-15 10:25:55', 45.24)
SELECT @orderId = @@IDENTITY
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 11, 1, 12.99)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 12, 1, 11.50)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 13, 1, 13.75)
INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (@orderId, 15, 1, 14.50);


-- Real book covers
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9780525559474-L.jpg' WHERE productId = 1;  -- The Midnight Library
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9780593135204-L.jpg' WHERE productId = 2;  -- Project Hail Mary
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9780735211292-L.jpg' WHERE productId = 3;  -- Atomic Habits
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9781250301697-L.jpg' WHERE productId = 4;  -- The Silent Patient
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9780399590504-L.jpg' WHERE productId = 5;  -- Educated
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9780735219090-L.jpg' WHERE productId = 6;  -- Where the Crawdads Sing
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9780441172719-L.jpg' WHERE productId = 7;  -- Dune
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9781524763138-L.jpg' WHERE productId = 8;  -- Becoming
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9781501139239-L.jpg' WHERE productId = 9;  -- The Seven Husbands of Evelyn Hugo
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9780062316097-L.jpg' WHERE productId = 10; -- Sapiens
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9780062315007-L.jpg' WHERE productId = 11; -- The Alchemist
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9780451524935-L.jpg' WHERE productId = 12; -- 1984
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9780061120084-L.jpg' WHERE productId = 13; -- To Kill a Mockingbird
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9780062457714-L.jpg' WHERE productId = 14; -- The Subtle Art of Not Giving a F*ck
UPDATE product SET productImageURL = 'https://covers.openlibrary.org/b/isbn/9780590353427-L.jpg' WHERE productId = 15; -- Harry Potter and the Sorcerer's Stone