import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_found_campus/providers/providers.dart';
import 'package:provider/provider.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _studentId = TextEditingController();
  final _dept = TextEditingController();
  final _password = TextEditingController();

  bool loading = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AppAuthProvider>();

    setState(() => loading = true);

    final ok = await auth.completeProfile(
      studentId: _studentId.text.trim(),
      department: _dept.text.trim(),
      password: _password.text,
    );

    setState(() => loading = false);

    if (ok && mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Complete Profile")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _studentId,
                decoration: const InputDecoration(labelText: "Student ID"),
              ),
              TextFormField(
                controller: _dept,
                decoration: const InputDecoration(labelText: "Department"),
              ),
              TextFormField(
                controller: _password,
                decoration: const InputDecoration(labelText: "Password"),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: loading ? null : _save,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text("Save Profile"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}