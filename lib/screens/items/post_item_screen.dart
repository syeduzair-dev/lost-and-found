import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';
import '../../main.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../services/items_service.dart';

class _TypeCard extends StatelessWidget {
  final String emoji;
  final String label;
  final bool isSelected;
  final Color selectedColor;
  final Color selectedBg;
  final VoidCallback onTap;

  const _TypeCard({
    required this.emoji,
    required this.label,
    required this.isSelected,
    required this.selectedColor,
    required this.selectedBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: isSelected ? selectedColor : const Color(0xFFE2E8F0),
              width: 2),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color:
                        isSelected ? selectedColor : const Color(0xFF475569))),
          ],
        ),
      ),
    );
  }
}

class PostItemScreen extends StatefulWidget {
  final ItemModel? editItem;
  const PostItemScreen({super.key, this.editItem});

  @override
  State<PostItemScreen> createState() => _PostItemScreenState();
}

class _PostItemScreenState extends State<PostItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _picker = ImagePicker();

  ItemStatus _selectedStatus = ItemStatus.lost;
  ItemCategory _selectedCategory = ItemCategory.other;
  List<File> _selectedImages = [];
  List<String> _existingImages = [];
  bool _isSubmitting = false;
  bool _useMapSelection = true; // ✅ yahan add karo
  double? _lat;
  double? _lng;

  @override
  void initState() {
    super.initState();

    if (widget.editItem != null) {
      _titleCtrl.text = widget.editItem!.title;
      _descCtrl.text = widget.editItem!.description;
      _locationCtrl.text = widget.editItem!.location;

      _selectedStatus = widget.editItem!.status;
      _selectedCategory = widget.editItem!.category;

      _existingImages = widget.editItem!.imageUrls;

      _lat = widget.editItem!.lat;
      _lng = widget.editItem!.lng;

      // OPTIONAL:
      // agar pehle manual location thi to manual mode open karo
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  // Future<void> _pickImages() async {
  //   final picked =
  //       await _picker.pickMultiImage(imageQuality: 80, maxWidth: 1200);
  //   setState(() {
  //     _selectedImages = picked.map((e) => File(e.path)).toList();
  //   });
  // }
  Future<File> _compressImage(File file) async {
    final dir = await getTemporaryDirectory();
    final targetPath = p.join(
      dir.path,
      "compressed_${DateTime.now().millisecondsSinceEpoch}.jpg",
    );

    final result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: 60,
      minWidth: 800,
      minHeight: 800,
      format: CompressFormat.jpeg,
    );

    return File(result!.path);
  }

  Future<void> _pickImages() async {
    final picked = await _picker.pickMultiImage(
      imageQuality: 70,
      maxWidth: 1200,
    );

    if (picked.isEmpty) return;

    List<File> compressedImages = [];

    for (var img in picked) {
      final file = File(img.path);
      final compressed = await _compressImage(file);
      compressedImages.add(compressed);
    }

    setState(() {
      _selectedImages.addAll(compressedImages);
    });
  }

  // Future<void> _submit() async {
  //   if (_isSubmitting) return;

  //   if (!_formKey.currentState!.validate()) return;

  //   final auth = context.read<AppAuthProvider>();

  //   if (auth.userId == null) return;

  //   // At least 1 image required
  //   if (_selectedImages.isEmpty && _existingImages.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('Please select at least one image'),
  //       ),
  //     );
  //     return;
  //   }

  //   setState(() {
  //     _isSubmitting = true;
  //   });

  //   try {
  //     final itemsService = ItemsService();

  //     // =========================================================
  //     // EDIT MODE
  //     // =========================================================
  //     if (widget.editItem != null) {
  //       // Upload NEW images
  //       List<String> newImageUrls = [];

  //       for (final image in _selectedImages) {
  //         final url = await itemsService.uploadImageToCloudinary(image);

  //         newImageUrls.add(url);
  //       }

  //       // Combine OLD + NEW
  //       final allImages = [
  //         ..._existingImages,
  //         ...newImageUrls,
  //       ];

  //       await itemsService.updateItem(
  //         widget.editItem!.id,
  //         {
  //           'title': _titleCtrl.text.trim(),
  //           'description': _descCtrl.text.trim(),
  //           'status': _selectedStatus.name,
  //           'category': _selectedCategory.name,
  //           'location': _locationCtrl.text.trim(),
  //           'imageUrls': allImages,
  //         },
  //       );

  //       if (!mounted) return;

  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text('Item updated successfully 🎉'),
  //           backgroundColor: Colors.green,
  //         ),
  //       );

  //       context.go('/item/${widget.editItem!.id}');
  //     }

  //     // =========================================================
  //     // CREATE NEW ITEM
  //     // =========================================================
  //     else {
  //       final item = ItemModel(
  //         id: '',
  //         title: _titleCtrl.text.trim(),
  //         description: _descCtrl.text.trim(),
  //         status: _selectedStatus,
  //         category: _selectedCategory,
  //         location: _locationCtrl.text.trim(),
  //         postedById: auth.userId!,
  //         postedByName: auth.userProfile?.name ?? '',
  //         postedByPhoto: auth.userProfile?.photoUrl,
  //         createdAt: DateTime.now(),
  //       );

  //       final itemsProvider = context.read<ItemsProvider>();

  //       final id = await itemsProvider.postItem(
  //         item,
  //         _selectedImages,
  //       );

  //       if (!mounted) return;

  //       if (id != null) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           const SnackBar(
  //             content: Text('Item posted successfully 🎉'),
  //             backgroundColor: Colors.green,
  //           ),
  //         );

  //         context.go('/item/$id');
  //       }
  //     }
  //   } catch (e) {
  //     debugPrint('ERROR: $e');

  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Error: $e'),
  //           backgroundColor: Colors.red,
  //         ),
  //       );
  //     }
  //   } finally {
  //     if (mounted) {
  //       setState(() {
  //         _isSubmitting = false;
  //       });
  //     }
  //   }
  // }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AppAuthProvider>();
    if (auth.userId == null) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final itemsService = ItemsService();

      // ================= IMAGE VALIDATION (FIXED) =================

      // ❗ FOUND = compulsory image
      if (_selectedStatus == ItemStatus.found) {
        if (_selectedImages.isEmpty && _existingImages.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Found items require at least one image'),
              backgroundColor: Colors.red,
            ),
          );
          setState(() => _isSubmitting = false);
          return;
        }
      }

      // 🔵 LOST = optional (no validation)

      // =========================================================
      // EDIT MODE
      // =========================================================
      if (widget.editItem != null) {
        List<String> newImageUrls = [];

        for (final image in _selectedImages) {
          final url = await itemsService.uploadImageToCloudinary(image);
          newImageUrls.add(url);
        }

        final allImages = [
          ..._existingImages,
          ...newImageUrls,
        ];

        await itemsService.updateItem(
          widget.editItem!.id,
          {
            'title': _titleCtrl.text.trim(),
            'description': _descCtrl.text.trim(),
            'status': _selectedStatus.name,
            'category': _selectedCategory.name,
            'location': _locationCtrl.text.trim(),
            'imageUrls': allImages,
            'lat': _lat,
            'lng': _lng,
          },
        );

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Item updated successfully 🎉'),
            backgroundColor: Colors.green,
          ),
        );

        context.go('/item/${widget.editItem!.id}');
      }

      // =========================================================
      // CREATE MODE
      // =========================================================
      else {
        final item = ItemModel(
          id: '',
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          status: _selectedStatus,
          category: _selectedCategory,
          location: _locationCtrl.text.trim(),
          postedById: auth.userId!,
          postedByName: auth.userProfile?.name ?? '',
          postedByPhoto: auth.userProfile?.photoUrl,
          createdAt: DateTime.now(),
          lat: _lat,
          lng: _lng,
        );

        final itemsProvider = context.read<ItemsProvider>();

        final id = await itemsProvider.postItem(
          item,
          _selectedImages,
        );

        if (!mounted) return;

        if (id != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Item posted successfully 🎉'),
              backgroundColor: Colors.green,
            ),
          );

          context.go('/item/$id');
        }
      }
    } catch (e) {
      debugPrint('ERROR: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _pickLocationFromMap() async {
    final result = await context.push('/map-picker') as Map<String, dynamic>?;

    if (result != null) {
      setState(() {
        _locationCtrl.text = result['address'];
        _lat = result['lat'];
        _lng = result['lng'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => context.go('/home')),
        title: const Text('Post an Item'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTypeSelector(),
              const SizedBox(height: 16),
              AppTextField(
                controller: _titleCtrl,
                label: 'Item Title',
                hint: 'e.g. Blue Calculus Book',
                validator: (v) => v!.isEmpty ? 'Enter item title' : null,
              ),
              const SizedBox(height: 14),
              AppTextField(
                controller: _descCtrl,
                label: 'Description',
                hint: 'Describe the item in detail...',
                maxLines: 4,
                validator: (v) => v!.isEmpty ? 'Enter description' : null,
              ),
              const SizedBox(height: 14),
              _buildCategorySelector(),
              const SizedBox(height: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Location Details',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Toggle Buttons
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _useMapSelection = true;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: _useMapSelection
                                    ? AppTheme.primaryBlue
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'MAP SELECTION',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _useMapSelection
                                      ? Colors.white
                                      : const Color(0xFF475569),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _useMapSelection = false;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: !_useMapSelection
                                    ? AppTheme.primaryBlue
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'MANUAL ENTRY',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: !_useMapSelection
                                      ? Colors.white
                                      : const Color(0xFF475569),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // MAP MODE
                  // MAP MODE
                  if (_useMapSelection)
                    Column(
                      children: [
                        GestureDetector(
                          onTap: _pickLocationFromMap,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.map_rounded,
                                  color: AppTheme.primaryBlue,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _locationCtrl.text.isEmpty
                                        ? 'Tap to select location from map'
                                        : _locationCtrl.text,
                                    style: TextStyle(
                                      color: _locationCtrl.text.isEmpty
                                          ? const Color(0xFF94A3B8)
                                          : const Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // ✅ Selected location text field
                        AppTextField(
                          controller: _locationCtrl,
                          label: 'Selected Location',
                          hint: 'Map selected location',
                          readOnly: true,
                          validator: (v) => v == null || v.isEmpty
                              ? 'Select location from map'
                              : null,
                        ),
                      ],
                    )

// MANUAL MODE
                  else
                    AppTextField(
                      controller: _locationCtrl,
                      label: 'Manual Location',
                      hint: 'Enter location manually',
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Enter location' : null,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              _buildImagePicker(),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                            SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2)),
                            SizedBox(width: 10),
                            Text('Uploading...'),
                          ])
                    : const Text('Submit Post'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Row(
      children: [
        Expanded(
            child: _TypeCard(
          emoji: '😢',
          label: 'I Lost',
          isSelected: _selectedStatus == ItemStatus.lost,
          selectedColor: Colors.red,
          selectedBg: const Color(0xFFFEF2F2),
          onTap: () => setState(() => _selectedStatus = ItemStatus.lost),
        )),
        const SizedBox(width: 10),
        Expanded(
            child: _TypeCard(
          emoji: '🎉',
          label: 'I Found',
          isSelected: _selectedStatus == ItemStatus.found,
          selectedColor: const Color(0xFF16A34A),
          selectedBg: const Color(0xFFF0FDF4),
          onTap: () => setState(() => _selectedStatus = ItemStatus.found),
        )),
      ],
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Category',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475569))),
        const SizedBox(height: 8),
        DropdownButtonFormField<ItemCategory>(
          value: _selectedCategory,
          decoration: const InputDecoration(),
          items: ItemCategory.values.map((cat) {
            final item = ItemModel(
                id: '',
                title: '',
                description: '',
                status: ItemStatus.lost,
                category: cat,
                location: '',
                postedById: '',
                postedByName: '',
                createdAt: DateTime.now());
            return DropdownMenuItem(
                value: cat,
                child: Text('${item.categoryEmoji} ${item.categoryLabel}'));
          }).toList(),
          onChanged: (v) => setState(() => _selectedCategory = v!),
        ),
      ],
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upload Images',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 8),

        // ================= EXISTING IMAGES (EDIT MODE) =================
        if (_existingImages.isNotEmpty)
          Column(
            children: [
              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _existingImages.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            _existingImages[i],
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),

                        // ❌ DELETE EXISTING IMAGE
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _existingImages.removeAt(i);
                              });
                            },
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),

        // ================= NEW IMAGES =================
        if (_selectedImages.isEmpty)
          GestureDetector(
            onTap: _pickImages,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE2E8F0), width: 2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Column(
                children: [
                  Text('📷', style: TextStyle(fontSize: 32)),
                  SizedBox(height: 8),
                  Text(
                    'Tap to upload photos',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                  ),
                  Text(
                    'JPG, PNG up to 5MB each',
                    style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 11),
                  ),
                ],
              ),
            ),
          )
        else
          Column(
            children: [
              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedImages.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    if (i == _selectedImages.length) {
                      return GestureDetector(
                        onTap: _pickImages,
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFFE2E8F0),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.add_photo_alternate_rounded,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      );
                    }

                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            _selectedImages[i],
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),

                        // ❌ DELETE NEW IMAGE
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedImages.removeAt(i);
                              });
                            },
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
      ],
    );
  }
}
