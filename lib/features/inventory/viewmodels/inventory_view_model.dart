import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/inventory_repository.dart';
import '../../../core/enums/view_status.dart';
import '../models/inventory_item_model.dart';

/// Immutable state for the Inventory screen.
class InventoryState {
  final List<InventoryItemModel> items;
  final ViewStatus status;
  final String? errorMessage;

  const InventoryState({
    this.items = const [],
    this.status = ViewStatus.idle,
    this.errorMessage,
  });

  InventoryState copyWith({
    List<InventoryItemModel>? items,
    ViewStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return InventoryState(
      items: items ?? this.items,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Notifier-based ViewModel for Inventory management.
class InventoryViewModel extends Notifier<InventoryState> {
  @override
  InventoryState build() {
    Future.microtask(() => fetchItems());
    return const InventoryState();
  }

  InventoryRepository get _repository => ref.read(inventoryRepositoryProvider);

  Future<void> fetchItems() async {
    state = state.copyWith(status: ViewStatus.loading, clearError: true);

    try {
      final items = await _repository.fetchInventoryItems();
      state = state.copyWith(items: items, status: ViewStatus.success);
    } catch (e) {
      state = state.copyWith(
        status: ViewStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void addOrUpdateStock(
    String sku,
    String name,
    String location,
    int quantity, {
    String? lotNumber,
    DateTime? mfgDate,
    DateTime? expiryDate,
  }) async {
    final currentItems = List<InventoryItemModel>.from(state.items);
    final index = currentItems.indexWhere(
      (i) => i.sku == sku && i.location == location,
    );

    InventoryItemModel updatedItem;

    if (index != -1) {
      // Update existing stock at this location
      final existing = currentItems[index];
      updatedItem = InventoryItemModel(
        sku: existing.sku,
        name: existing.name,
        location: existing.location,
        units: existing.units + quantity,
        status: "Available",
        lotNumber: lotNumber ?? existing.lotNumber,
        mfgDate: mfgDate ?? existing.mfgDate,
        expiryDate: expiryDate ?? existing.expiryDate,
      );
      currentItems[index] = updatedItem;
    } else {
      // Add new stock entry
      updatedItem = InventoryItemModel(
        sku: sku,
        name: name,
        location: location,
        units: quantity,
        status: "Available",
        lotNumber: lotNumber,
        mfgDate: mfgDate,
        expiryDate: expiryDate,
      );
      currentItems.insert(0, updatedItem);
    }

    state = state.copyWith(items: currentItems);

    // Persist to Hive
    await _repository.saveItem(updatedItem);
  }
}

/// Provider for the InventoryViewModel.
final inventoryViewModelProvider =
    NotifierProvider<InventoryViewModel, InventoryState>(() {
      return InventoryViewModel();
    });

/// Provider for search query.
final inventorySearchQueryProvider = StateProvider<String>((ref) => "");

/// Provider for FEFO Expiry Filter index (0: All, 1: Expiring Soon, 2: Expired, 3: Fresh Stock).
final inventoryFilterIndexProvider = StateProvider<int>((ref) => 0);

/// Optimized provider for filtered inventory with FEFO sorting.
final filteredInventoryProvider = Provider<List<InventoryItemModel>>((ref) {
  final query = ref.watch(inventorySearchQueryProvider).toLowerCase();
  final filterIndex = ref.watch(inventoryFilterIndexProvider);
  final items = ref.watch(inventoryViewModelProvider.select((s) => s.items));

  var result = items.where((item) {
    bool matchesQuery =
        query.isEmpty ||
        item.name.toLowerCase().contains(query) ||
        item.sku.toLowerCase().contains(query) ||
        item.location.toLowerCase().contains(query) ||
        (item.lotNumber?.toLowerCase().contains(query) ?? false);

    bool matchesFilter = true;
    if (filterIndex == 1) {
      matchesFilter = item.isNearExpiry;
    } else if (filterIndex == 2) {
      matchesFilter = item.isExpired;
    } else if (filterIndex == 3) {
      matchesFilter = !item.isExpired && !item.isNearExpiry;
    }

    return matchesQuery && matchesFilter;
  }).toList();

  // FEFO Sorting: Items closest to expiry date come first!
  result.sort((a, b) {
    if (a.expiryDate == null && b.expiryDate == null) return 0;
    if (a.expiryDate == null) return 1;
    if (b.expiryDate == null) return -1;
    return a.expiryDate!.compareTo(b.expiryDate!);
  });

  return result;
});
