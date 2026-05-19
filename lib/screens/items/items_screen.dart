import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';
import '../../main.dart';

class ItemsScreen extends StatefulWidget {
  final ItemStatus? initialStatus;
  const ItemsScreen({super.key, this.initialStatus});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialStatus != null) {
        context.read<ItemsProvider>().setStatusFilter(widget.initialStatus);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<ItemsProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.go('/home'),
        ),
        title: const Text('All Items'),
        actions: [
          if (items.statusFilter != null || items.categoryFilter != null)
            TextButton(
              onPressed: items.clearFilters,
              child: const Text('Clear', style: TextStyle(color: AppTheme.primaryBlue)),
            ),
        ],
      ),
      body: Column(
        children: [
          _FilterBar(itemsProvider: items),
          Expanded(
            child: items.isLoading
                ? ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: 6,
                    itemBuilder: (_, __) => const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: ShimmerItemCard(),
                    ),
                  )
                : items.items.isEmpty
                    ? EmptyState(
                        emoji: '🔍',
                        title: 'No items found',
                        subtitle: 'Try adjusting your filters',
                        actionLabel: 'Clear filters',
                        onAction: items.clearFilters,
                      )
                    : RefreshIndicator(
                        onRefresh: () async => items.startListening(),
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: items.items.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, i) => ItemCard(
                            item: items.items[i],
                            onTap: () => context.go('/item/${items.items[i].id}'),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final ItemsProvider itemsProvider;
  const _FilterBar({required this.itemsProvider});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _StatusChip(label: 'All',   status: null,              current: itemsProvider.statusFilter, onTap: () => itemsProvider.setStatusFilter(null)),
                const SizedBox(width: 8),
                _StatusChip(label: 'Lost',  status: ItemStatus.lost,   current: itemsProvider.statusFilter, onTap: () => itemsProvider.setStatusFilter(ItemStatus.lost)),
                const SizedBox(width: 8),
                _StatusChip(label: 'Found', status: ItemStatus.found,  current: itemsProvider.statusFilter, onTap: () => itemsProvider.setStatusFilter(ItemStatus.found)),
                const SizedBox(width: 8),
                _StatusChip(label: 'Resolved', status: ItemStatus.resolved, current: itemsProvider.statusFilter, onTap: () => itemsProvider.setStatusFilter(ItemStatus.resolved)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Category chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ItemCategory.values.map((cat) {
                final dummy = ItemModel(id: '', title: '', description: '', status: ItemStatus.lost, category: cat, location: '', postedById: '', postedByName: '', createdAt: DateTime.now());
                final selected = itemsProvider.categoryFilter == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => itemsProvider.setCategoryFilter(selected ? null : cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primaryBlue : const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${dummy.categoryEmoji} ${dummy.categoryLabel}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String      label;
  final ItemStatus? status;
  final ItemStatus? current;
  final VoidCallback onTap;

  const _StatusChip({
    required this.label, required this.status,
    required this.current, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selected = current == status;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryBlue : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}
