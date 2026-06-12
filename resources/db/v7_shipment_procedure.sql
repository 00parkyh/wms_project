DELIMITER $$

DROP PROCEDURE IF EXISTS sp_createShipping $$
CREATE PROCEDURE sp_createShipping(IN p_item_id INT, IN p_uid INT, IN p_quantity INT)
BEGIN
    INSERT INTO shipment(
        itemID, uID, Shipping_p_quantity, shippingProcess, shippingDate, warehouseID
    ) VALUES (
        p_item_id, p_uid, p_quantity, '승인 대기', CURRENT_DATE, NULL
    );
END $$

DROP PROCEDURE IF EXISTS sp_selectCurrentShipmentUser $$
CREATE PROCEDURE sp_selectCurrentShipmentUser(IN p_uid INT)
BEGIN
    SELECT s.shipmentID,
           s.uID AS userID,
           s.itemID,
           i.itemName AS shipItemName,
           s.Shipping_p_quantity,
           s.shippingProcess,
           s.waybill,
           s.shippingDate,
           s.warehouseID
    FROM shipment s
    JOIN Item i ON s.itemID = i.itemID
    WHERE s.uID = p_uid
    ORDER BY s.shipmentID DESC;
END $$

DROP PROCEDURE IF EXISTS sp_shippingProductSearch $$
CREATE PROCEDURE sp_shippingProductSearch(IN p_item_id INT)
BEGIN
    SELECT s.shipmentID,
           s.shippingDate,
           s.Shipping_p_quantity,
           s.shippingProcess,
           s.waybill,
           i.itemID,
           i.itemName AS shipItemName,
           s.warehouseID
    FROM shipment s
    JOIN Item i ON s.itemID = i.itemID
    WHERE s.itemID = p_item_id
    ORDER BY s.shippingDate DESC, s.shipmentID DESC;
END $$

DROP PROCEDURE IF EXISTS sp_deleteShipment $$
CREATE PROCEDURE sp_deleteShipment(IN p_shipment_id INT, IN p_uid INT)
BEGIN
    DELETE FROM shipment
    WHERE shipmentID = p_shipment_id
      AND uID = p_uid
      AND shippingProcess = '승인 대기';
END $$

DROP PROCEDURE IF EXISTS sp_updateShipment $$
CREATE PROCEDURE sp_updateShipment(
    IN p_shipment_id INT,
    IN p_process VARCHAR(20),
    IN p_waybill VARCHAR(50),
    IN p_warehouse_id INT
)
BEGIN
    IF p_process NOT IN ('승인', '거절') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '출고 상태는 승인 또는 거절만 가능합니다.';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM shipment
        WHERE shipmentID = p_shipment_id AND shippingProcess = '승인 대기'
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '처리 가능한 출고 요청이 아닙니다.';
    END IF;
    IF p_process = '승인' AND NOT EXISTS (
        SELECT 1 FROM Warehouse WHERE warehouseID = p_warehouse_id
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '존재하지 않는 창고입니다.';
    END IF;

    UPDATE shipment
    SET shippingProcess = p_process,
        waybill = CASE WHEN p_process = '승인' THEN p_waybill ELSE NULL END,
        warehouseID = CASE WHEN p_process = '승인' THEN p_warehouse_id ELSE NULL END,
        shippingDate = CURRENT_DATE
    WHERE shipmentID = p_shipment_id;
END $$

DROP PROCEDURE IF EXISTS sp_selectCurrentShipment $$
CREATE PROCEDURE sp_selectCurrentShipment()
BEGIN
    SELECT s.shipmentID,
           s.uID,
           s.itemID,
           i.itemName AS shipItemName,
           s.Shipping_p_quantity,
           s.shippingProcess AS ShippingProcess,
           s.waybill,
           s.shippingDate,
           s.warehouseID
    FROM shipment s
    JOIN Item i ON s.itemID = i.itemID
    ORDER BY s.shippingDate DESC, s.shipmentID DESC;
END $$

DROP PROCEDURE IF EXISTS sp_selectShipmentByID $$
CREATE PROCEDURE sp_selectShipmentByID(IN p_uid INT)
BEGIN
    SELECT s.shipmentID,
           s.uID,
           s.itemID,
           i.itemName AS shipItemName,
           s.Shipping_p_quantity,
           s.shippingProcess,
           s.waybill,
           s.warehouseID
    FROM shipment s
    JOIN Item i ON s.itemID = i.itemID
    WHERE s.uID = p_uid
    ORDER BY s.shipmentID DESC;
END $$

DROP PROCEDURE IF EXISTS sp_selectPendingShipment $$
CREATE PROCEDURE sp_selectPendingShipment()
BEGIN
    SELECT s.shipmentID,
           s.uID AS userID,
           s.itemID,
           i.itemName AS shipItemName,
           s.Shipping_p_quantity,
           s.shippingProcess
    FROM shipment s
    JOIN Item i ON s.itemID = i.itemID
    WHERE s.shippingProcess = '승인 대기'
    ORDER BY s.shipmentID;
END $$

DELIMITER ;
