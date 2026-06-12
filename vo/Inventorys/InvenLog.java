package vo.Inventorys;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.sql.Timestamp;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class InvenLog {
    private int logID;
    private int eID;
    private String movementType;
    private int movementQuantity;
    private int balanceQuantity;
    private int warehouseID;
    private String warehouseName;
    private int sectionID;
    private String sectionName;
    private int itemID;
    private String itemName;
    private int uID;
    private String userName;
    private String referenceType;
    private int referenceID;
    private Timestamp movedAt;
}
