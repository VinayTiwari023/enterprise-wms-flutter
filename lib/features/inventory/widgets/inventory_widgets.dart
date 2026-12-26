import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/inventory_item_model.dart';

class InventoryCard extends StatelessWidget {
  final InventoryItemModel item;
  final Color primaryColor;

  const InventoryCard({
    super.key,
    required this.item,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    Color expiryBadgeColor = Colors.green;
    IconData expiryIcon = Icons.verified_rounded;

    if (item.isExpired) {
      expiryBadgeColor = Colors.red;
      expiryIcon = Icons.warning_rounded;
    } else if (item.isNearExpiry) {
      expiryBadgeColor = Colors.orange;
      expiryIcon = Icons.access_time_rounded;
    }

    final dateFormat = DateFormat('dd MMM yyyy');

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: item.isExpired
              ? Colors.red.shade300
              : (item.isNearExpiry
                    ? Colors.orange.shade300
                    : Theme.of(context).colorScheme.outline),
          width: (item.isExpired || item.isNearExpiry) ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${item.units}",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    "units",
                    style: TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  "SKU: ${item.sku}",
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  "Bin: ${item.location}",
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Lot & Expiry Info
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (item.lotNumber != null) ...[
                    Row(
                      children: [
                        const Icon(
                          Icons.qr_code_2_rounded,
                          size: 14,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "Lot: ${item.lotNumber}",
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (item.expiryDate != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.event_available_rounded,
                          size: 14,
                          color: expiryBadgeColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "Exp: ${dateFormat.format(item.expiryDate!)}"
                          "${item.daysUntilExpiry != null ? " (${item.daysUntilExpiry! >= 0 ? "${item.daysUntilExpiry}d left" : "${item.daysUntilExpiry!.abs()}d ago"})" : ""}",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: expiryBadgeColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),

              // FEFO Status Tag
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: expiryBadgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: expiryBadgeColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(expiryIcon, size: 14, color: expiryBadgeColor),
                    const SizedBox(width: 4),
                    Text(
                      item.expiryStatus,
                      style: TextStyle(
                        color: expiryBadgeColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AddItemButton extends StatelessWidget {
  final Color primaryColor;
  final VoidCallback onTap;

  const AddItemButton({
    super.key,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: primaryColor,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text(
              "Add Item",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
