INSERT INTO Warehouse (
    warehouseID, warehouseName, warehouseAddress, warehouseStatus,
    warehouseCityName, warehouseArea, regDate, floorHeight, mID
) VALUES
(1, '서울 소형 창고', '서울특별시 강남구 테헤란로 123', '운영중', '서울', 1500, '2022-08-15', 8, 2),
(2, '천안 중형 창고', '충청남도 천안시 서북구 번영로 456', '운영중', '천안', 4000, '2022-05-20', 10, 3),
(3, '인천 대형 창고', '인천광역시 중구 공항로 789', '운영중', '인천', 5000, '2022-01-10', 15, 4)
ON DUPLICATE KEY UPDATE
    warehouseName = VALUES(warehouseName),
    warehouseAddress = VALUES(warehouseAddress),
    warehouseStatus = VALUES(warehouseStatus),
    warehouseCityName = VALUES(warehouseCityName),
    warehouseArea = VALUES(warehouseArea),
    regDate = VALUES(regDate),
    floorHeight = VALUES(floorHeight),
    mID = VALUES(mID);

INSERT INTO WarehouseSection (sectionID, sectionName, maxVol, currentVol, warehouseID) VALUES
(1,  'A',  9000, 0, 1),
(2,  'B',  1800, 0, 1),
(3,  'A',  9000, 0, 2),
(4,  'B',  9000, 0, 2),
(5,  'C', 13500, 0, 2),
(6,  'D',  4500, 0, 2),
(7,  'A', 12960, 0, 3),
(8,  'B', 19800, 0, 3),
(9,  'C', 10800, 0, 3),
(10, 'D', 18000, 0, 3),
(11, 'E',  9000, 0, 3),
(12, 'F',  3000, 0, 3)
ON DUPLICATE KEY UPDATE
    sectionName = VALUES(sectionName),
    maxVol = VALUES(maxVol),
    currentVol = VALUES(currentVol),
    warehouseID = VALUES(warehouseID);
