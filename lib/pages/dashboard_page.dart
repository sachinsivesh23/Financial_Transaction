// lib/pages/dashboard_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../controllers/transaction_controller.dart';
import '../models/transaction_model.dart';
import '../widgets/transaction_card.dart';
import '../widgets/board_column.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final txCtrl = context.watch<TransactionController>();
    final screenWidth = MediaQuery.of(context).size.width;

    Widget buildSummaryCard(String title, int count, double amount, Color color) {
      final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
      return Expanded(
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('$count Transactions', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                Text(currencyFormat.format(amount), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      );
    }

    Widget buildRecentTransactions() {
      final recent = txCtrl.allTransactions.take(5).toList(); // Corrected here
      if (recent.isEmpty) {
        return const Center(child: Text('No recent transactions.'));
      }
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: recent.length,
        itemBuilder: (context, index) {
          final tx = recent[index];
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
                  tx.iconData,
                  size: 28.0,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedbackOffset: const Offset(-28.0, -28.0),
            childWhenDragging: Opacity(opacity: 0.4, child: TransactionCard(tx: tx)),
            child: TransactionCard(tx: tx),
          );
        },
        separatorBuilder: (context, index) => const SizedBox(height: 8),
      );
    }

    Widget buildKanbanView() {
      final columnWidth = screenWidth < 600 ? screenWidth - 32 : (screenWidth - 64) / 3;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BoardColumn(title: 'Pending', status: TxStatus.pending, width: columnWidth),
              const SizedBox(width: 8),
              BoardColumn(title: 'Flagged for Review', status: TxStatus.flagged, width: columnWidth),
              const SizedBox(width: 8),
              BoardColumn(title: 'Completed', status: TxStatus.completed, width: columnWidth),
            ],
          ),
        ),
      );
    }


    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Overview', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                children: [
                  buildSummaryCard('Pending', txCtrl.countByStatus(TxStatus.pending), txCtrl.sumByStatus(TxStatus.pending), Colors.orange.shade700),
                  const SizedBox(width: 12),
                  buildSummaryCard('Flagged for Review', txCtrl.countByStatus(TxStatus.flagged), txCtrl.sumByStatus(TxStatus.flagged), Colors.red.shade700), // Changed label here
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  buildSummaryCard('Completed', txCtrl.countByStatus(TxStatus.completed), txCtrl.sumByStatus(TxStatus.completed), Colors.green.shade700),
                  const SizedBox(width: 12),
                  Expanded(child: Container()),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Views', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment<int>(value: 0, label: Text('Details'), icon: Icon(Icons.list)),
                      ButtonSegment<int>(value: 1, label: Text('Board'), icon: Icon(Icons.view_kanban)),
                    ],
                    selected: {_currentPage},
                    onSelectionChanged: (newSelection) {
                      setState(() {
                        _currentPage = newSelection.first;
                        _pageController.animateToPage(
                          _currentPage,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 500,
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  children: [
                    buildRecentTransactions(),
                    buildKanbanView(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
