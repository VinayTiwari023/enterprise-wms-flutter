import 'package:hive/hive.dart';

part 'inventory_item_model.g.dart';

@HiveType(typeId: 0)
class InventoryItemModel {
  @HiveField(0)
  final String name;
  @HiveField(1)
  final String sku;
  @HiveField(2)
  final String location;
  @HiveField(3)
  final int units;
  @HiveField(4)
  final String status;
  @HiveField(5)
  final String? lotNumber;
  @HiveField(6)
  final DateTime? mfgDate;
  @HiveField(7)
  final DateTime? expiryDate;

  InventoryItemModel({
    required this.name,
    required this.sku,
    required this.location,
    required this.units,
    required this.status,
    this.lotNumber,
    this.mfgDate,
    this.expiryDate,
  });

  bool get isExpired =>
      expiryDate != null && expiryDate!.isBefore(DateTime.now());

  bool get isNearExpiry =>
      expiryDate != null &&
      !isExpired &&
      expiryDate!.difference(DateTime.now()).inDays <= 30;

  int? get daysUntilExpiry => expiryDate?.difference(DateTime.now()).inDays;

  String get expiryStatus {
    if (expiryDate == null) return "Standard Stock";
    if (isExpired) return "EXPIRED";
    if (isNearExpiry) return "EXPIRING SOON";
    return "FRESH STOCK";
  }

  factory InventoryItemModel.fromJson(Map<String, dynamic> json) {
    return InventoryItemModel(
      name: json['name'] ?? '',
      sku: json['sku'] ?? '',
      location: json['location'] ?? '',
      units: json['units'] ?? 0,
      status: json['status'] ?? '',
      lotNumber: json['lotNumber'],
      mfgDate: json['mfgDate'] != null ? DateTime.parse(json['mfgDate']) : null,
      expiryDate: json['expiryDate'] != null
          ? DateTime.parse(json['expiryDate'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'sku': sku,
      'location': location,
      'units': units,
      'status': status,
      'lotNumber': lotNumber,
      'mfgDate': mfgDate?.toIso8601String(),
      'expiryDate': expiryDate?.toIso8601String(),
    };
  }
}
