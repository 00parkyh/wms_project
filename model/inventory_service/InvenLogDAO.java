package model.inventory_service;

import util.DBUtil;
import vo.Inventorys.InvenLog;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class InvenLogDAO implements InvenLog_interface {

    @Override
    public List<InvenLog> findInventoryLogs(Integer adminID) {
        StringBuilder sql = new StringBuilder("""
                SELECT l.logID,
                       l.eID,
                       l.movementType,
                       l.movementQuantity,
                       l.balanceQuantity,
                       l.warehouseID,
                       w.warehouseName,
                       l.sectionID,
                       ws.sectionName,
                       l.itemID,
                       i.itemName,
                       l.uID,
                       u.name AS userName,
                       l.referenceType,
                       l.referenceID,
                       l.movedAt
                FROM InvenLog l
                JOIN Warehouse w ON l.warehouseID = w.warehouseID
                JOIN WarehouseSection ws ON l.sectionID = ws.sectionID
                JOIN Item i ON l.itemID = i.itemID
                JOIN Users u ON l.uID = u.uID
                """);

        if (adminID != null) {
            sql.append("WHERE w.mID = ? ");
        }
        sql.append("ORDER BY l.movedAt DESC, l.logID DESC");

        List<InvenLog> logs = new ArrayList<>();
        try (Connection connection = DBUtil.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql.toString())) {
            if (adminID != null) {
                statement.setInt(1, adminID);
            }

            try (ResultSet resultSet = statement.executeQuery()) {
                while (resultSet.next()) {
                    InvenLog log = new InvenLog();
                    log.setLogID(resultSet.getInt("logID"));
                    log.setEID(resultSet.getInt("eID"));
                    log.setMovementType(resultSet.getString("movementType"));
                    log.setMovementQuantity(resultSet.getInt("movementQuantity"));
                    log.setBalanceQuantity(resultSet.getInt("balanceQuantity"));
                    log.setWarehouseID(resultSet.getInt("warehouseID"));
                    log.setWarehouseName(resultSet.getString("warehouseName"));
                    log.setSectionID(resultSet.getInt("sectionID"));
                    log.setSectionName(resultSet.getString("sectionName"));
                    log.setItemID(resultSet.getInt("itemID"));
                    log.setItemName(resultSet.getString("itemName"));
                    log.setUID(resultSet.getInt("uID"));
                    log.setUserName(resultSet.getString("userName"));
                    log.setReferenceType(resultSet.getString("referenceType"));
                    log.setReferenceID(resultSet.getInt("referenceID"));
                    log.setMovedAt(resultSet.getTimestamp("movedAt"));
                    logs.add(log);
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("재고 이동 로그 조회 실패", e);
        }
        return logs;
    }
}
