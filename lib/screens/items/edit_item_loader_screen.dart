import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/items_service.dart';
import 'post_item_screen.dart';

class EditItemLoaderScreen extends StatelessWidget {
  final String itemId;

  const EditItemLoaderScreen({
    super.key,
    required this.itemId,
  });

  @override
  Widget build(BuildContext context) {
    final service = ItemsService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Item'),
      ),
      body: StreamBuilder<ItemModel?>(
        stream: service.getItemStream(itemId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text('Item not found 😔'),
            );
          }

          final item = snapshot.data!;

          return PostItemScreen(editItem: item);
        },
      ),
    );
  }
}