import '../models/inventory_item_model.dart';

class InventoryMockService {
  Future<List<InventoryItemModel>> getInventoryItems() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final now = DateTime.now();

    return [
      InventoryItemModel(
        name: "Wireless Industrial Scanner",
        sku: "SKU-1001",
        location: "Bin-A01",
        units: 45,
        status: "In Stock",
        lotNumber: "LOT-MH2025-01",
        mfgDate: now.subtract(const Duration(days: 120)),
        expiryDate: now.add(const Duration(days: 365)),
      ),
      InventoryItemModel(
        name: "Thermal Printer Paper Rolls",
        sku: "SKU-1002",
        location: "Bin-A02",
        units: 120,
        status: "In Stock",
        lotNumber: "LOT-KA2024-88",
        mfgDate: now.subtract(const Duration(days: 300)),
        expiryDate: now.add(const Duration(days: 15)), // Expiring soon!
      ),
      InventoryItemModel(
        name: "Heavy Duty Plastic Pallets",
        sku: "SKU-1003",
        location: "Bin-B01",
        units: 18,
        status: "In Stock",
        lotNumber: "LOT-DL2025-05",
        mfgDate: now.subtract(const Duration(days: 60)),
        expiryDate: now.add(const Duration(days: 500)),
      ),
      InventoryItemModel(
        name: "Organic Perishable Packets",
        sku: "SKU-1004",
        location: "Bin-B04",
        units: 25,
        status: "Low Stock",
        lotNumber: "LOT-EX2024-02",
        mfgDate: now.subtract(const Duration(days: 90)),
        expiryDate: now.subtract(const Duration(days: 5)), // Expired!
      ),
      InventoryItemModel(
        name: "RFID Tracking Smart Tags",
        sku: "SKU-1005",
        location: "Bin-C02",
        units: 300,
        status: "In Stock",
        lotNumber: "LOT-RF2025-10",
        mfgDate: now.subtract(const Duration(days: 30)),
        expiryDate: now.add(const Duration(days: 730)),
      ),
      InventoryItemModel(
        name: "Cardboard Shipping Boxes L",
        sku: "SKU-1006",
        location: "Bin-C05",
        units: 500,
        status: "In Stock",
        lotNumber: "LOT-CB2025-01",
        mfgDate: now.subtract(const Duration(days: 15)),
        expiryDate: now.add(const Duration(days: 400)),
      ),
      InventoryItemModel(
        name: "Cold-Chain Gel Ice Packs",
        sku: "SKU-1007",
        location: "Bin-D01",
        units: 60,
        status: "In Stock",
        lotNumber: "LOT-CC2024-99",
        mfgDate: now.subtract(const Duration(days: 180)),
        expiryDate: now.add(const Duration(days: 10)), // Expiring soon!
      ),
    ];
  }
}
