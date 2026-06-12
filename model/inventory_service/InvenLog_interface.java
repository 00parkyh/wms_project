package model.inventory_service;

import vo.Inventorys.InvenLog;

import java.util.List;

public interface InvenLog_interface {
    List<InvenLog> findInventoryLogs(Integer adminID);
}
