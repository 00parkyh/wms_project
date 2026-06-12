SET NAMES utf8mb4;

DROP TABLE IF EXISTS InvenLog;
DROP TABLE IF EXISTS Inventory;
DROP TABLE IF EXISTS Stock;
DROP TABLE IF EXISTS shipment;
DROP TABLE IF EXISTS WarehouseFee;
DROP TABLE IF EXISTS WarehouseSection;
DROP TABLE IF EXISTS Item;
DROP TABLE IF EXISTS Notice;
DROP TABLE IF EXISTS Request;
DROP TABLE IF EXISTS Warehouse;
DROP TABLE IF EXISTS Users;
DROP TABLE IF EXISTS Admins;

CREATE TABLE Admins
(
    mID        INT AUTO_INCREMENT PRIMARY KEY,
    role       VARCHAR(50)  NOT NULL,
    adminID    VARCHAR(50)  NOT NULL,
    adminPW    VARCHAR(255) NOT NULL,
    adminName  VARCHAR(50)  NOT NULL,
    adminPhone VARCHAR(50)  NOT NULL,
    CONSTRAINT uk_admins_admin_id UNIQUE (adminID)
);

CREATE TABLE Users
(
    uID        INT AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(50)  NOT NULL,
    userID     VARCHAR(50)  NOT NULL,
    userPW     VARCHAR(255) NOT NULL,
    phone      VARCHAR(50)  NOT NULL,
    account    VARCHAR(50)  NOT NULL,
    createAt   DATE         NOT NULL,
    adminCheck VARCHAR(50)  NOT NULL,
    CONSTRAINT uk_users_user_id UNIQUE (userID)
);

CREATE TABLE Request
(
    requestID  INT AUTO_INCREMENT PRIMARY KEY,
    uID        INT                         NOT NULL,
    r_title    VARCHAR(255)                NOT NULL,
    r_content  TEXT                        NOT NULL,
    r_response TEXT,
    r_createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    r_updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    r_status   VARCHAR(50) DEFAULT '대기',
    r_type     ENUM ('board', 'onetoone') NOT NULL,
    CONSTRAINT fk_request_user FOREIGN KEY (uID) REFERENCES Users (uID)
);

CREATE TABLE Notice
(
    noticeID  INT AUTO_INCREMENT PRIMARY KEY,
    n_title   VARCHAR(100) NOT NULL,
    n_content VARCHAR(255) NOT NULL,
    n_createAt DATETIME    NOT NULL,
    n_updateAt DATETIME    NOT NULL,
    n_priority INT         NOT NULL,
    mID        INT         NOT NULL,
    CONSTRAINT fk_notice_admin FOREIGN KEY (mID) REFERENCES Admins (mID)
);

CREATE TABLE Warehouse
(
    warehouseID       INT AUTO_INCREMENT PRIMARY KEY,
    warehouseName     VARCHAR(50)  NOT NULL,
    warehouseAddress  VARCHAR(255) NOT NULL,
    warehouseStatus   VARCHAR(20)  NOT NULL,
    warehouseCityName VARCHAR(50)  NOT NULL,
    maxCapacity       DECIMAL(15, 2) AS (warehouseArea * floorHeight * 0.9) STORED,
    warehouseArea     INT          NOT NULL,
    regDate            DATE         NOT NULL DEFAULT (CURRENT_DATE),
    floorHeight        INT          NOT NULL,
    mID                INT          NOT NULL,
    CONSTRAINT fk_warehouse_admin FOREIGN KEY (mID) REFERENCES Admins (mID)
);

CREATE TABLE WarehouseSection
(
    sectionID  INT AUTO_INCREMENT PRIMARY KEY,
    sectionName VARCHAR(50) NOT NULL,
    maxVol      INT         NOT NULL,
    currentVol  INT         NOT NULL DEFAULT 0,
    warehouseID INT         NOT NULL,
    CONSTRAINT fk_section_warehouse FOREIGN KEY (warehouseID) REFERENCES Warehouse (warehouseID),
    CONSTRAINT uk_section_name_per_warehouse UNIQUE (warehouseID, sectionName)
);

CREATE TABLE WarehouseFee
(
    feeID       INT AUTO_INCREMENT PRIMARY KEY,
    startDate   DATE NOT NULL,
    endDate     DATE NOT NULL,
    price       INT  NOT NULL,
    warehouseID INT  NOT NULL,
    CONSTRAINT fk_fee_warehouse FOREIGN KEY (warehouseID) REFERENCES Warehouse (warehouseID),
    CONSTRAINT chk_fee_date CHECK (endDate >= startDate),
    CONSTRAINT chk_fee_price CHECK (price >= 0)
);

CREATE TABLE Item
(
    itemID       INT AUTO_INCREMENT PRIMARY KEY,
    itemName     VARCHAR(100)   NOT NULL,
    itemPrice    INT            NOT NULL,
    weight       INT            NOT NULL,
    assemble     VARCHAR(50)    NOT NULL,
    customerName VARCHAR(50)    NOT NULL,
    material     VARCHAR(50)    NOT NULL,
    volume       DECIMAL(15, 3) AS (width * height * levelHeight) STORED,
    width        DECIMAL(10, 2) NOT NULL,
    height       DECIMAL(10, 2) NOT NULL COMMENT '부피를 구하기 위한 세로',
    levelHeight  DECIMAL(10, 2) NOT NULL COMMENT '부피를 구하기 위한 높이',
    spaceName    VARCHAR(50)    NOT NULL,
    category     VARCHAR(50)    NOT NULL,
    CONSTRAINT chk_item_price CHECK (itemPrice >= 0),
    CONSTRAINT chk_item_dimensions CHECK (width > 0 AND height > 0 AND levelHeight > 0)
);

CREATE TABLE Stock
(
    stockID          INT AUTO_INCREMENT PRIMARY KEY,
    stockingDate     DATE        NULL,
    stockingProcess  VARCHAR(20) NOT NULL,
    stock_p_quantity INT         NOT NULL,
    itemID           INT         NOT NULL,
    warehouseID      INT         NULL,
    sectionID        INT         NULL,
    uID              INT         NOT NULL,
    CONSTRAINT fk_stock_item FOREIGN KEY (itemID) REFERENCES Item (itemID) ON DELETE CASCADE,
    CONSTRAINT fk_stock_warehouse FOREIGN KEY (warehouseID) REFERENCES Warehouse (warehouseID),
    CONSTRAINT fk_stock_section FOREIGN KEY (sectionID) REFERENCES WarehouseSection (sectionID),
    CONSTRAINT fk_stock_user FOREIGN KEY (uID) REFERENCES Users (uID),
    CONSTRAINT chk_stock_quantity CHECK (stock_p_quantity > 0)
);

CREATE TABLE Inventory
(
    eID         INT AUTO_INCREMENT PRIMARY KEY,
    quantity    INT  NOT NULL,
    warehouseID INT  NOT NULL,
    sectionID   INT  NOT NULL,
    itemID      INT  NOT NULL,
    uID         INT  NOT NULL,
    stockDate   DATE NOT NULL,
    shipDate    DATE NULL,
    CONSTRAINT fk_inventory_warehouse FOREIGN KEY (warehouseID) REFERENCES Warehouse (warehouseID),
    CONSTRAINT fk_inventory_section FOREIGN KEY (sectionID) REFERENCES WarehouseSection (sectionID),
    CONSTRAINT fk_inventory_item FOREIGN KEY (itemID) REFERENCES Item (itemID),
    CONSTRAINT fk_inventory_user FOREIGN KEY (uID) REFERENCES Users (uID),
    CONSTRAINT chk_inventory_quantity CHECK (quantity >= 0)
);

CREATE TABLE shipment
(
    shipmentID         INT AUTO_INCREMENT PRIMARY KEY,
    shippingDate       DATE        NULL,
    Shipping_p_quantity INT        NOT NULL,
    shippingProcess    VARCHAR(20) NOT NULL,
    waybill             VARCHAR(50) NULL,
    uID                 INT         NOT NULL,
    itemID              INT         NOT NULL,
    warehouseID         INT         NULL,
    CONSTRAINT fk_shipment_user FOREIGN KEY (uID) REFERENCES Users (uID),
    CONSTRAINT fk_shipment_item FOREIGN KEY (itemID) REFERENCES Item (itemID),
    CONSTRAINT fk_shipment_warehouse FOREIGN KEY (warehouseID) REFERENCES Warehouse (warehouseID),
    CONSTRAINT chk_shipment_quantity CHECK (Shipping_p_quantity > 0)
);

CREATE TABLE InvenLog
(
    logID            INT AUTO_INCREMENT PRIMARY KEY,
    eID              INT                         NOT NULL,
    movementType     ENUM ('IN', 'OUT')          NOT NULL,
    movementQuantity INT                         NOT NULL,
    balanceQuantity  INT                         NOT NULL,
    warehouseID      INT                         NOT NULL,
    sectionID        INT                         NOT NULL,
    itemID           INT                         NOT NULL,
    uID              INT                         NOT NULL,
    referenceType    ENUM ('STOCK', 'SHIPMENT') NOT NULL,
    referenceID      INT                         NOT NULL,
    movedAt          DATETIME                    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_inven_log_inventory FOREIGN KEY (eID) REFERENCES Inventory (eID),
    CONSTRAINT fk_inven_log_warehouse FOREIGN KEY (warehouseID) REFERENCES Warehouse (warehouseID),
    CONSTRAINT fk_inven_log_section FOREIGN KEY (sectionID) REFERENCES WarehouseSection (sectionID),
    CONSTRAINT fk_inven_log_item FOREIGN KEY (itemID) REFERENCES Item (itemID),
    CONSTRAINT fk_inven_log_user FOREIGN KEY (uID) REFERENCES Users (uID),
    CONSTRAINT chk_inven_log_movement_quantity CHECK (movementQuantity > 0),
    CONSTRAINT chk_inven_log_balance_quantity CHECK (balanceQuantity >= 0)
);
