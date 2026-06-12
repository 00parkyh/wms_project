package controller.invenlog_controller;

import vo.Inventorys.InvenLog;

import java.util.List;

public interface InvenLog_Controller {
    List<InvenLog> findInventoryLogs(Integer adminID);
}
