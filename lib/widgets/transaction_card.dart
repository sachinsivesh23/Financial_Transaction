// lib/widgets/transaction_card.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';

class TransactionCard extends StatelessWidget {
  final TransactionModel tx;
  final bool isDragging;

  // Optimised: Create formatters once as static members
  static final _currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
  static final _dateFormat = DateFormat('dd MMM yyyy');

  const TransactionCard({
    super.key,
    required this.tx,
    this.isDragging = false,
  });

  @override
  Widget build(BuildContext context) {
    // Use the static formatters
    final dateText = _dateFormat.format(tx.date);

    // final icon = _iconForName(tx.name); // Old way
    final icon = tx.iconData; // New way, using getter from model

    final dotColor = switch (tx.status) {
      TxStatus.pending => Colors.amber,
      TxStatus.completed => Colors.green,
      TxStatus.flagged => Colors.red,
    };

    return Card(
      elevation: isDragging ? 8 : 1,
      child: InkWell(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Icon(icon, size: 18, color: Theme.of(context).colorScheme.onPrimaryContainer),
          ),
          title: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(tx.name), // maxLines and overflow REMOVED
          ),
          subtitle: Text(dateText),
          trailing: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(_currencyFormat.format(tx.amount), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 10, color: dotColor),
                  const SizedBox(width: 6),
                  Text(_statusLabel(tx.status), style: Theme.of(context).textTheme.labelMedium),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // _iconForName method is removed

  String _statusLabel(TxStatus s) => switch (s) {
    TxStatus.pending => 'Pending',
    TxStatus.completed => 'Completed',
    TxStatus.flagged => 'Flagged'
  };
}
