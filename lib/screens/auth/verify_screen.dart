// // import 'package:firebase_auth/firebase_auth.dart';
// // import 'package:flutter/material.dart';
// // import 'package:go_router/go_router.dart';

// // class VerifyScreen  extends StatefulWidget {
// //   const VerifyScreen({super.key});

// //   @override
// //   State<VerifyScreen> createState() => _VerifyScreenState();
// // }

// // class _VerifyScreenState extends State<VerifyScreen> {

// //   Future<void> checkVerified() async {
// //     final user = FirebaseAuth.instance.currentUser;

// //     if (user == null) return;

// //     await user.reload();

// //     if (user.emailVerified) {
// //       context.go('/auth/login'); // ya home if you want
// //     } else {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text("Still not verified")),
// //       );
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       body: Center(
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             const Text("Verify your email first"),
// //             const SizedBox(height: 20),

// //             ElevatedButton(
// //               onPressed: checkVerified,
// //               child: const Text("I have verified"),
// //             ),

// //             TextButton(
// //               onPressed: () async {
// //                 await FirebaseAuth.instance.currentUser
// //                     ?.sendEmailVerification();
// //               },
// //               child: const Text("Resend Email"),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';

// class VerifyScreen extends StatefulWidget {
//   const VerifyScreen({super.key});

//   @override
//   State<VerifyScreen> createState() => _VerifyScreenState();
// }

// class _VerifyScreenState extends State<VerifyScreen> {
//   bool loading = false;

// Future<void> checkVerified() async {

//   await FirebaseAuth.instance.currentUser
//       ?.reload();

//   final user =
//       FirebaseAuth.instance.currentUser;

//   if (user != null &&
//       user.emailVerified) {

//     context.go('/home');

//   } else {

//     ScaffoldMessenger.of(context)
//         .showSnackBar(
//       const SnackBar(
//         content:
//             Text("Email not verified yet"),
//       ),
//     );
//   }
// }
//   Future<void> resendEmail() async {
//     try {
//       await FirebaseAuth.instance.currentUser
//           ?.sendEmailVerification();

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Verification email sent again"),
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.toString())),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final email =
//         FirebaseAuth.instance.currentUser?.email ?? "";

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Email Verification"),
//         centerTitle: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [

//               const Icon(
//                 Icons.mark_email_unread_outlined,
//                 size: 90,
//                 color: Colors.teal,
//               ),

//               const SizedBox(height: 24),

//               const Text(
//                 "Verify Your Email",
//                 style: TextStyle(
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),

//               const SizedBox(height: 12),

//               Text(
//                 "Verification link sent to:\n$email",
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(
//                   fontSize: 15,
//                   color: Colors.black54,
//                 ),
//               ),

//               const SizedBox(height: 30),

//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: loading ? null : checkVerified,
//                   child: loading
//                       ? const CircularProgressIndicator(
//                           color: Colors.white,
//                         )
//                       : const Text("I Have Verified"),
//                 ),
//               ),

//               const SizedBox(height: 12),

//               TextButton(
//                 onPressed: resendEmail,
//                 child: const Text("Resend Email"),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';

// class VerifyScreen extends StatefulWidget {
//   const VerifyScreen({super.key});

//   @override
//   State<VerifyScreen> createState() => _VerifyScreenState();
// }

// class _VerifyScreenState extends State<VerifyScreen> {
//   bool loading = false;

//   Future<void> checkVerified() async {
//     setState(() => loading = true);

//     // 🔥 reload user
//     await FirebaseAuth.instance.currentUser?.reload();

//     // 🔥 GET FRESH USER
//     final refreshedUser = FirebaseAuth.instance.currentUser;

//     if (!mounted) return;

//     // ✅ VERIFIED
//     if (refreshedUser != null && refreshedUser.emailVerified) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Email verified successfully"),
//         ),
//       );

//       context.go('/auth/login');
//     }

//     // ❌ NOT VERIFIED
//     else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Email not verified yet"),
//         ),
//       );
//     }

//     setState(() => loading = false);
//   }

//   Future<void> resendEmail() async {
//     try {
//       await FirebaseAuth.instance.currentUser
//           ?.sendEmailVerification();

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Verification email sent"),
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.toString())),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final email =
//         FirebaseAuth.instance.currentUser?.email ?? "";

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Verify Email"),
//         automaticallyImplyLeading: false,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(24),
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Icon(
//                 Icons.mark_email_unread_outlined,
//                 size: 90,
//                 color: Colors.teal,
//               ),

//               const SizedBox(height: 20),

//               const Text(
//                 "Verification Email Sent",
//                 style: TextStyle(
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),

//               const SizedBox(height: 12),

//               Text(
//                 "We sent a verification link to:\n$email",
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(fontSize: 16),
//               ),

//               const SizedBox(height: 30),

//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: loading ? null : checkVerified,
//                   child: loading
//                       ? const CircularProgressIndicator(
//                           color: Colors.white,
//                         )
//                       : const Text("I Have Verified"),
//                 ),
//               ),

//               const SizedBox(height: 12),

//               TextButton(
//                 onPressed: resendEmail,
//                 child: const Text("Resend Email"),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// ============================================================
// EMAIL VERIFICATION SCREEN (MATCHED WITH SPLASH & AUTH DESIGN)
// ============================================================

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui';

// Custom Widgets aur Theme dependencies (Apne project structure ke mutabiq templates adjust kar sakte hain)
import '../../widgets/widgets.dart';
import 'auth_screens.dart'; // AuthBackground dependency ke liye agar use kar rahe hain

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key});

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  bool loading = false;
  bool isResending = false;

  @override
  void initState() {
    super.initState();
    // OPTIONAL: Automatic check for verification when screen opens
    // Future.delayed(const Duration(seconds: 1), checkVerified);
  }

  // ================= CHECK VERIFICATION STATUS =================
  Future<void> checkVerified() async {
    setState(() => loading = true);

    try {
      // 🔥 reload user configuration
      await FirebaseAuth.instance.currentUser?.reload();

      // 🔥 GET FRESH USER DETAILS
      final refreshedUser = FirebaseAuth.instance.currentUser;

      if (!mounted) return;

      // ✅ VERIFIED SUCCESS
      if (refreshedUser != null && refreshedUser.emailVerified) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Authentication verified successfully! Welcome 👋"),
            backgroundColor: Color(0xFF16A34A), // Success Green
          ),
        );

        // redirect main logic for collection update
        final prefs = await SharedPreferences.getInstance();

        await prefs.remove('saved_name');
        await prefs.remove('saved_id');
        await prefs.remove('saved_dept');
        await prefs.remove('saved_phone');
        await prefs.remove('saved_pass');
        await prefs.remove('saved_confirm_pass');

        context.go('/auth/login');
      }

      // ❌ NOT VERIFIED YET
      else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Email not verified yet. Please check your inbox."),
            backgroundColor: Color(0xFFDC2626), // Error Red
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(e.toString()),
              backgroundColor: const Color(0xFFDC2626)),
        );
      }
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  // ================= RESEND VERIFICATION EMAIL =================
  Future<void> resendEmail() async {
    setState(() => isResending = true);
    try {
      await FirebaseAuth.instance.currentUser?.sendEmailVerification();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Verification link resent successfully!"),
          backgroundColor: Color(0xFF0D6B4D), // SMIU Green
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(e.toString()),
              backgroundColor: const Color(0xFFDC2626)),
        );
      }
    }
    if (mounted) {
      setState(() => isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Brand Color Palette aligning with provided design templates
    const Color brandGreen = Color(0xFF0D6B4D);
    const Color brandGreenDark = Color(0xFF1B4D3E);

    final email =
        FirebaseAuth.instance.currentUser?.email ?? "yourid@stu.smiu.edu.pk";

    return Scaffold(
      body: Stack(
        children: [
          // 1. Dynamic Campus-Green Background Gradient matching Splash & Auth Screens
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [brandGreenDark, brandGreen],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Subtle top-accent asset decoration circle (Optional aesthetic layer)
          Positioned(
            top: -70,
            right: -70,
            child: CircleAvatar(
              radius: 140,
              backgroundColor: Colors.white.withOpacity(0.07),
            ),
          ),

          // 2. Interactive Scrollable Core UI Main Frame
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // TOP INSIGNIA / ANIMATION REGION
                    const Icon(
                      Icons.mail_lock_rounded,
                      size: 75,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Secure Your Account",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Verify your institutional access",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 35),

                    // 3. Main Glassmorphism verification container sheet
                    Container(
                      padding: const EdgeInsets.all(26),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.96),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // STATUS ALERT BANNER
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: brandGreen.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: brandGreen.withOpacity(0.15)),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.info_outline_rounded,
                                    color: brandGreen, size: 22),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    "A secure verification link has been successfully dispatched.",
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: brandGreen,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 25),

                          const Text(
                            "Please Check Your Inbox",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1E293B)),
                          ),
                          const SizedBox(height: 6),

                          // THE DYNAMIC EMAIL
                          Text(
                            email,
                            style: const TextStyle(
                              fontSize: 15,
                              color: brandGreen,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          const SizedBox(height: 12),

                          Text(
                            "Click the unique verification link within the system email to active your account.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[700],
                                height: 1.45),
                          ),

                          const SizedBox(height: 35),

                          // ================= CALL TO ACTION VERIFY BUTTON =================
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: brandGreen,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 2,
                              ),
                              onPressed: loading ? null : checkVerified,
                              child: loading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5),
                                    )
                                  : const Text(
                                      "I HAVE VERIFIED",
                                      style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // RESEND OR CHANGE OPTION (Optimized Display)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Did not receive the link? ",
                                style: TextStyle(
                                    color: Colors.grey[600], fontSize: 13),
                              ),
                              GestureDetector(
                                onTap: isResending ? null : resendEmail,
                                child: isResending
                                    ? const SizedBox(
                                        width: 15,
                                        height: 15,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 1.5,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    brandGreen)))
                                    : const Text(
                                        "Resend Email",
                                        style: TextStyle(
                                          color: brandGreen,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 14),
                          Divider(color: Colors.grey[300], thickness: 0.8),
                          const SizedBox(height: 14),

                          // ================= CHANGE IDENTIFICATION BUTTON =================
                          // This button is for users who might have provided wrong SMIU ID format.
                          // ================= CHANGE IDENTIFICATION BUTTON =================
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: brandGreen),
                              minimumSize: const Size(double.infinity, 48),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () async {
                              try {
                                final user = FirebaseAuth.instance.currentUser;

                                if (user != null) {
                                  // Latest auth state reload
                                  await user.reload();

                                  // Fresh user
                                  final refreshedUser =
                                      FirebaseAuth.instance.currentUser;

                                  // Sirf unverified account delete karo
                                  if (refreshedUser != null &&
                                      !refreshedUser.emailVerified) {
                                    await refreshedUser.delete();
                                  }
                                }

                                // Logout
                                await FirebaseAuth.instance.signOut();

                                if (!context.mounted) return;

                                // Signup page
                                context.go('/auth/signup');
                              } on FirebaseAuthException catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(e.message ?? e.code),
                                  ),
                                );
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(e.toString()),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.edit_outlined,
                                size: 16, color: brandGreen),
                            label: const Text(
                              'Modify SMIU Student ID',
                              style: TextStyle(
                                  color: brandGreen,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
