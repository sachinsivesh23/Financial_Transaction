import 'dart:async'; // Added for Timer

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Import GoogleFonts
import 'package:provider/provider.dart';
import '../controllers/theme_controller.dart';
import '../controllers/transaction_controller.dart';
import '../controllers/user_controller.dart';
import '../models/transaction_model.dart';
import '../widgets/transaction_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  TxStatus _selected = TxStatus.pending;
  final TextEditingController _searchCtrl = TextEditingController();
  String _sortField = "Date";
  bool _isAscending = false;

  // Make animation controller and animations nullable
  AnimationController? _welcomeAnimationController;
  Animation<double>? _fadeOutAnimation;
  Animation<Offset>? _slideUpAnimation;
  bool _isWelcomeMessageVisible = true; // Default, will be updated in initState

  @override
  void initState() {
    super.initState();
    final userCtrl = context.read<UserController>();

    if (userCtrl.hasWelcomeMessageBeenDismissed) {
      _isWelcomeMessageVisible = false;
      // _welcomeAnimationController remains null, no animation needed
    } else {
      _isWelcomeMessageVisible = true;
      _welcomeAnimationController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 500), // Animation duration
      );

      _fadeOutAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
        CurvedAnimation(parent: _welcomeAnimationController!, curve: Curves.easeOut),
      );

      _slideUpAnimation = Tween<Offset>(begin: Offset.zero, end: const Offset(0.0, -0.5)).animate(
        CurvedAnimation(parent: _welcomeAnimationController!, curve: Curves.easeOut),
      );

      Timer(const Duration(seconds: 10), () {
        if (mounted && _welcomeAnimationController != null) {
          // Dismiss in UserController first
          userCtrl.dismissWelcomeMessage();
          // Then start the animation
          _welcomeAnimationController!.forward();
        }
      });

      _welcomeAnimationController!.addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          if (mounted) {
            setState(() {
              _isWelcomeMessageVisible = false; // Hide after animation completes
            });
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _welcomeAnimationController?.dispose(); // Safely dispose if initialized
    _searchCtrl.dispose();
    super.dispose();
  }

  Widget _buildAnimatedWelcomeMessage(BuildContext context, UserController user) {
    // This widget relies on _welcomeAnimationController, _fadeOutAnimation, and _slideUpAnimation being non-null
    // which is ensured by the logic in build method that calls this.
    return SizeTransition(
      sizeFactor: CurvedAnimation(
        parent: _welcomeAnimationController!, 
        curve: Curves.easeOut,
      ).drive(Tween<double>(begin: 1.0, end: 0.0)),
      axisAlignment: -1.0,
      child: SlideTransition(
        position: _slideUpAnimation!,
        child: FadeTransition(
          opacity: _fadeOutAnimation!,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WELCOME, ${user.name ?? "User"}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    final user = context.watch<UserController>(); // Watched for user.name
    final txCtrl = context.watch<TransactionController>();
    final pendingCount = txCtrl.countByStatus(TxStatus.pending);
    final flaggedCount = txCtrl.countByStatus(TxStatus.flagged);
    final completedCount = txCtrl.countByStatus(TxStatus.completed);

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          forceMaterialTransparency: true,
          leading: Padding(
            padding: const EdgeInsets.only(left: 16.0), // Adjusted padding for text
            child: Center(
              child: Text(
                '₹', 
                style: TextStyle(
                  color: Colors.green, 
                  fontSize: 28, // Match icon size
                  fontWeight: FontWeight.bold, // Make it bold to appear substantial
                ),
              ),
            ),
          ),
          title: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              "Financial Transactions",
              style: GoogleFonts.lora(
                fontSize: 20, 
                fontWeight: FontWeight.w400, // Regular weight
                fontStyle: FontStyle.italic, // Italic style
              ),
            ),
          ),
          centerTitle: true, // Ensure title is centered
          actions: [
            IconButton(
              tooltip: theme.isDark ? 'Switch to light' : 'Switch to dark',
              icon: Icon(theme.isDark ? Icons.dark_mode : Icons.light_mode),
              onPressed: () => theme.toggle(),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              if (_welcomeAnimationController != null && 
                  (_isWelcomeMessageVisible || _welcomeAnimationController!.isAnimating))
                _buildAnimatedWelcomeMessage(context, user)
              else
                const SizedBox.shrink(),

              TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: 'Search your transactions',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: (v) => setState(() {}),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _SegmentButton(label: 'Pending', count: pendingCount, selected: _selected == TxStatus.pending, onTap: () => setState(() => _selected = TxStatus.pending), acceptStatus: TxStatus.pending),
                  _SegmentButton(label: 'Flagged for Review', count: flaggedCount, selected: _selected == TxStatus.flagged, onTap: () => setState(() => _selected = TxStatus.flagged), acceptStatus: TxStatus.flagged),
                  _SegmentButton(label: 'Completed', count: completedCount, selected: _selected == TxStatus.completed, onTap: () => setState(() => _selected = TxStatus.completed), acceptStatus: TxStatus.completed),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Sorting by: $_sortField ${_isAscending ? '↑' : '↓'}",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.sort),
                    onSelected: (value) {
                      setState(() {
                        if (value == "Ascending" || value == "Descending") {
                          _isAscending = value == "Ascending";
                        } else {
                          _sortField = value;
                        }
                      });
                    },
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(value: "Name", child: Text("Name")),
                      const PopupMenuItem(value: "Amount", child: Text("Amount")),
                      const PopupMenuItem(value: "Date", child: Text("Date")),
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
              const SizedBox(height: 12),
              Expanded(
                child: _buildTransactionList(context, txCtrl),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionList(BuildContext context, TransactionController txCtrl) {
    List<TransactionModel> list = txCtrl.byStatus(_selected);
    final searchQuery = _searchCtrl.text.trim().toLowerCase();
    if (searchQuery.isNotEmpty) {
      list = list.where((tx) => tx.name.toLowerCase().contains(searchQuery)).toList();
    }
    list.sort((a, b) {
      int cmp = 0;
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

    return list.isEmpty
        ? Center(child: Text('No transactions', style: Theme.of(context).textTheme.bodyLarge))
        : ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (ctx, i) {
              final tx = list[i];
              return LongPressDraggable<TransactionModel>(
                key: ValueKey(tx.id + '_draggable'),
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
                childWhenDragging: Opacity(
                  opacity: 0.4,
                  child: TransactionCard(tx: tx),
                ),
                child: TransactionCard(tx: tx),
              );
            },
          );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final TxStatus acceptStatus;

  const _SegmentButton({required this.label, required this.count, required this.selected, required this.onTap, required this.acceptStatus});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final bg = selected ? color : Theme.of(context).colorScheme.surface;
    final textColor = selected ? Theme.of(context).colorScheme.onPrimary : null;

    return DragTarget<TransactionModel>(
      onWillAcceptWithDetails: (d) => d.data.status != acceptStatus,
      onAcceptWithDetails: (d) => context.read<TransactionController>().move(d.data, acceptStatus),
      builder: (ctx, candidateData, rejectedData) {
        bool isHovering = candidateData.isNotEmpty;

        return InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
            decoration: BoxDecoration(
              color: isHovering ? color.withOpacity(0.3) : bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: selected ? color : Theme.of(context).dividerColor),
              boxShadow: selected || isHovering ? [BoxShadow(color: color.withOpacity(0.12), blurRadius: 6, offset: const Offset(0, 4))] : null,
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(label, style: TextStyle(color: textColor)),
              const SizedBox(width: 8),
              CircleAvatar(radius: 12, backgroundColor: selected ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.primaryContainer, child: Text('$count', style: TextStyle(fontSize: 12, color: selected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onPrimaryContainer))),
            ]),
          ),
        );
      },
    );
  }
}
