package controller.invenlog_controller;

import model.inventory_service.InvenLogDAO;
import vo.Inventorys.InvenLog;

import java.util.List;

public class InvenLog_Controller_Impl implements InvenLog_Controller {
    private final InvenLogDAO invenLogDAO = new InvenLogDAO();

    @Override
    public List<InvenLog> findInventoryLogs(Integer adminID) {
        return invenLogDAO.findInventoryLogs(adminID);
    }
}
