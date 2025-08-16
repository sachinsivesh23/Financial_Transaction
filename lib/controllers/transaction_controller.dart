import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/storage_service.dart';

enum SortField { name, amount, date }

class TransactionController extends ChangeNotifier {
  List<TransactionModel> allTransactions = [];
  SortField sortField = SortField.date;
  bool sortAsc = false;

  Future<void> init() async {
    String? saved = await StorageService.loadSavedTransactions();
    if (saved == null || saved.isEmpty) {
      saved = await StorageService.loadAssetTransactions();
    }
    allTransactions = TransactionModel.listFromJsonString(saved);
    String storedField = await StorageService.getSortField();
    sortField = SortField.values.firstWhere(
          (e) => e.toString().split('.').last == storedField,
      orElse: () => SortField.date,
    );
    sortAsc = await StorageService.getSortAsc();
    _sortList();
    notifyListeners();
  }

  List<TransactionModel> byStatus(TxStatus status) {
    return allTransactions.where((t) => t.status == status).toList();
  }

  int countByStatus(TxStatus status) {
    return byStatus(status).length;
  }

  double sumByStatus(TxStatus status) { // New method added here
    return byStatus(status).fold(0.0, (sum, item) => sum + item.amount);
  }

  // MODIFIED HERE
  Future<void> move(TransactionModel tx, TxStatus newStatus) async { // Make it async and return Future<void>
    final index = allTransactions.indexWhere((t) => t.id == tx.id);
    if (index != -1) {
      allTransactions[index] = tx.copyWith(status: newStatus);
      // Assuming StorageService.saveTransactions returns a Future, await it
      await StorageService.saveTransactions(TransactionModel.listToJsonString(allTransactions));
      notifyListeners();
    }
  }

  Future<void> setSort(SortField field, bool asc) async { // Make it async
    sortField = field;
    sortAsc = asc;
    // Assuming StorageService.setSort returns a Future, await it
    await StorageService.setSort(field.toString().split('.').last, asc);
    _sortList();
    notifyListeners();
  }

  void _sortList() {
    allTransactions.sort((a, b) {
      int cmp = 0;
      switch (sortField) {
        case SortField.name:
          cmp = a.name.compareTo(b.name);
          break;
        case SortField.amount:
          cmp = a.amount.compareTo(b.amount);
          break;
        case SortField.date:
          cmp = a.date.compareTo(b.date);
          break;
      }
      return sortAsc ? cmp : -cmp;
    });
  }
}