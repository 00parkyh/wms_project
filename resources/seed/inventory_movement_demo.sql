-- Portfolio demo data for inventory movement logs.
-- This seed creates three inbound and three outbound movements through the real procedures.

DELIMITER $$

DROP PROCEDURE IF EXISTS seed_inventory_movement_demo $$
CREATE PROCEDURE seed_inventory_movement_demo()
BEGIN
    DECLARE v_stock_id INT;
    DECLARE v_item_id INT;
    DECLARE v_shipment_id INT;

    IF NOT EXISTS (SELECT 1 FROM Item WHERE itemName = '프리미엄 가죽 소파') THEN
        CALL sp_StockRequest(
            '프리미엄 가죽 소파', 1350000, 55, 'N', '이수연', '천연가죽',
            2.10, 0.95, 0.90, '거실', '소파', 40, 1, 1, 2
        );
        SET v_stock_id = (SELECT MAX(stockID) FROM Stock);
        SET v_item_id = (SELECT itemID FROM Stock WHERE stockID = v_stock_id);
        CALL sp_updateStockProcess(v_stock_id, '승인', 1, 1);

        CALL sp_createShipping(v_item_id, 2, 8);
        SET v_shipment_id = (SELECT MAX(shipmentID) FROM shipment);
        CALL sp_updateShipment(v_shipment_id, '승인', 'PORT-SEOUL-001', 1);
        CALL sp_process_shipment_by_warehouse(v_shipment_id);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM Item WHERE itemName = '호텔형 퀸 침대') THEN
        CALL sp_StockRequest(
            '호텔형 퀸 침대', 980000, 75, 'Y', '박지훈', '원목',
            2.05, 1.60, 0.45, '침실', '침대', 25, 2, 3, 3
        );
        SET v_stock_id = (SELECT MAX(stockID) FROM Stock);
        SET v_item_id = (SELECT itemID FROM Stock WHERE stockID = v_stock_id);
        CALL sp_updateStockProcess(v_stock_id, '승인', 2, 3);

        CALL sp_createShipping(v_item_id, 3, 6);
        SET v_shipment_id = (SELECT MAX(shipmentID) FROM shipment);
        CALL sp_updateShipment(v_shipment_id, '승인', 'PORT-CHEONAN-001', 2);
        CALL sp_process_shipment_by_warehouse(v_shipment_id);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM Item WHERE itemName = '모션 데스크') THEN
        CALL sp_StockRequest(
            '모션 데스크', 720000, 42, 'Y', '최유리', '스틸',
            1.40, 0.75, 0.80, '홈 오피스', '테이블/책상', 30, 3, 7, 4
        );
        SET v_stock_id = (SELECT MAX(stockID) FROM Stock);
        SET v_item_id = (SELECT itemID FROM Stock WHERE stockID = v_stock_id);
        CALL sp_updateStockProcess(v_stock_id, '승인', 3, 7);

        CALL sp_createShipping(v_item_id, 4, 10);
        SET v_shipment_id = (SELECT MAX(shipmentID) FROM shipment);
        CALL sp_updateShipment(v_shipment_id, '승인', 'PORT-INCHEON-001', 3);
        CALL sp_process_shipment_by_warehouse(v_shipment_id);
    END IF;
END $$

CALL seed_inventory_movement_demo() $$
DROP PROCEDURE IF EXISTS seed_inventory_movement_demo $$

DELIMITER ;
