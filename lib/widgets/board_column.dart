// lib/widgets/board_column.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/transaction_controller.dart';
import '../models/transaction_model.dart';
import 'transaction_card.dart';

class BoardColumn extends StatelessWidget {
  final String title;
  final TxStatus status;
  final double width;

  const BoardColumn({
    super.key,
    required this.title,
    required this.status,
    this.width = 360,
  });

  @override
  Widget build(BuildContext context) {
    final items = context.select<TransactionController, List<TransactionModel>>((c) => c.byStatus(status));
    final count = items.length;

    return SizedBox(
      width: width,
      child: DragTarget<TransactionModel>(
        onWillAcceptWithDetails: (details) => details.data.status != status,
        onAcceptWithDetails: (details) async {
          await context.read<TransactionController>().move(details.data, status);
        },
        builder: (context, candidate, rejected) {
          final highlighted = candidate.isNotEmpty;
          return Card(
            color: highlighted ? Theme.of(context).colorScheme.primary.withAlpha(20) : null,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        child: Text('$count', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onPrimaryContainer)),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: items.isEmpty
                      ? Center(child: Text('No transactions', style: Theme.of(context).textTheme.bodyMedium))
                      : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: items.length,
                    itemBuilder: (ctx, i) {
                      final tx = items[i]; // Changed from 'items[i]' to 'tx' for consistency in new feedback
                      return LongPressDraggable<TransactionModel>(
                        data: tx,
                        feedback: Material(
                          type: MaterialType.transparency,
                          child: Container(
                            width: 56.0,
                            height: 56.0,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary.withOpacity(0.8),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 5.0,
                                  spreadRadius: 1.0,
                                )
                              ],
                            ),
                            child: Icon(
                              tx.iconData, // Use tx.iconData
                              size: 28.0,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                        ),
                        dragAnchorStrategy: pointerDragAnchorStrategy,
                        feedbackOffset: const Offset(-28.0, -28.0),
                        childWhenDragging: Opacity(opacity: 0.3, child: TransactionCard(tx: tx)),
                        child: TransactionCard(
                          tx: tx,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
