import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_found_campus/providers/providers.dart';
import 'package:provider/provider.dart' show WatchContext;

class EmailVerifyScreen extends StatelessWidget {
  const EmailVerifyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Verify Email")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "We sent verification link to your email",
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                final verified = await auth.checkEmailVerified();

                if (verified && context.mounted) {
                  context.go('/complete-profile');
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Email not verified yet")),
                  );
                }
              },
              child: const Text("I Verified My Email"),
            ),
          ],
        ),
      ),
    );
  }
}