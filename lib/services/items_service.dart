import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import '../models/models.dart';

class ItemsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _items => _firestore.collection('items');

  Future<String> uploadImageToCloudinary(
  File imageFile,
) async {
  return await _uploadImageToCloudinary(imageFile);
}

  // ============================================================
  // GET ITEMS STREAM
  // ============================================================

  Stream<List<ItemModel>> getItemsStream({
    ItemStatus? statusFilter,
    ItemCategory? categoryFilter,
    String? searchQuery,
  }) {
    Query query = _items
        .where('isApproved', isEqualTo: true)
        .orderBy('createdAt', descending: true);

    if (statusFilter != null) {
      query = query.where('status', isEqualTo: statusFilter.name);
    }

    if (categoryFilter != null) {
      query = query.where('category', isEqualTo: categoryFilter.name);
    }

    return query.snapshots().map((snapshot) {
      var items = snapshot.docs
          .map((doc) => ItemModel.fromFirestore(doc))
          .toList();

      if (searchQuery != null && searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();

        items = items.where((item) {
          return item.title.toLowerCase().contains(q) ||
              item.description.toLowerCase().contains(q) ||
              item.location.toLowerCase().contains(q);
        }).toList();
      }

      return items;
    });
  }

  // ============================================================
  // GET SINGLE ITEM
  // ============================================================

  Future<ItemModel?> getItem(String itemId) async {
    final doc = await _items.doc(itemId).get();

    if (doc.exists) {
      return ItemModel.fromFirestore(doc);
    }

    return null;
  }

  // ============================================================
  // STREAM SINGLE ITEM
  // ============================================================

  Stream<ItemModel?> getItemStream(String itemId) {
    return _items.doc(itemId).snapshots().map(
          (doc) =>
              doc.exists ? ItemModel.fromFirestore(doc) : null,
        );
  }

  // ============================================================
  // USER ITEMS
  // ============================================================

  Stream<List<ItemModel>> getUserItems(String userId) {
    return _items
        .where('postedById', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ItemModel.fromFirestore(doc))
              .toList(),
        );
  }

  // ============================================================
  // POST ITEM
  // ============================================================

  Future<String> postItem(
    ItemModel item,
    List<File> images,
  ) async {
    final docRef = _items.doc();

    List<String> imageUrls = [];

    for (int i = 0; i < images.length; i++) {
      final imageUrl = await _uploadImageToCloudinary(images[i]);

      imageUrls.add(imageUrl);
    }

    final itemWithImages = ItemModel(
      id: docRef.id,
      title: item.title,
      description: item.description,
      status: item.status,
      category: item.category,
      location: item.location,
      imageUrls: imageUrls,
      postedById: item.postedById,
      postedByName: item.postedByName,
      postedByPhoto: item.postedByPhoto,
      createdAt: DateTime.now(),
    );

    await docRef.set(itemWithImages.toMap());

    await _firestore
        .collection('users')
        .doc(item.postedById)
        .update({
      'postsCount': FieldValue.increment(1),
    });

    return docRef.id;
  }

  // ============================================================
  // UPDATE ITEM
  // ============================================================

  Future<void> updateItem(
    String itemId,
    Map<String, dynamic> data,
  ) async {
    await _items.doc(itemId).update({
      ...data,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  // ============================================================
  // DELETE ITEM
  // ============================================================

  Future<void> deleteItem(String itemId) async {
    final item = await getItem(itemId);

    if (item == null) return;

    await _items.doc(itemId).delete();

    await _firestore
        .collection('users')
        .doc(item.postedById)
        .update({
      'postsCount': FieldValue.increment(-1),
    });
  }

  // ============================================================
  // INCREMENT VIEWS
  // ============================================================

  Future<void> incrementViews(String itemId) async {
    await _items.doc(itemId).update({
      'viewsCount': FieldValue.increment(1),
    });
  }

  // ============================================================
  // MARK RESOLVED
  // ============================================================

  Future<void> markResolved(
    String itemId,
    String ownerId,
  ) async {
    await _items.doc(itemId).update({
      'status': ItemStatus.resolved.name,
    });

    await _firestore
        .collection('users')
        .doc(ownerId)
        .update({
      'resolvedCount': FieldValue.increment(1),
    });
  }

  // ============================================================
  // CLOUDINARY IMAGE UPLOAD
  // ============================================================

  Future<String> _uploadImageToCloudinary(
    File imageFile,
  ) async {

    const cloudName = 'dkocptzvn';
    const uploadPreset = 'lost_found_upload';

    final url = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    final request = http.MultipartRequest(
      'POST',
      url,
    );

    request.fields['upload_preset'] = uploadPreset;

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
      ),
    );

    final response = await request.send();

    if (response.statusCode == 200) {

      final responseData =
          await response.stream.bytesToString();

      final data = json.decode(responseData);

      return data['secure_url'];
    } else {
      throw Exception(
        'Cloudinary upload failed',
      );
    }
  }
}