import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../../providers/providers.dart';
import '../../widgets/widgets.dart';
import '../../main.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _deptCtrl = TextEditingController();
  final _studentIdCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  File? _newPhoto;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppAuthProvider>().userProfile;
    if (user != null) {
      _nameCtrl.text = user.name;
      _deptCtrl.text = user.department ?? '';
      _studentIdCtrl.text = user.studentId ?? '';
      _phoneCtrl.text = user.phone ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _deptCtrl.dispose();
    _studentIdCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 600,
      );

      if (picked == null) return;

      if (!mounted) return;
      setState(() {
        _newPhoto = File(picked.path);
      });
    } catch (e) {
      debugPrint("Pick image error: $e");
    }
  }

  // Future<String?> _uploadPhoto(String uid) async {
  //   try {
  //     if (_newPhoto == null) return null;

  //     final ref = FirebaseStorage.instance
  //         .ref()
  //         .child('avatars/$uid-${DateTime.now().millisecondsSinceEpoch}.jpg');

  //     final uploadTask = await ref.putFile(
  //       _newPhoto!,
  //       SettableMetadata(contentType: 'image/jpeg'),
  //     );

  //     final url = await uploadTask.ref.getDownloadURL();

  //     debugPrint("UPLOAD SUCCESS: $url");

  //     return url;
  //   } catch (e) {
  //     debugPrint("UPLOAD ERROR: $e");
  //     return null;
  //   }
  // }
  Future<String?> _uploadPhotoToCloudinary(File imageFile) async {
    const cloudName = 'dkocptzvn';
    const uploadPreset = 'lost_found_upload';
    try {
      final url =
          Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");

      final request = http.MultipartRequest("POST", url);

      request.fields['upload_preset'] = uploadPreset;

      request.files.add(
        await http.MultipartFile.fromPath("file", imageFile.path),
      );

      final response = await request.send();
      final resBody = await response.stream.bytesToString();

      final data = json.decode(resBody);

      debugPrint("CLOUDINARY RESPONSE: $data");

      return data['secure_url']; // 🔗 image URL
    } catch (e) {
      debugPrint("CLOUDINARY ERROR: $e");
      return null;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final auth = context.read<AppAuthProvider>();
      final uid = auth.userId;

      if (uid == null) {
        throw Exception("User not logged in");
      }

      String? photoUrl;

      // Upload image if selected
      if (_newPhoto != null) {
        photoUrl = await _uploadPhotoToCloudinary(_newPhoto!);

        if (photoUrl == null) {
          debugPrint("Image upload failed, continuing without image");
        }
      }

      final data = {
        'name': _nameCtrl.text.trim(),
        'department': _deptCtrl.text.trim(),
        'studentId': _studentIdCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
      };

      if (photoUrl != null) {
        data['photoUrl'] = photoUrl;
      }

      await auth.updateProfile(data);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully ✅'),
          backgroundColor: Color(0xFF16A34A),
        ),
      );

      context.go('/profile');
    } catch (e) {
      debugPrint("SAVE ERROR: $e");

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
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final user = auth.userProfile;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.go('/profile'),
        ),
        title: const Text('Edit Profile'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppTheme.primaryBlue),
                  )
                : const Text('Save',
                    style: TextStyle(
                        color: AppTheme.primaryBlue,
                        fontWeight: FontWeight.w700,
                        fontSize: 15)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Avatar picker
              Center(
                child: GestureDetector(
                  onTap: _pickPhoto,
                  child: Stack(
                    children: [
                      _newPhoto != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: Image.file(_newPhoto!,
                                  width: 88, height: 88, fit: BoxFit.cover),
                            )
                          : AvatarCircle(
                              imageUrl: user?.photoUrl,
                              name: user?.name ?? '',
                              size: 88,
                              fontSize: 32,
                            ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt_rounded,
                              size: 14, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Text('Tap to change photo',
                  style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
              const SizedBox(height: 24),

              AppTextField(
                controller: _nameCtrl,
                label: 'Full Name',
                hint: 'Your full name',
                validator: (v) => v!.trim().isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 14),

              // Email (read-only)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Email Address',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569))),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Text(
                      user?.email ?? '',
                      style: const TextStyle(
                          fontSize: 14, color: Color(0xFF94A3B8)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              const Align(
                alignment: Alignment.centerLeft,
                child:  Text(
                  'Student ID',
                
                  style: TextStyle(
                    
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  _studentIdCtrl.text.isEmpty ? 'Not set' : _studentIdCtrl.text,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              AppTextField(
                controller: _deptCtrl,
                label: 'Department',
                hint: 'e.g. Computer Science',
              ),
              const SizedBox(height: 14),

              AppTextField(
                controller: _phoneCtrl,
                label: 'Phone Number',
                hint: '+92 300 1234567',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 28),

              ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                            SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2)),
                            SizedBox(width: 10),
                            Text('Saving...'),
                          ])
                    : const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
