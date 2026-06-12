DELIMITER $$

DROP PROCEDURE IF EXISTS sp_InsertWarehouse $$
CREATE PROCEDURE sp_InsertWarehouse(
    IN p_name VARCHAR(50),
    IN p_address VARCHAR(255),
    IN p_status VARCHAR(20),
    IN p_city_name VARCHAR(50),
    IN p_area INT,
    IN p_floor_height INT,
    IN p_mid INT,
    OUT p_new_id INT
)
BEGIN
    INSERT INTO Warehouse(
        warehouseName, warehouseAddress, warehouseStatus, warehouseCityName,
        warehouseArea, floorHeight, mID
    ) VALUES (
        p_name, p_address, p_status, p_city_name, p_area, p_floor_height, p_mid
    );
    SET p_new_id = LAST_INSERT_ID();
END $$

DROP PROCEDURE IF EXISTS sp_GetWarehouseId $$
CREATE PROCEDURE sp_GetWarehouseId(IN p_warehouse_id INT)
BEGIN
    SELECT * FROM Warehouse WHERE warehouseID = p_warehouse_id;
END $$

DROP PROCEDURE IF EXISTS sp_searchAllWarehouse $$
CREATE PROCEDURE sp_searchAllWarehouse()
BEGIN
    SELECT wh.*, ad.adminName
    FROM Warehouse wh
    LEFT JOIN Admins ad ON wh.mID = ad.mID
    ORDER BY wh.warehouseID;
END $$

DROP PROCEDURE IF EXISTS sp_selectByLocation $$
CREATE PROCEDURE sp_selectByLocation(IN p_address VARCHAR(255))
BEGIN
    SELECT wh.*, ad.adminName
    FROM Warehouse wh
    LEFT JOIN Admins ad ON wh.mID = ad.mID
    WHERE wh.warehouseAddress LIKE CONCAT('%', p_address, '%')
    ORDER BY wh.warehouseID;
END $$

DROP PROCEDURE IF EXISTS sp_searchByName $$
CREATE PROCEDURE sp_searchByName(IN p_name VARCHAR(50))
BEGIN
    SELECT wh.*, ad.adminName
    FROM Warehouse wh
    LEFT JOIN Admins ad ON wh.mID = ad.mID
    WHERE wh.warehouseName LIKE CONCAT('%', p_name, '%')
    ORDER BY wh.warehouseID;
END $$

DROP PROCEDURE IF EXISTS sp_selectBySize $$
CREATE PROCEDURE sp_selectBySize(IN p_area INT)
BEGIN
    SELECT wh.*, ad.adminName
    FROM Warehouse wh
    LEFT JOIN Admins ad ON wh.mID = ad.mID
    WHERE wh.warehouseArea = p_area
    ORDER BY wh.warehouseID;
END $$

DROP PROCEDURE IF EXISTS sp_getWarehouseStatus $$
CREATE PROCEDURE sp_getWarehouseStatus(IN p_status VARCHAR(20))
BEGIN
    SELECT wh.*, ad.adminName
    FROM Warehouse wh
    LEFT JOIN Admins ad ON wh.mID = ad.mID
    WHERE wh.warehouseStatus LIKE CONCAT('%', p_status, '%')
    ORDER BY wh.warehouseID;
END $$

DROP PROCEDURE IF EXISTS sp_getWarehouseStatusById $$
CREATE PROCEDURE sp_getWarehouseStatusById(IN p_warehouse_id INT)
BEGIN
    SELECT warehouseStatus FROM Warehouse WHERE warehouseID = p_warehouse_id;
END $$

DROP PROCEDURE IF EXISTS sp_updateWarehouse $$
CREATE PROCEDURE sp_updateWarehouse(
    IN p_warehouse_id INT,
    IN p_name VARCHAR(50),
    IN p_address VARCHAR(255),
    IN p_status VARCHAR(20),
    IN p_city_name VARCHAR(50),
    IN p_area INT,
    IN p_floor_height INT,
    IN p_mid INT
)
BEGIN
    UPDATE Warehouse
    SET warehouseName = COALESCE(p_name, warehouseName),
        warehouseAddress = COALESCE(p_address, warehouseAddress),
        warehouseStatus = COALESCE(p_status, warehouseStatus),
        warehouseCityName = COALESCE(p_city_name, warehouseCityName),
        warehouseArea = COALESCE(p_area, warehouseArea),
        floorHeight = COALESCE(p_floor_height, floorHeight),
        mID = COALESCE(p_mid, mID)
    WHERE warehouseID = p_warehouse_id;
END $$

DROP PROCEDURE IF EXISTS sp_deleteWarehouse $$
CREATE PROCEDURE sp_deleteWarehouse(IN p_warehouse_id INT)
BEGIN
    DELETE FROM Warehouse WHERE warehouseID = p_warehouse_id;
END $$

DROP PROCEDURE IF EXISTS sp_InsertSection $$
CREATE PROCEDURE sp_InsertSection(
    IN p_name VARCHAR(50),
    IN p_max_vol INT,
    IN p_current_vol INT,
    IN p_warehouse_id INT,
    OUT p_new_id INT
)
BEGIN
    INSERT INTO WarehouseSection(sectionName, maxVol, currentVol, warehouseID)
    VALUES (p_name, p_max_vol, p_current_vol, p_warehouse_id);
    SET p_new_id = LAST_INSERT_ID();
END $$

DROP PROCEDURE IF EXISTS sp_InsertSectionV2 $$
CREATE PROCEDURE sp_InsertSectionV2(
    IN p_warehouse_id INT,
    IN p_name VARCHAR(50),
    IN p_max_vol INT,
    OUT p_result_code INT,
    OUT p_remaining_capacity INT,
    OUT p_new_id INT
)
main: BEGIN
    DECLARE v_capacity DECIMAL(15, 2);
    DECLARE v_allocated DECIMAL(15, 2);

    SET p_new_id = 0;
    SELECT maxCapacity INTO v_capacity FROM Warehouse WHERE warehouseID = p_warehouse_id;
    IF v_capacity IS NULL THEN
        SET p_result_code = -1;
        SET p_remaining_capacity = 0;
        LEAVE main;
    END IF;

    SELECT COALESCE(SUM(maxVol), 0) INTO v_allocated
    FROM WarehouseSection
    WHERE warehouseID = p_warehouse_id;

    SET p_remaining_capacity = FLOOR(v_capacity - v_allocated);
    IF p_max_vol <= 0 OR p_max_vol > p_remaining_capacity THEN
        SET p_result_code = 0;
        LEAVE main;
    END IF;

    INSERT INTO WarehouseSection(sectionName, maxVol, currentVol, warehouseID)
    VALUES (p_name, p_max_vol, 0, p_warehouse_id);
    SET p_new_id = LAST_INSERT_ID();
    SET p_remaining_capacity = p_remaining_capacity - p_max_vol;
    SET p_result_code = 1;
END $$

DROP PROCEDURE IF EXISTS sp_GetSectionsByWarehouseId $$
CREATE PROCEDURE sp_GetSectionsByWarehouseId(IN p_warehouse_id INT)
BEGIN
    SELECT * FROM WarehouseSection WHERE warehouseID = p_warehouse_id ORDER BY sectionID;
END $$

DROP PROCEDURE IF EXISTS sp_GetSectionById $$
CREATE PROCEDURE sp_GetSectionById(IN p_section_id INT)
BEGIN
    SELECT * FROM WarehouseSection WHERE sectionID = p_section_id;
END $$

DROP PROCEDURE IF EXISTS sp_UpdateSection $$
CREATE PROCEDURE sp_UpdateSection(
    IN p_section_id INT,
    IN p_name VARCHAR(50),
    IN p_max_vol INT,
    IN p_current_vol INT,
    IN p_warehouse_id INT
)
BEGIN
    UPDATE WarehouseSection
    SET sectionName = p_name,
        maxVol = p_max_vol,
        currentVol = p_current_vol,
        warehouseID = p_warehouse_id
    WHERE sectionID = p_section_id;
END $$

DROP PROCEDURE IF EXISTS sp_UpdateSectionV2 $$
CREATE PROCEDURE sp_UpdateSectionV2(
    IN p_section_id INT,
    IN p_name VARCHAR(50),
    IN p_max_vol INT,
    OUT p_result_code INT,
    OUT p_message VARCHAR(255)
)
main: BEGIN
    DECLARE v_warehouse_id INT;
    DECLARE v_current_vol INT;
    DECLARE v_capacity DECIMAL(15, 2);
    DECLARE v_other_allocated DECIMAL(15, 2);

    SELECT warehouseID, currentVol INTO v_warehouse_id, v_current_vol
    FROM WarehouseSection WHERE sectionID = p_section_id;
    IF v_warehouse_id IS NULL THEN
        SET p_result_code = 0;
        SET p_message = '존재하지 않는 구역입니다.';
        LEAVE main;
    END IF;
    IF p_max_vol < v_current_vol THEN
        SET p_result_code = 0;
        SET p_message = '현재 사용량보다 작은 최대 용량으로 변경할 수 없습니다.';
        LEAVE main;
    END IF;

    SELECT maxCapacity INTO v_capacity FROM Warehouse WHERE warehouseID = v_warehouse_id;
    SELECT COALESCE(SUM(maxVol), 0) INTO v_other_allocated
    FROM WarehouseSection
    WHERE warehouseID = v_warehouse_id AND sectionID <> p_section_id;
    IF p_max_vol <= 0 OR v_other_allocated + p_max_vol > v_capacity THEN
        SET p_result_code = 0;
        SET p_message = '창고 최대 용량을 초과합니다.';
        LEAVE main;
    END IF;

    UPDATE WarehouseSection SET sectionName = p_name, maxVol = p_max_vol
    WHERE sectionID = p_section_id;
    SET p_result_code = 1;
    SET p_message = '수정되었습니다.';
END $$

DROP PROCEDURE IF EXISTS sp_DeleteSection $$
CREATE PROCEDURE sp_DeleteSection(IN p_section_id INT)
BEGIN
    DELETE FROM WarehouseSection WHERE sectionID = p_section_id;
END $$

DROP PROCEDURE IF EXISTS sp_InsertFee $$
CREATE PROCEDURE sp_InsertFee(
    IN p_start_date DATE,
    IN p_end_date DATE,
    IN p_price INT,
    IN p_warehouse_id INT,
    OUT p_new_id INT
)
BEGIN
    INSERT INTO WarehouseFee(startDate, endDate, price, warehouseID)
    VALUES (p_start_date, p_end_date, p_price, p_warehouse_id);
    SET p_new_id = LAST_INSERT_ID();
END $$

DROP PROCEDURE IF EXISTS sp_UpdateFee $$
CREATE PROCEDURE sp_UpdateFee(IN p_fee_id INT, IN p_start_date DATE, IN p_end_date DATE, IN p_price INT)
BEGIN
    UPDATE WarehouseFee
    SET startDate = p_start_date, endDate = p_end_date, price = p_price
    WHERE feeID = p_fee_id;
END $$

DROP PROCEDURE IF EXISTS sp_DeleteFee $$
CREATE PROCEDURE sp_DeleteFee(IN p_fee_id INT)
BEGIN
    DELETE FROM WarehouseFee WHERE feeID = p_fee_id;
END $$

DROP PROCEDURE IF EXISTS sp_SelectFeeById $$
CREATE PROCEDURE sp_SelectFeeById(IN p_fee_id INT)
BEGIN
    SELECT * FROM WarehouseFee WHERE feeID = p_fee_id;
END $$

DROP PROCEDURE IF EXISTS sp_SelectFeesByWarehouseId $$
CREATE PROCEDURE sp_SelectFeesByWarehouseId(IN p_warehouse_id INT)
BEGIN
    SELECT * FROM WarehouseFee WHERE warehouseID = p_warehouse_id ORDER BY startDate DESC;
END $$

DELIMITER ;
