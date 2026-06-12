DELIMITER $$

DROP PROCEDURE IF EXISTS sp_StockRequest $$
CREATE PROCEDURE sp_StockRequest(
    IN p_item_name VARCHAR(100),
    IN p_item_price INT,
    IN p_weight INT,
    IN p_assemble VARCHAR(50),
    IN p_customer_name VARCHAR(50),
    IN p_material VARCHAR(50),
    IN p_width DECIMAL(10, 2),
    IN p_height DECIMAL(10, 2),
    IN p_level_height DECIMAL(10, 2),
    IN p_space_name VARCHAR(50),
    IN p_category VARCHAR(50),
    IN p_quantity INT,
    IN p_warehouse_id INT,
    IN p_section_id INT,
    IN p_uid INT
)
BEGIN
    DECLARE v_item_id INT;
    DECLARE v_section_exists INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT COUNT(*) INTO v_section_exists
    FROM WarehouseSection
    WHERE sectionID = p_section_id AND warehouseID = p_warehouse_id;
    IF v_section_exists = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '창고에 속하지 않는 구역입니다.';
    END IF;

    START TRANSACTION;
    INSERT INTO Item(
        itemName, itemPrice, weight, assemble, customerName, material,
        width, height, levelHeight, spaceName, category
    ) VALUES (
        p_item_name, p_item_price, p_weight, p_assemble, p_customer_name, p_material,
        p_width, p_height, p_level_height, p_space_name, p_category
    );
    SET v_item_id = LAST_INSERT_ID();

    INSERT INTO Stock(
        itemID, stock_p_quantity, warehouseID, sectionID, uID, stockingProcess, stockingDate
    ) VALUES (
        v_item_id, p_quantity, p_warehouse_id, p_section_id, p_uid, '승인대기', CURRENT_DATE
    );
    COMMIT;
END $$

DROP PROCEDURE IF EXISTS sp_deleteStock $$
CREATE PROCEDURE sp_deleteStock(IN p_stock_id INT)
BEGIN
    DELETE i
    FROM Item i
    JOIN Stock s ON s.itemID = i.itemID
    WHERE s.stockID = p_stock_id AND s.stockingProcess = '승인대기';
END $$

DROP PROCEDURE IF EXISTS sp_stockCurrentSearch $$
CREATE PROCEDURE sp_stockCurrentSearch(IN p_uid INT)
BEGIN
    SELECT s.stockID,
           s.stockingDate,
           s.stockingProcess,
           s.stock_p_quantity,
           s.itemID,
           s.sectionID,
           s.uID,
           s.warehouseID,
           i.itemName,
           i.itemPrice,
           i.weight,
           i.assemble,
           i.customerName,
           i.material,
           i.volume,
           i.width,
           i.height,
           i.levelHeight,
           i.spaceName,
           i.category
    FROM Stock s
    JOIN Item i ON s.itemID = i.itemID
    WHERE s.uID = p_uid
    ORDER BY s.stockID DESC;
END $$

DROP PROCEDURE IF EXISTS sp_stockPrint $$
CREATE PROCEDURE sp_stockPrint(IN p_stock_id INT, IN p_uid INT)
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM Stock
        WHERE stockID = p_stock_id AND uID = p_uid AND stockingProcess = '승인'
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '승인된 입고 요청을 찾을 수 없습니다.';
    END IF;

    SELECT s.stockID,
           s.stockingDate,
           s.stockingProcess,
           s.stock_p_quantity,
           s.itemID,
           s.sectionID,
           s.uID,
           s.warehouseID,
           i.itemName,
           i.itemPrice,
           i.weight,
           i.assemble,
           i.customerName,
           i.material,
           i.volume,
           i.width,
           i.height,
           i.levelHeight,
           i.spaceName,
           i.category,
           w.warehouseName
    FROM Stock s
    JOIN Item i ON s.itemID = i.itemID
    JOIN Warehouse w ON s.warehouseID = w.warehouseID
    WHERE s.stockID = p_stock_id AND s.uID = p_uid;
END $$

DROP PROCEDURE IF EXISTS sp_stockRequestInformation $$
CREATE PROCEDURE sp_stockRequestInformation()
BEGIN
    SELECT s.stockID,
           s.stockingDate,
           s.stockingProcess,
           s.stock_p_quantity,
           s.itemID,
           s.warehouseID,
           s.sectionID,
           s.uID,
           i.itemName,
           i.itemPrice,
           i.weight,
           i.assemble,
           i.customerName,
           i.material,
           i.volume,
           i.width,
           i.height,
           i.levelHeight,
           i.spaceName,
           i.category
    FROM Stock s
    JOIN Item i ON s.itemID = i.itemID
    WHERE s.stockingProcess = '승인대기'
    ORDER BY s.stockingDate DESC, s.stockID DESC;
END $$

DROP PROCEDURE IF EXISTS sp_updateStockProcess $$
CREATE PROCEDURE sp_updateStockProcess(
    IN p_stock_id INT,
    IN p_process VARCHAR(20),
    IN p_warehouse_id INT,
    IN p_section_id INT
)
BEGIN
    IF p_process NOT IN ('승인', '거절') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '입고 상태는 승인 또는 거절만 가능합니다.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM Stock WHERE stockID = p_stock_id AND stockingProcess = '승인대기') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '처리 가능한 입고 요청이 아닙니다.';
    END IF;

    IF p_process = '승인' THEN
        IF NOT EXISTS (
            SELECT 1 FROM WarehouseSection
            WHERE sectionID = p_section_id AND warehouseID = p_warehouse_id
        ) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '창고에 속하지 않는 구역입니다.';
        END IF;

        UPDATE Stock
        SET stockingProcess = '승인',
            warehouseID = p_warehouse_id,
            sectionID = p_section_id,
            stockingDate = CURRENT_DATE
        WHERE stockID = p_stock_id;
    ELSE
        UPDATE Stock
        SET stockingProcess = '거절', stockingDate = CURRENT_DATE
        WHERE stockID = p_stock_id;
    END IF;
END $$

DROP PROCEDURE IF EXISTS sp_stockMonthlyReport $$
CREATE PROCEDURE sp_stockMonthlyReport(IN p_year INT, IN p_month INT)
BEGIN
    SELECT s.stockID,
           s.stockingDate,
           s.stockingProcess,
           s.stock_p_quantity,
           s.itemID,
           s.warehouseID,
           s.sectionID,
           s.uID,
           i.itemName,
           i.itemPrice
    FROM Stock s
    JOIN Item i ON s.itemID = i.itemID
    WHERE YEAR(s.stockingDate) = p_year AND MONTH(s.stockingDate) = p_month
    ORDER BY s.stockingDate, s.stockID;
END $$

DROP PROCEDURE IF EXISTS sp_selectApprovedStock $$
CREATE PROCEDURE sp_selectApprovedStock()
BEGIN
    SELECT s.stockID,
           s.stockingDate,
           s.stockingProcess,
           s.stock_p_quantity,
           s.itemID,
           s.warehouseID,
           s.sectionID,
           s.uID,
           i.itemName,
           i.itemPrice,
           i.weight,
           i.assemble,
           i.customerName,
           i.material,
           i.volume,
           i.width,
           i.height,
           i.levelHeight,
           i.spaceName,
           i.category
    FROM Stock s
    JOIN Item i ON s.itemID = i.itemID
    WHERE s.stockingProcess = '승인'
    ORDER BY s.stockingDate DESC, s.stockID DESC;
END $$

DELIMITER ;
