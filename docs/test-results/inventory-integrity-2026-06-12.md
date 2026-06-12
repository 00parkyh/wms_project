# WMS Inventory Data Integrity Test

Test date: 2026-06-12

## Test 1: Inventory and movement-log consistency

```text
Item                   : 프리미엄 가죽 소파
Total IN / OUT         : 40 / 8
Expected / Actual      : 32 / 32
RESULT                 : PASS
```

Verification formula:

```text
Total IN - Total OUT = Current Inventory
40 - 8 = 32
```

## Test 2: Full rollback after partial FIFO deduction

An outbound request for 33 units was executed against an available quantity of 32.

```text
Available / Requested  : 32 / 33
Database response      : SQLSTATE 45000 / 선택한 창고의 재고가 부족합니다.
Inventory Before/After : 32 / 32
Log count Before/After : 2 / 2
Test shipment OUT logs : 0
Section volume B/A     : 57 / 57
Shipment status        : 승인
RESULT                 : PASS
```

The procedure entered the FIFO deduction flow, detected insufficient inventory, and rolled back inventory quantity, movement logs, and warehouse section volume.

## Final Result

```text
FINAL RESULT           : ALL PASS
Test data cleaned      : 1 row
Remaining test rows    : 0
```

