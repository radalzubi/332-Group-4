-- Synthetic teaching database for the two public PHP handlers. Load into an empty MySQL 8 database.
-- No original course records or procedures are required. Dates move with the database clock.
CREATE TABLE Location (
    LocationID INT PRIMARY KEY,
    City VARCHAR(80) NOT NULL,
    CountryName VARCHAR(80) NOT NULL,
    ContinentName VARCHAR(80) NOT NULL
);
CREATE TABLE Company (
    CompanyID INT AUTO_INCREMENT PRIMARY KEY,
    CompanyName VARCHAR(120) NOT NULL UNIQUE,
    LocationID INT NOT NULL,
    TierLevel INT NOT NULL CHECK (TierLevel BETWEEN 1 AND 3),
    Type VARCHAR(30) NOT NULL,
    FOREIGN KEY (LocationID) REFERENCES Location(LocationID)
);
CREATE TABLE Manufacturer (
    CompanyID INT PRIMARY KEY, FactoryCapacity INT NOT NULL,
    FOREIGN KEY (CompanyID) REFERENCES Company(CompanyID)
);
CREATE TABLE Distributor (
    CompanyID INT PRIMARY KEY, UniqueRoutes INT,
    FOREIGN KEY (CompanyID) REFERENCES Company(CompanyID)
);
CREATE TABLE Retailer (
    CompanyID INT PRIMARY KEY,
    FOREIGN KEY (CompanyID) REFERENCES Company(CompanyID)
);
CREATE TABLE DependsOn (
    UpstreamCompanyID INT NOT NULL, DownstreamCompanyID INT NOT NULL,
    PRIMARY KEY (UpstreamCompanyID, DownstreamCompanyID),
    FOREIGN KEY (UpstreamCompanyID) REFERENCES Company(CompanyID),
    FOREIGN KEY (DownstreamCompanyID) REFERENCES Company(CompanyID)
);
CREATE TABLE Product (
    ProductID INT PRIMARY KEY, ProductName VARCHAR(100) NOT NULL, Category VARCHAR(50) NOT NULL
);
CREATE TABLE SuppliesProduct (
    SupplierID INT NOT NULL, ProductID INT NOT NULL, SupplyPrice DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (SupplierID, ProductID),
    FOREIGN KEY (SupplierID) REFERENCES Company(CompanyID),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);
CREATE TABLE InventoryTransaction (TransactionID INT PRIMARY KEY);
CREATE TABLE Shipping (
    ShipmentID INT PRIMARY KEY, TransactionID INT NOT NULL, ProductID INT NOT NULL,
    DistributorID INT NOT NULL, SourceCompanyID INT NOT NULL, DestinationCompanyID INT NOT NULL,
    Quantity INT NOT NULL, PromisedDate DATE NOT NULL, ActualDate DATE,
    FOREIGN KEY (TransactionID) REFERENCES InventoryTransaction(TransactionID),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID),
    FOREIGN KEY (DistributorID) REFERENCES Distributor(CompanyID),
    FOREIGN KEY (SourceCompanyID) REFERENCES Company(CompanyID),
    FOREIGN KEY (DestinationCompanyID) REFERENCES Company(CompanyID)
);
CREATE TABLE Receiving (
    ReceivingID INT PRIMARY KEY, TransactionID INT NOT NULL, ShipmentID INT NOT NULL,
    ReceiverCompanyID INT NOT NULL, QuantityReceived INT NOT NULL, ReceivedDate DATE NOT NULL,
    FOREIGN KEY (TransactionID) REFERENCES InventoryTransaction(TransactionID),
    FOREIGN KEY (ShipmentID) REFERENCES Shipping(ShipmentID),
    FOREIGN KEY (ReceiverCompanyID) REFERENCES Company(CompanyID)
);
CREATE TABLE InventoryAdjustment (
    AdjustmentID INT PRIMARY KEY, TransactionID INT NOT NULL, CompanyID INT NOT NULL,
    ProductID INT NOT NULL, AdjustmentDate DATE NOT NULL, QuantityChange INT NOT NULL, Reason VARCHAR(200),
    FOREIGN KEY (TransactionID) REFERENCES InventoryTransaction(TransactionID),
    FOREIGN KEY (CompanyID) REFERENCES Company(CompanyID),
    FOREIGN KEY (ProductID) REFERENCES Product(ProductID)
);
CREATE TABLE FinancialReport (
    CompanyID INT NOT NULL, RepYear INT NOT NULL, Quarter CHAR(2) NOT NULL, HealthScore DECIMAL(5,2) NOT NULL,
    PRIMARY KEY (CompanyID, RepYear, Quarter),
    FOREIGN KEY (CompanyID) REFERENCES Company(CompanyID)
);
CREATE TABLE DisruptionCategory (
    CategoryID INT PRIMARY KEY, CategoryName VARCHAR(80) NOT NULL, Description VARCHAR(255)
);
CREATE TABLE DisruptionEvent (
    EventID INT PRIMARY KEY, CategoryID INT NOT NULL, EventDate DATE NOT NULL, EventRecoveryDate DATE,
    FOREIGN KEY (CategoryID) REFERENCES DisruptionCategory(CategoryID)
);
CREATE TABLE ImpactsCompany (
    EventID INT NOT NULL, AffectedCompanyID INT NOT NULL, ImpactLevel VARCHAR(20) NOT NULL,
    PRIMARY KEY (EventID, AffectedCompanyID),
    FOREIGN KEY (EventID) REFERENCES DisruptionEvent(EventID),
    FOREIGN KEY (AffectedCompanyID) REFERENCES Company(CompanyID)
);

-- All thirteen location IDs offered by the original add-company form.
INSERT INTO Location VALUES
    (1,'Columbus','United States','North America'), (2,'Chicago','United States','North America'),
    (3,'Toronto','Canada','North America'), (4,'Monterrey','Mexico','North America'),
    (5,'Rotterdam','Netherlands','Europe'), (6,'Dublin','Ireland','Europe'),
    (7,'Lyon','France','Europe'), (8,'Lisbon','Portugal','Europe'),
    (9,'Osaka','Japan','Asia'), (10,'Busan','South Korea','Asia'),
    (11,'Amman','Jordan','Asia'), (12,'Nairobi','Kenya','Africa'), (13,'Lima','Peru','South America');
INSERT INTO Company VALUES
    (1,'Demo Mill',1,3,'Manufacturer'), (2,'Demo Transit',2,2,'Distributor'),
    (3,'Demo Market',3,1,'Retailer'), (4,'Demo Freight',5,2,'Distributor');
INSERT INTO Manufacturer VALUES (1,2400);
INSERT INTO Distributor VALUES (2,1),(4,1);
INSERT INTO Retailer VALUES (3);
INSERT INTO DependsOn VALUES (1,2),(1,4),(2,3),(4,3);
INSERT INTO Product VALUES (1,'Grain boxes','Dry goods'),(2,'Fruit trays','Produce');
INSERT INTO SuppliesProduct VALUES (2,1,12.50),(4,2,9.00);
INSERT INTO InventoryTransaction VALUES (1),(2),(3),(4),(5),(6),(7);
INSERT INTO Shipping VALUES
    (101,1,1,2,1,3,120,CURRENT_DATE - INTERVAL 12 DAY,CURRENT_DATE - INTERVAL 12 DAY),
    (102,2,1,2,1,3,80,CURRENT_DATE - INTERVAL 8 DAY,CURRENT_DATE - INTERVAL 6 DAY),
    (103,3,2,4,1,3,150,CURRENT_DATE - INTERVAL 5 DAY,CURRENT_DATE - INTERVAL 5 DAY);
INSERT INTO Receiving VALUES
    (201,4,101,3,120,CURRENT_DATE - INTERVAL 12 DAY),
    (202,5,102,3,80,CURRENT_DATE - INTERVAL 6 DAY),
    (203,6,103,3,150,CURRENT_DATE - INTERVAL 5 DAY);
INSERT INTO InventoryAdjustment VALUES (301,7,3,2,CURRENT_DATE - INTERVAL 4 DAY,-2,'Damaged trays');
INSERT INTO FinancialReport VALUES
    (1,YEAR(CURRENT_DATE),CONCAT('Q',QUARTER(CURRENT_DATE)),80),
    (2,YEAR(CURRENT_DATE),CONCAT('Q',QUARTER(CURRENT_DATE)),70),
    (3,YEAR(CURRENT_DATE),CONCAT('Q',QUARTER(CURRENT_DATE)),90),
    (4,YEAR(CURRENT_DATE),CONCAT('Q',QUARTER(CURRENT_DATE)),80);
INSERT INTO DisruptionCategory VALUES
    (1,'Route closure','A road serving the distributor is closed.'),
    (2,'Equipment repair','The production line paused for maintenance.');
INSERT INTO DisruptionEvent VALUES
    (401,1,CURRENT_DATE - INTERVAL 8 DAY,NULL),
    (402,2,CURRENT_DATE - INTERVAL 21 DAY,CURRENT_DATE - INTERVAL 18 DAY);
INSERT INTO ImpactsCompany VALUES (401,2,'High'),(402,1,'Medium');
