DROP VIEW IF EXISTS invenwareitem;
CREATE VIEW invenwareitem AS
SELECT i.itemID,
       i.itemName,
       i.itemPrice,
       i.weight,
       i.assemble,
       i.customerName,
       i.material,
       i.volume,
       i.spaceName,
       i.category,
       inv.eID,
       inv.quantity,
       inv.stockDate,
       inv.shipDate,
       inv.uID,
       w.warehouseID,
       w.warehouseName,
       w.warehouseAddress,
       w.warehouseStatus,
       w.warehouseCityName,
       w.maxCapacity,
       w.mID,
       ws.sectionID,
       ws.sectionName,
       ws.maxVol,
       ws.currentVol
FROM Inventory inv
JOIN Warehouse w ON inv.warehouseID = w.warehouseID
JOIN Item i ON inv.itemID = i.itemID
JOIN WarehouseSection ws ON inv.sectionID = ws.sectionID AND inv.warehouseID = ws.warehouseID;

DELIMITER $$

DROP TRIGGER IF EXISTS insert_inventory $$
CREATE TRIGGER insert_inventory
AFTER UPDATE ON Stock
FOR EACH ROW
BEGIN
    DECLARE v_volume DECIMAL(15, 3);
    DECLARE v_inventory_id INT;

    IF NEW.stockingProcess = '승인' AND OLD.stockingProcess <> '승인' THEN
        SELECT volume INTO v_volume FROM Item WHERE itemID = NEW.itemID;

        INSERT INTO Inventory(quantity, warehouseID, sectionID, itemID, uID, stockDate)
        VALUES (NEW.stock_p_quantity, NEW.warehouseID, NEW.sectionID, NEW.itemID, NEW.uID, NEW.stockingDate);
        SET v_inventory_id = LAST_INSERT_ID();

        INSERT INTO InvenLog(
            eID, movementType, movementQuantity, balanceQuantity,
            warehouseID, sectionID, itemID, uID,
            referenceType, referenceID, movedAt
        ) VALUES (
            v_inventory_id, 'IN', NEW.stock_p_quantity, NEW.stock_p_quantity,
            NEW.warehouseID, NEW.sectionID, NEW.itemID, NEW.uID,
            'STOCK', NEW.stockID, NOW()
        );

        UPDATE WarehouseSection
        SET currentVol = currentVol + CEIL(v_volume * NEW.stock_p_quantity)
        WHERE sectionID = NEW.sectionID;
    END IF;
END $$

DROP PROCEDURE IF EXISTS sp_process_shipment_by_warehouse $$
CREATE PROCEDURE sp_process_shipment_by_warehouse(IN p_shipment_id INT)
main: BEGIN
    DECLARE v_item_id INT;
    DECLARE v_warehouse_id INT;
    DECLARE v_requested_qty INT;
    DECLARE v_status VARCHAR(20);
    DECLARE v_ship_date DATE;
    DECLARE v_lot_id INT;
    DECLARE v_lot_qty INT;
    DECLARE v_section_id INT;
    DECLARE v_remaining INT;
    DECLARE v_deducted INT;
    DECLARE v_volume DECIMAL(15, 3);
    DECLARE v_exists INT DEFAULT 0;
    DECLARE done BOOLEAN DEFAULT FALSE;

    DECLARE stock_cursor CURSOR FOR
        SELECT eID, quantity, sectionID
        FROM Inventory
        WHERE itemID = v_item_id
          AND warehouseID = v_warehouse_id
          AND quantity > 0
        ORDER BY stockDate, eID
        FOR UPDATE;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT COUNT(*) INTO v_exists FROM shipment WHERE shipmentID = p_shipment_id;
    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '존재하지 않는 출고 요청입니다.';
    END IF;

    START TRANSACTION;
    SELECT itemID, warehouseID, Shipping_p_quantity, shippingProcess, COALESCE(shippingDate, CURRENT_DATE)
    INTO v_item_id, v_warehouse_id, v_requested_qty, v_status, v_ship_date
    FROM shipment
    WHERE shipmentID = p_shipment_id
    FOR UPDATE;

    IF v_status <> '승인' OR v_warehouse_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '승인되고 창고가 지정된 출고 요청만 처리할 수 있습니다.';
    END IF;

    SELECT volume INTO v_volume FROM Item WHERE itemID = v_item_id;
    SET v_remaining = v_requested_qty;
    OPEN stock_cursor;

    read_loop: LOOP
        FETCH stock_cursor INTO v_lot_id, v_lot_qty, v_section_id;
        IF done OR v_remaining = 0 THEN
            LEAVE read_loop;
        END IF;

        SET v_deducted = LEAST(v_lot_qty, v_remaining);
        UPDATE Inventory
        SET quantity = quantity - v_deducted,
            shipDate = v_ship_date
        WHERE eID = v_lot_id;

        INSERT INTO InvenLog(
            eID, movementType, movementQuantity, balanceQuantity,
            warehouseID, sectionID, itemID, uID,
            referenceType, referenceID, movedAt
        )
        SELECT eID,
               'OUT',
               v_deducted,
               quantity,
               warehouseID,
               sectionID,
               itemID,
               uID,
               'SHIPMENT',
               p_shipment_id,
               NOW()
        FROM Inventory
        WHERE eID = v_lot_id;

        UPDATE WarehouseSection
        SET currentVol = GREATEST(0, currentVol - CEIL(v_volume * v_deducted))
        WHERE sectionID = v_section_id;

        SET v_remaining = v_remaining - v_deducted;
    END LOOP;
    CLOSE stock_cursor;

    IF v_remaining > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '선택한 창고의 재고가 부족합니다.';
    END IF;

    UPDATE shipment SET shippingProcess = '출고완료' WHERE shipmentID = p_shipment_id;
    COMMIT;
END $$

DROP PROCEDURE IF EXISTS sp_process_shipment $$
CREATE PROCEDURE sp_process_shipment(IN p_shipment_id INT)
BEGIN
    CALL sp_process_shipment_by_warehouse(p_shipment_id);
END $$

DELIMITER ;
