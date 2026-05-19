import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_found_campus/widgets/app_drawer.dart';
import 'package:provider/provider.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';
import '../../widgets/widgets.dart';
// import '../../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  @override
  void initState() {
    super.initState();

    final auth = context.read<AppAuthProvider>();

    if (auth.userId != null) {
      context.read<NotificationsProvider>()
          .startListening(auth.userId!);
    }
  }

  @override

  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final items = context.watch<ItemsProvider>();
    final notifications = context.watch<NotificationsProvider>();

    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Scaffold(
       drawer: const AppDrawer(), 
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _buildTopBar(context, auth, notifications, greeting),
            ),
            SliverToBoxAdapter(child: _buildSearchBar(context)),
            SliverToBoxAdapter(child: _buildCategories(context, items)),
            SliverToBoxAdapter(child: _buildFilterChips(context, items)),
            SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Recent Posts',
                actionLabel: 'See all',
                onAction: () => context.go('/items'),
              ),
            ),
            _buildItemsList(context, items),
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
    );
  }
}
  Widget _buildTopBar(BuildContext context, AppAuthProvider auth, NotificationsProvider notifications, String greeting) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$greeting 👋', style: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500)),
                const Text('Find Your Items', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          // Builder ensures Scaffold.of resolves to the MainShell Scaffold
          Builder(
            builder: (ctx) => GestureDetector(
              onTap: () =>  Scaffold.of(ctx).openDrawer(),
              child: Container(
                width: 38, height: 38,
                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.menu_rounded, size: 20),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => context.go('/notifications'),
            child: Stack(
              children: [
                Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.notifications_rounded, size: 20),
                ),
                if (notifications.unreadCount > 0)
                  Positioned(
                    right: 6, top: 6,
                    child: Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: GestureDetector(
        onTap: () => context.go('/search'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 20),
              const SizedBox(width: 8),
              Text('Search lost or found items...', style: TextStyle(color: Colors.grey[400], fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategories(BuildContext context, ItemsProvider items) {
    final categories = [
      ('📚', 'Books', ItemCategory.books, const Color(0xFFEFF6FF)),
      ('💻', 'Electronics', ItemCategory.electronics, const Color(0xFFF0FDF4)),
      ('🎒', 'Bags', ItemCategory.bags, const Color(0xFFFFF7ED)),
      ('🪪', 'ID Cards', ItemCategory.idCards, const Color(0xFFFDF4FF)),
      ('🔑', 'Keys', ItemCategory.keys, const Color(0xFFFEF2F2)),
      ('📱', 'Phones', ItemCategory.phones, const Color(0xFFF0F9FF)),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 0, 0),
      child: SizedBox(
        height: 80,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, i) {
            final (emoji, label, category, bg) = categories[i];
            return CategoryChip(
              emoji: emoji,
              label: label,
              isSelected: items.categoryFilter == category,
              bgColor: bg,
              onTap: () {
                if (items.categoryFilter == category) {
                  items.setCategoryFilter(null);
                } else {
                  items.setCategoryFilter(category);
                }
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, ItemsProvider items) {
  // Brand Color for 'All' matching your SMIU Green theme
  const Color brandGreen = Color(0xFF0D6B4D); 

  return Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Container(
      padding: const EdgeInsets.all(4), // Inner padding for the capsule container
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9), // Sleek grey background for the full row
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          // All Items Tab
          Expanded(
            flex: 1, // Balanced equally for a cohesive look
            child: _FilterChip(
              label: 'All Items',
              isSelected: items.statusFilter == null,
              onTap: () => items.setStatusFilter(null),
              color: brandGreen, // Using your professional campus green here
            ),
          ),
          const SizedBox(width: 5),
          // Lost Items Tab
          Expanded(
            flex: 1,
            child: _FilterChip(
              label: 'Lost',
              isSelected: items.statusFilter == ItemStatus.lost,
              onTap: () => items.setStatusFilter(ItemStatus.lost),
              color: const Color(0xFFDC2626), // Sharp red text/active bg
              bg: const Color(0xFFFEF2F2),    // Pastel red inactive surface
            ),
          ),
          const SizedBox(width: 5),
          // Found Items Tab
          Expanded(
            flex: 1,
            child: _FilterChip(
              label: 'Found',
              isSelected: items.statusFilter == ItemStatus.found,
              onTap: () => items.setStatusFilter(ItemStatus.found),
              color: const Color(0xFF16A34A), // Sharp green text/active bg
              bg: const Color(0xFFF0FDF4),    // Pastel green inactive surface
            ),
          ),
        ],
      ),
    ),
  );
}
  Widget _buildItemsList(BuildContext context, ItemsProvider items) {
    if (items.isLoading) {
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, __) => const Padding(padding: EdgeInsets.only(bottom: 10), child: ShimmerItemCard()),
            childCount: 4,
          ),
        ),
      );
    }

    if (items.items.isEmpty) {
      return const SliverFillRemaining(
        child: EmptyState(
          emoji: '🔍',
          title: 'No items found',
          subtitle: 'Be the first to post a lost or found item',
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ItemCard(
              item: items.items[index],
              onTap: () => context.go('/item/${items.items[index].id}'),
            ),
          ),
          childCount: items.items.length,
        ),
      ),
    );
  }


class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;
  final Color? bg;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.color,
    this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : (bg ?? const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : color,
          ),
        ),
      ),
    );
  }
}
