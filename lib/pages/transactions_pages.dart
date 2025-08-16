import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/transaction_controller.dart';
import '../models/transaction_model.dart';
import '../widgets/transaction_card.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  String _sortField = "Date"; // Default field
  bool _isAscending = false; // Default descending

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Transactions"),
            Text(
              "Sorting by: $_sortField ${_isAscending ? '↑' : '↓'}",
              style: Theme
                  .of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              if (value == "Ascending" || value == "Descending") {
                setState(() {
                  _isAscending = value == "Ascending";
                });
              } else {
                setState(() {
                  _sortField = value;
                });
              }
            },
            itemBuilder: (ctx) =>
            [
              const PopupMenuItem(
                value: "Name",
                child: Text("Name"),
              ),
              const PopupMenuItem(
                value: "Amount",
                child: Text("Amount"),
              ),
              const PopupMenuItem(
                value: "Date",
                child: Text("Date"),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: "Ascending",
                child: Row(
                  children: [
                    const Text("Ascending"),
                    const SizedBox(width: 8),
                    Icon(Icons.arrow_upward, size: 18),
                  ],
                ),
              ),
              PopupMenuItem(
                value: "Descending",
                child: Row(
                  children: [
                    const Text("Descending"),
                    const SizedBox(width: 8),
                    Icon(Icons.arrow_downward, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<TransactionController>(
        builder: (context, txCtrl, _) {
          List<TransactionModel> txs = List.from(txCtrl.allTransactions);

          // Sorting logic
          txs.sort((a, b) {
            int cmp;
            switch (_sortField) {
              case "Name":
                cmp = a.name.compareTo(b.name);
                break;
              case "Amount":
                cmp = a.amount.compareTo(b.amount);
                break;
              case "Date":
                cmp = a.date.compareTo(b.date);
                break;
              default:
                cmp = 0;
            }
            return _isAscending ? cmp : -cmp;
          });

          return ListView.builder(
            itemCount: txs.length,
            itemBuilder: (ctx, i) => TransactionCard(tx: txs[i]),
          );
        },
      ),
    );
  }
}
