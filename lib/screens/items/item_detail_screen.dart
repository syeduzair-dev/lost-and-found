import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:photo_view/photo_view.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/items_service.dart';
import '../../widgets/widgets.dart';
import '../../main.dart';

class ItemDetailScreen extends StatefulWidget {
  final String itemId;

  const ItemDetailScreen({super.key, required this.itemId});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  final ItemsService _service = ItemsService();
  late PageController _pageController;
  final ValueNotifier<int> _imageIndexNotifier = ValueNotifier(0);
  int get _currentImageIndex => _imageIndexNotifier.value;

  @override
  void initState() {
    super.initState();
    _service.incrementViews(widget.itemId);
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _imageIndexNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ItemModel?>(
      stream: _service.getItemStream(widget.itemId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final item = snapshot.data;
        if (item == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
                emoji: '😔',
                title: 'Item not found',
                subtitle: 'This item may have been removed'),
          );
        }
        return _buildContent(context, item);
      },
    );
  }

  Widget _buildContent(BuildContext context, ItemModel item) {
    final auth = context.watch<AppAuthProvider>();
    final isOwner = auth.userId == item.postedById;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    size: 16, color: Color(0xFF0F172A)),
              ),
              onPressed: () => context.go('/home'),
            ),
            actions: [
              if (isOwner)
                PopupMenuButton(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.more_vert_rounded,
                        size: 16, color: Color(0xFF0F172A)),
                  ),
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete',
                            style: TextStyle(color: Colors.red))),
                    const PopupMenuItem(
                        value: 'resolve', child: Text('Mark as Resolved')),
                  ],
                  onSelected: (val) => _handleOwnerAction(context, item, val),
                ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _buildImageViewer(item),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          child: Text(item.title,
                              style: const TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.w800))),
                      const SizedBox(width: 8),
                      StatusBadge(status: item.status),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          size: 14, color: Color(0xFF94A3B8)),
                      const SizedBox(width: 4),
                      Expanded(
                          child: Text(item.location,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF475569)))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _InfoBox(
                    title: 'Description',
                    child: Text(item.description,
                        style: const TextStyle(fontSize: 14, height: 1.6)),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                          child: _InfoTile(
                              label: 'Category',
                              value:
                                  '${item.categoryEmoji} ${item.categoryLabel}')),
                      const SizedBox(width: 10),
                      Expanded(
                          child: _InfoTile(
                              label: 'Posted',
                              value: timeago.format(item.createdAt))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.visibility,
                          size: 14, color: Color(0xFF94A3B8)),
                      const SizedBox(width: 4),
                      Text('${item.viewsCount} views',
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF94A3B8))),
                      const SizedBox(width: 12),
                      const Icon(Icons.assignment,
                          size: 14, color: Color(0xFF94A3B8)),
                      const SizedBox(width: 4),
                      Text('${item.claimsCount} claims',
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF94A3B8))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildPostedBy(context, item, auth),
                  const SizedBox(height: 20),
                  if (!isOwner) ...[
                    ElevatedButton.icon(
                      onPressed: () => context.go('/claim/${item.id}'),
                      icon: const Icon(Icons.back_hand_rounded),
                      label: const Text('Claim This Item'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => _openChat(context, item, auth),
                      icon: const Icon(Icons.chat_bubble_rounded),
                      label: const Text('Contact Owner'),
                    ),
                  ],
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageViewer(ItemModel item) {
    if (item.imageUrls.isEmpty) {
      return Container(
        color: const Color(0xFFE8EFF7),
        child: Center(
            child:
                Text(item.categoryEmoji, style: const TextStyle(fontSize: 72))),
      );
    }
    return Stack(
      children: [
        PageView.builder(
          key: ValueKey(item.id),
          controller: _pageController,
          itemCount: item.imageUrls.length,
          onPageChanged: (i) {
            _imageIndexNotifier.value = i;
          },
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => _openPhotoView(context, item.imageUrls[i]),
            child: CachedNetworkImage(
              imageUrl: item.imageUrls[i],
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: const Color(0xFFE8EFF7)),
              errorWidget: (_, __, ___) => Container(
                color: const Color(0xFFE8EFF7),
                child: Center(child: Text(item.categoryEmoji)),
              ),
            ),
          ),
        ),
        if (item.imageUrls.length > 1)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: ValueListenableBuilder<int>(
              valueListenable: _imageIndexNotifier,
              builder: (_, currentIndex, __) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    item.imageUrls.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: currentIndex == i ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: currentIndex == i
                            ? Colors.white
                            : Colors.white.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildPostedBy(
      BuildContext context, ItemModel item, AppAuthProvider auth) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          AvatarCircle(
              imageUrl: item.postedByPhoto,
              name: item.postedByName,
              size: 42,
              fontSize: 14),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.postedByName,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const Text('CS Dept · Active',
                    style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
              ],
            ),
          ),
          if (auth.userId != item.postedById)
            GestureDetector(
              onTap: () => _openChat(context, item, auth),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Message',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openChat(
      BuildContext context, ItemModel item, AppAuthProvider auth) async {
    if (auth.userId == null) return;
    final chatProvider = context.read<ChatProvider>();
    final chatId = await chatProvider.getOrCreateChat(
      userId1: auth.userId!,
      user1Name: auth.userProfile?.name ?? '',
      userId2: item.postedById,
      user2Name: item.postedByName,
      itemId: item.id,
      itemTitle: item.title,
    );
    if (context.mounted) {
      context.go('/chat/$chatId',
          extra: {'name': item.postedByName, 'userId': item.postedById});
    }
  }

  void _openPhotoView(BuildContext context, String url) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
            backgroundColor: Colors.black, foregroundColor: Colors.white),
        body: PhotoView(imageProvider: CachedNetworkImageProvider(url)),
      ),
    ));
  }

  void _handleOwnerAction(
      BuildContext context, ItemModel item, String action) async {
    final itemsProvider = context.read<ItemsProvider>();
    if (action == 'edit') {
      context.go('/edit-item/${item.id}'); // 👈 ADD THIS
    }
    if (action == 'delete') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Delete Item'),
          content: const Text('Are you sure you want to delete this post?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (confirm == true) {
        if (!context.mounted) return;

        // 1. Pehle redirect
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            context.go('/home');
          }
        });

        // 2. Phir delete
        await itemsProvider.deleteItem(item.id);
      }
    } else if (action == 'resolve') {
      final auth = context.read<AppAuthProvider>();
      await ItemsService().markResolved(item.id, auth.userId!);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Item marked as resolved!')));
      }
    }
  }
}

class _InfoBox extends StatelessWidget {
  final String title;
  final Widget child;
  const _InfoBox({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF475569))),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryBlue)),
        ],
      ),
    );
  }
}
