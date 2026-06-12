-- Inventory mock data
INSERT INTO Inventory (quantity, warehouseID, sectionID, itemID, uID, stockDate, shipDate) VALUES
-- 창고 1 (section 1=A, 2=B)
(20, 1, 1, 1, 2, '2025-09-28', NULL),
(5,  1, 2, 6, 6, '2025-09-27', '2025-09-29'),

-- 창고 2 (section 3=A, 4=B, 5=C, 6=D)
(12, 2, 3, 2, 3, '2025-09-28', NULL),
(7,  2, 4, 4, 5, '2025-09-26', NULL),
(15, 2, 5, 5, 1, '2025-09-25', '2025-09-28'),

-- 창고 3 (section 7=A, 8=B, 9=C, 10=D, 11=E, 12=F)
(30, 3, 7,  8, 6, '2025-09-29', NULL),
(10, 3, 9,  3, 4, '2025-09-24', NULL),
(4,  3, 12, 9, 5, '2025-09-20', '2025-09-23');

UPDATE WarehouseSection ws
SET currentVol = COALESCE((
    SELECT CEIL(SUM(inv.quantity * i.volume))
    FROM Inventory inv
    JOIN Item i ON inv.itemID = i.itemID
    WHERE inv.sectionID = ws.sectionID
), 0);
