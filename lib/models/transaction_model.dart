// lib/models/transaction_model.dart
import 'dart:convert';
import 'package:flutter/material.dart';

enum TxStatus { pending, completed, flagged }

TxStatus statusFromString(String s) {
  final x = s.toLowerCase();
  if (x.contains('completed')) return TxStatus.completed;
  if (x.contains('flag')) return TxStatus.flagged;
  return TxStatus.pending;
}

String statusToString(TxStatus s) {
  switch (s) {
    case TxStatus.completed:
      return 'completed';
    case TxStatus.flagged:
      return 'flagged';
    case TxStatus.pending:
    default:
      return 'pending';
  }
}

class TransactionModel {
  final String id;
  final String name;
  final double amount;
  final DateTime date;
  final TxStatus status;

  TransactionModel({
    required this.id,
    required this.name,
    required this.amount,
    required this.date,
    required this.status,
  });

  // New getter for IconData
  IconData get iconData {
    final s = name.toLowerCase();
    if (s.contains('grocery') || s.contains('store') || s.contains('market')) return Icons.shopping_basket;
    if (s.contains('electric') || s.contains('power') || s.contains('bill')) return Icons.flash_on;
    if (s.contains('gym') || s.contains('fitness') || s.contains('membership')) return Icons.fitness_center;
    if (s.contains('fuel') || s.contains('petrol') || s.contains('diesel')) return Icons.local_gas_station;
    if (s.contains('movie') || s.contains('cinema')) return Icons.movie;
    if (s.contains('recharge') || s.contains('mobile')) return Icons.phone_android;
    return Icons.receipt_long;
  }

  TransactionModel copyWith({
    String? id,
    String? name,
    double? amount,
    DateTime? date,
    TxStatus? status,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      status: status ?? this.status,
    );
  }

  factory TransactionModel.fromJson(Map<String, dynamic> m) {
    return TransactionModel(
      id: m['id'] as String,
      name: m['name'] as String,
      amount: (m['amount'] as num).toDouble(),
      date: DateTime.parse((m['date'] as String)),
      status: statusFromString(m['status'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'date': date.toIso8601String().substring(0, 10),
      'status': statusToString(status),
    };
  }

  static List<TransactionModel> listFromJsonString(String jsonStr) {
    final List parsed = json.decode(jsonStr) as List;
    return parsed.map((e) => TransactionModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  static String listToJsonString(List<TransactionModel> list) {
    final jsonList = list.map((e) => e.toJson()).toList();
    return json.encode(jsonList);
  }
}
