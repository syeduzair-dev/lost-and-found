import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';
import '../../main.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  final _focusNode = FocusNode();
  List<String> _recentSearches = [];
  ItemStatus? _statusFilter;
  ItemCategory? _categoryFilter;

  @override
  void initState() {
    super.initState();
    _loadRecent();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadRecent() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _recentSearches = prefs.getStringList('recent_searches') ?? [];
    });
  }

  Future<void> _saveSearch(String query) async {
    if (query.trim().isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('recent_searches') ?? [];
    list.remove(query);
    list.insert(0, query);
    if (list.length > 8) list.removeLast();
    await prefs.setStringList('recent_searches', list);
    setState(() => _recentSearches = list);
  }

  void _onSearch(String query) {
    if (query.trim().isEmpty) return;
    _saveSearch(query.trim());
    final itemsProvider = context.read<ItemsProvider>();
    itemsProvider.setSearchQuery(query.trim());
    if (_statusFilter != null) itemsProvider.setStatusFilter(_statusFilter);
    if (_categoryFilter != null) itemsProvider.setCategoryFilter(_categoryFilter);
  }

  Future<void> _clearRecent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('recent_searches');
    setState(() => _recentSearches = []);
  }

  @override
  Widget build(BuildContext context) {
    final itemsProvider = context.watch<ItemsProvider>();
    final isSearching = _ctrl.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            itemsProvider.clearFilters();
            context.go('/home');
          },
        ),
        title: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: TextField(
            controller: _ctrl,
            focusNode: _focusNode,
            textInputAction: TextInputAction.search,
            onSubmitted: _onSearch,
            onChanged: (v) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search lost or found items...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _ctrl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        _ctrl.clear();
                        itemsProvider.setSearchQuery('');
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFilterRow(),
          const Divider(height: 1),
          Expanded(
            child: isSearching
                ? _buildResults(itemsProvider)
                : _buildSuggestions(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow() {
    final filters = [
      ('All', null, const Color(0xFF475569)),
      ('Lost', ItemStatus.lost, const Color(0xFFDC2626)),
      ('Found', ItemStatus.found, const Color(0xFF16A34A)),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          ...filters.map((f) {
            final (label, status, color) = f;
            final selected = _statusFilter == status;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () {
                  setState(() => _statusFilter = status);
                  if (_ctrl.text.isNotEmpty) _onSearch(_ctrl.text);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: selected ? color : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : color,
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(width: 4),
          _CategoryDropdown(
            selected: _categoryFilter,
            onChanged: (cat) {
              setState(() => _categoryFilter = cat);
              if (_ctrl.text.isNotEmpty) _onSearch(_ctrl.text);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_recentSearches.isNotEmpty) ...[
          Row(
            children: [
              const Text(
                'Recent Searches',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _clearRecent,
                child: const Text(
                  'Clear',
                  style: TextStyle(fontSize: 12, color: AppTheme.primaryBlue, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _recentSearches.map((q) => GestureDetector(
              onTap: () {
                _ctrl.text = q;
                _onSearch(q);
                setState(() {});
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.history_rounded, size: 14, color: Color(0xFF94A3B8)),
                    const SizedBox(width: 4),
                    Text(q, style: const TextStyle(fontSize: 13, color: Color(0xFF475569))),
                  ],
                ),
              ),
            )).toList(),
          ),
          const SizedBox(height: 24),
        ],
        const Text(
          'Browse by Category',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569)),
        ),
        const SizedBox(height: 12),
        _buildCategoryGrid(),
      ],
    );
  }

  Widget _buildCategoryGrid() {
    final cats = [
      ('📚', 'Books', ItemCategory.books),
      ('💻', 'Electronics', ItemCategory.electronics),
      ('🎒', 'Bags', ItemCategory.bags),
      ('🪪', 'ID Cards', ItemCategory.idCards),
      ('🔑', 'Keys', ItemCategory.keys),
      ('📱', 'Phones', ItemCategory.phones),
    ];
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.3,
      children: cats.map((c) {
        final (emoji, label, cat) = c;
        return GestureDetector(
          onTap: () {
            setState(() {
              _categoryFilter = cat;
              _ctrl.text = label;
            });
            _onSearch(label);
          },
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 26)),
                const SizedBox(height: 4),
                Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildResults(ItemsProvider itemsProvider) {
    final results = itemsProvider.items;

    if (itemsProvider.isLoading) {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        itemBuilder: (_, __) => const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: ShimmerItemCard(),
        ),
      );
    }

    if (results.isEmpty) {
      return EmptyState(
        emoji: '🔍',
        title: 'No results found',
        subtitle: 'Try different keywords or remove filters',
        actionLabel: 'Clear Filters',
        onAction: () {
          setState(() {
            _statusFilter = null;
            _categoryFilter = null;
          });
          itemsProvider.clearFilters();
          _ctrl.clear();
        },
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) => ItemCard(
        item: results[i],
        onTap: () {
          _saveSearch(_ctrl.text.trim());
          context.go('/item/${results[i].id}');
        },
      ),
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  final ItemCategory? selected;
  final ValueChanged<ItemCategory?> onChanged;

  const _CategoryDropdown({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: selected != null ? AppTheme.primaryBlue : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButton<ItemCategory?>(
        value: selected,
        isDense: true,
        underline: const SizedBox(),
        dropdownColor: Colors.white,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: selected != null ? Colors.white : const Color(0xFF475569),
          fontFamily: 'DM Sans',
        ),
        hint: Text(
          'Category',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected != null ? Colors.white : const Color(0xFF475569),
          ),
        ),
        icon: Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: selected != null ? Colors.white : const Color(0xFF94A3B8)),
        items: [
          const DropdownMenuItem(value: null, child: Text('All Categories')),
          ...ItemCategory.values.map((cat) {
            final dummy = ItemModel(id: '', title: '', description: '', status: ItemStatus.lost, category: cat, location: '', postedById: '', postedByName: '', createdAt: DateTime.now());
            return DropdownMenuItem(value: cat, child: Text('${dummy.categoryEmoji} ${dummy.categoryLabel}'));
          }),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
