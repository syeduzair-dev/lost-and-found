// // // ============================================================
// // // LOGIN SCREEN
// // // ============================================================
// // import 'package:flutter/material.dart';
// // import 'package:go_router/go_router.dart';
// // import 'package:lost_found_campus/screens/auth/verify_screen.dart';
// // import 'package:lost_found_campus/services/email_service.dart';
// // import 'package:lost_found_campus/services/firebase_service.dart';
// // import 'package:provider/provider.dart';
// // import '../../providers/providers.dart';
// // import '../../main.dart';
// // import '../../widgets/widgets.dart';
// // import '/models/student.dart';
// // import '../../services/id_scanner.dart';
// // import 'package:image_picker/image_picker.dart';
// // import '/services/id_scanner.dart';
// // import 'package:flutter/material.dart';
// // import 'package:image_picker/image_picker.dart';

// // import '../../services/card_crop_service.dart';
// // import '../../services/face_service.dart';
// // import '../../services/id_scanner.dart';
// // import '../../models/student.dart';

// // class LoginScreen extends StatefulWidget {
// //   const LoginScreen({super.key});
// //   @override
// //   State<LoginScreen> createState() => _LoginScreenState();
// // }

// // class _LoginScreenState extends State<LoginScreen> {
// //   final _formKey = GlobalKey<FormState>();
// //   final _emailCtrl = TextEditingController();
// //   final _passCtrl = TextEditingController();
// //   bool _obscure = true;

// //   @override
// //   void dispose() {
// //     _emailCtrl.dispose();
// //     _passCtrl.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _login() async {
// //     if (!_formKey.currentState!.validate()) return;
// //     final auth = context.read<AppAuthProvider>();
// //     final ok = await auth.signIn(
// //         email: _emailCtrl.text.trim(), password: _passCtrl.text);
// //     if (ok && mounted) context.go('/home');
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final auth = context.watch<AppAuthProvider>();
// //     return Scaffold(
// //       body: SafeArea(
// //         child: SingleChildScrollView(
// //           child: Column(
// //             children: [
// //               _buildHeader(),
// //               Padding(
// //                 padding: const EdgeInsets.all(20),
// //                 child: Form(
// //                   key: _formKey,
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       const SizedBox(height: 8),
// //                       AppTextField(
// //                         controller: _emailCtrl,
// //                         label: 'Email Address',
// //                         hint: 'your@university.edu',
// //                         keyboardType: TextInputType.emailAddress,
// //                         validator: (v) =>
// //                             v!.isEmpty ? 'Enter your email' : null,
// //                       ),
// //                       const SizedBox(height: 16),
// //                       AppTextField(
// //                         controller: _passCtrl,
// //                         label: 'Password',
// //                         hint: 'Enter your password',
// //                         obscureText: _obscure,
// //                         validator: (v) =>
// //                             v!.isEmpty ? 'Enter your password' : null,
// //                         suffix: IconButton(
// //                           icon: Icon(
// //                               _obscure
// //                                   ? Icons.visibility_off
// //                                   : Icons.visibility,
// //                               color: const Color(0xFF94A3B8)),
// //                           onPressed: () => setState(() => _obscure = !_obscure),
// //                         ),
// //                       ),
// //                       const SizedBox(height: 8),
// //                       Align(
// //                         alignment: Alignment.centerRight,
// //                         child: TextButton(
// //                           onPressed: () => context.go('/auth/forgot-password'),
// //                           child: const Text('Forgot password?',
// //                               style: TextStyle(
// //                                   color: AppTheme.primaryBlue,
// //                                   fontWeight: FontWeight.w500)),
// //                         ),
// //                       ),
// //                       if (auth.error != null) ...[
// //                         const SizedBox(height: 4),
// //                         AppErrorBanner(message: auth.error!),
// //                         const SizedBox(height: 8),
// //                       ],
// //                       const SizedBox(height: 8),
// //                       ElevatedButton(
// //                         onPressed: auth.isLoading ? null : _login,
// //                         child: auth.isLoading
// //                             ? const SizedBox(
// //                                 width: 20,
// //                                 height: 20,
// //                                 child: CircularProgressIndicator(
// //                                     color: Colors.white, strokeWidth: 2))
// //                             : const Text('Sign In'),
// //                       ),
// //                       const SizedBox(height: 12),
// //                       OutlinedButton(
// //                         onPressed: () => context.go('/auth/signup'),
// //                         child: const Text('Create Account'),
// //                       ),
// //                       const SizedBox(height: 16),
// //                       Center(
// //                         child: Text(
// //                           'By signing in, you agree to our Terms of Service',
// //                           style:
// //                               TextStyle(fontSize: 12, color: Colors.grey[400]),
// //                           textAlign: TextAlign.center,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildHeader() {
// //     return Container(
// //       color: AppTheme.primaryBlue,
// //       width: double.infinity,
// //       padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           const Text('Welcome back 👋',
// //               style: TextStyle(
// //                   color: Colors.white,
// //                   fontSize: 28,
// //                   fontWeight: FontWeight.w800)),
// //           const SizedBox(height: 4),
// //           Text('Sign in to your campus account',
// //               style: TextStyle(
// //                   color: Colors.white.withOpacity(0.75), fontSize: 14)),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ============================================================
// // class SmartSignupScreen extends StatefulWidget {
// //   const SmartSignupScreen({super.key});

// //   @override
// //   State<SmartSignupScreen> createState() =>
// //       _SmartSignupScreenState();
// // }

// // class _SmartSignupScreenState
// //     extends State<SmartSignupScreen> {

// //   // =========================================================
// //   // CONTROLLERS
// //   // =========================================================

// //   final TextEditingController _passCtrl =
// //       TextEditingController();

// //   // =========================================================
// //   // SERVICES
// //   // =========================================================

// //   final ImagePicker picker = ImagePicker();

// //   final IdScanner scanner = IdScanner();

// //   final FaceService faceService = FaceService();

// //   final EmailService emailService = EmailService();

// //   final FirebaseService firebase =
// //       FirebaseService();

// //   // =========================================================
// //   // VARIABLES
// //   // =========================================================

// //   bool loading = false;

// //   String? frontCard;

// //   String? backCard;

// //   String? selfie;

// //   Student? student;

// //   // =========================================================
// //   // FRONT ID SCAN
// //   // =========================================================

// //   Future<void> scanFront() async {
// //     try {
// //       final image = await picker.pickImage(
// //         source: ImageSource.camera,
// //       );

// //       if (image == null) return;

// //       setState(() {
// //         loading = true;
// //       });

// //       // OCR SCAN
// //       final result =
// //           await scanner.scan(image.path);

// //       // MAP → STUDENT
// //       final parsedStudent =
// //           Student.fromMap(result);

// //       setState(() {
// //         student = parsedStudent;
// //         frontCard = image.path;
// //         loading = false;
// //       });

// //     } catch (e) {
// //       setState(() {
// //         loading = false;
// //       });

// //       debugPrint("Front Scan Error: $e");
// //     }
// //   }

// //   // =========================================================
// //   // BACK ID SCAN
// //   // =========================================================

// //   Future<void> scanBack() async {
// //     try {
// //       final image = await picker.pickImage(
// //         source: ImageSource.camera,
// //       );

// //       if (image == null) return;

// //       setState(() {
// //         backCard = image.path;
// //       });

// //     } catch (e) {
// //       debugPrint("Back Scan Error: $e");
// //     }
// //   }

// //   // =========================================================
// //   // SELFIE
// //   // =========================================================

// //   Future<void> takeSelfie() async {
// //     try {
// //       final image = await picker.pickImage(
// //         source: ImageSource.camera,
// //       );

// //       if (image == null) return;

// //       final hasFace =
// //           await faceService.hasFace(image.path);

// //       if (!hasFace) {
// //         if (mounted) {
// //           ScaffoldMessenger.of(context)
// //               .showSnackBar(
// //             const SnackBar(
// //               content: Text(
// //                 "No face detected",
// //               ),
// //             ),
// //           );
// //         }

// //         return;
// //       }

// //       setState(() {
// //         selfie = image.path;
// //       });

// //     } catch (e) {
// //       debugPrint("Selfie Error: $e");
// //     }
// //   }

// //   // =========================================================
// //   // CAN SIGNUP
// //   // =========================================================

// //   bool get canSignup {
// //     return frontCard != null &&
// //         backCard != null &&
// //         selfie != null &&
// //         student != null;
// //   }

// //   // =========================================================
// //   // SIGNUP
// //   // =========================================================

// //   Future<void> signup() async {
// //     try {
// //       if (!canSignup) return;

// //       setState(() {
// //         loading = true;
// //       });

// //       await firebase.createStudent(
// //         student: student!,
// //         password: _passCtrl.text,
// //         selfie: selfie!,
// //       );

// //       setState(() {
// //         loading = false;
// //       });

// //       if (mounted) {
// //         context.go('/verify');
// //       }

// //     } catch (e) {
// //       setState(() {
// //         loading = false;
// //       });

// //       debugPrint("Signup Error: $e");
// //     }
// //   }

// //   // =========================================================
// //   // DISPOSE
// //   // =========================================================

// //   @override
// //   void dispose() {
// //     _passCtrl.dispose();
// //     super.dispose();
// //   }

// //   // =========================================================
// //   // UI
// //   // =========================================================

// //   @override
// //   Widget build(BuildContext context) {

// //     final email = student == null
// //         ? ""
// //         : emailService.generate(student!.id);

// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text(
// //           "AI Smart Signup",
// //         ),
// //       ),

// //       body: SingleChildScrollView(
// //         padding: const EdgeInsets.all(20),

// //         child: Column(
// //           children: [

// //             // FRONT ID
// //             ElevatedButton(
// //               onPressed: scanFront,
// //               child: const Text(
// //                 "Scan Front ID",
// //               ),
// //             ),

// //             const SizedBox(height: 10),

// //             // BACK ID
// //             ElevatedButton(
// //               onPressed: scanBack,
// //               child: const Text(
// //                 "Scan Back ID",
// //               ),
// //             ),

// //             const SizedBox(height: 10),

// //             // SELFIE
// //             ElevatedButton(
// //               onPressed: takeSelfie,
// //               child: const Text(
// //                 "Take Selfie",
// //               ),
// //             ),

// //             const SizedBox(height: 25),

// //             // STUDENT DATA
// //             if (student != null) ...[

// //               Text(
// //                 "Name: ${student!.name}",
// //               ),

// //               Text(
// //                 "ID: ${student!.id}",
// //               ),

// //               Text(
// //                 "Department: ${student!.department}",
// //               ),

// //               Text(
// //                 "Degree: ${student!.degree}",
// //               ),

// //               const SizedBox(height: 10),

// //              Text(
// //                  "Microsoft ID:",
// //               ),

// //               Text(
// //                 email,
// //                 style: const TextStyle(
// //                   fontWeight: FontWeight.bold,
// //                 ),
// //               ),
// //             ],

// //             const SizedBox(height: 20),

// //             // PASSWORD
// //             TextField(
// //               controller: _passCtrl,
// //               obscureText: true,
// //               decoration:
// //                   const InputDecoration(
// //                 labelText: "Password",
// //                 border:
// //                     OutlineInputBorder(),
// //               ),
// //             ),

// //             const SizedBox(height: 25),

// //             // SIGNUP BUTTON
// //             ElevatedButton(
// //               onPressed:
// //                   loading || !canSignup
// //                       ? null
// //                       : signup,

// //               child: loading
// //                   ? const CircularProgressIndicator(
// //                       color: Colors.white,
// //                     )
// //                   : const Text(
// //                       "Create Account",
// //                     ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// // // ============================================================
// // // FORGOT PASSWORD SCREEN
// // // ============================================================
// // class ForgotPasswordScreen extends StatefulWidget {
// //   const ForgotPasswordScreen({super.key});
// //   @override
// //   State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
// // }

// // class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
// //   final _emailCtrl = TextEditingController();
// //   bool _sent = false;

// //   @override
// //   void dispose() {
// //     _emailCtrl.dispose();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final auth = context.watch<AppAuthProvider>();
// //     return Scaffold(
// //       appBar: AppBar(
// //         leading: IconButton(
// //             icon: const Icon(Icons.arrow_back_ios_new_rounded),
// //             onPressed: () => context.go('/auth/login')),
// //         title: const Text('Forgot Password'),
// //       ),
// //       body: Padding(
// //         padding: const EdgeInsets.all(20),
// //         child: _sent
// //             ? Center(
// //                 child: Column(
// //                   mainAxisAlignment: MainAxisAlignment.center,
// //                   children: [
// //                     Container(
// //                       width: 80,
// //                       height: 80,
// //                       decoration: BoxDecoration(
// //                           color: const Color(0xFFEFF6FF),
// //                           borderRadius: BorderRadius.circular(24)),
// //                       child: const Center(
// //                           child: Text('📧', style: TextStyle(fontSize: 40))),
// //                     ),
// //                     const SizedBox(height: 20),
// //                     const Text('Email Sent!',
// //                         style: TextStyle(
// //                             fontSize: 22, fontWeight: FontWeight.w700)),
// //                     const SizedBox(height: 8),
// //                     Text('Check your inbox for password reset instructions.',
// //                         textAlign: TextAlign.center,
// //                         style: TextStyle(color: Colors.grey[500])),
// //                     const SizedBox(height: 24),
// //                     ElevatedButton(
// //                         onPressed: () => context.go('/auth/login'),
// //                         child: const Text('Back to Login')),
// //                   ],
// //                 ),
// //               )
// //             : Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   const Text('Reset your password',
// //                       style:
// //                           TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
// //                   const SizedBox(height: 8),
// //                   Text(
// //                       'Enter your university email and we\'ll send you a reset link.',
// //                       style: TextStyle(color: Colors.grey[500])),
// //                   const SizedBox(height: 24),
// //                   AppTextField(
// //                       controller: _emailCtrl,
// //                       label: 'Email Address',
// //                       hint: 'your@university.edu',
// //                       keyboardType: TextInputType.emailAddress),
// //                   if (auth.error != null) ...[
// //                     const SizedBox(height: 12),
// //                     AppErrorBanner(message: auth.error!)
// //                   ],
// //                   const SizedBox(height: 20),
// //                   ElevatedButton(
// //                     onPressed: auth.isLoading
// //                         ? null
// //                         : () async {
// //                             final ok = await auth
// //                                 .sendPasswordResetEmail(_emailCtrl.text.trim());
// //                             if (ok) setState(() => _sent = true);
// //                           },
// //                     child: auth.isLoading
// //                         ? const SizedBox(
// //                             width: 20,
// //                             height: 20,
// //                             child: CircularProgressIndicator(
// //                                 color: Colors.white, strokeWidth: 2))
// //                         : const Text('Send Reset Email'),
// //                   ),
// //                 ],
// //               ),
// //       ),
// //     );
// //   }
// // }

// // ============================================================
// // AUTH SCREENS COMBINED
// // SAME DESIGN AS SPLASH SCREEN
// // ============================================================

// import 'dart:async';
// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
// import 'package:image_picker/image_picker.dart';

// import '../../main.dart';
// import '../../widgets/widgets.dart';
// import '../../providers/providers.dart';

// import '../../models/student.dart';

// import '../../services/id_scanner.dart';
// import '../../services/face_service.dart';
// import '../../services/email_service.dart';
// import '../../services/firebase_service.dart';

// // ============================================================
// // COMMON BACKGROUND
// // ============================================================

// class AuthBackground extends StatelessWidget {
//   final Widget child;

//   const AuthBackground({
//     super.key,
//     required this.child,
//   });

//   static const Color green = Color(0xFF0D6B4D);

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [

//         // BACKGROUND IMAGE
//         Positioned.fill(
//           child: Image.asset(
//             'assets/images/bg_mosque.png',
//             fit: BoxFit.cover,
//           ),
//         ),

//         // OVERLAY
//         Positioned.fill(
//           child: Container(
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: [
//                   Colors.white70,
//                   Color(0xFFE8F5E9),
//                   Color(0xFFC8E6C9),
//                 ],
//               ),
//             ),
//           ),
//         ),

//         // BLUR EFFECT
//         Positioned.fill(
//           child: BackdropFilter(
//             filter: ImageFilter.blur(
//               sigmaX: 5,
//               sigmaY: 5,
//             ),
//             child: Container(
//               color: Colors.white.withOpacity(0.1),
//             ),
//           ),
//         ),

//         SafeArea(
//           child: child,
//         ),
//       ],
//     );
//   }
// }

// // ============================================================
// // LOGIN SCREEN
// // ============================================================

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() =>
//       _LoginScreenState();
// }

// class _LoginScreenState
//     extends State<LoginScreen> {

//   final _formKey =
//       GlobalKey<FormState>();

//   final _emailCtrl =
//       TextEditingController();

//   final _passCtrl =
//       TextEditingController();

//   bool _obscure = true;

//   @override
//   void dispose() {
//     _emailCtrl.dispose();
//     _passCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _login() async {

//     if (!_formKey.currentState!
//         .validate()) return;

//     final auth =
//         context.read<AppAuthProvider>();

//     final ok = await auth.signIn(
//       email: _emailCtrl.text.trim(),
//       password: _passCtrl.text,
//     );

//     if (ok && mounted) {
//       context.go('/home');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {

//     final auth =
//         context.watch<AppAuthProvider>();

//     return Scaffold(
//       body: AuthBackground(
//         child: Center(
//           child: SingleChildScrollView(
//             padding:
//                 const EdgeInsets.all(24),
//             child: Container(
//               padding:
//                   const EdgeInsets.all(24),
//               decoration: BoxDecoration(
//                 color:
//                     Colors.white.withOpacity(
//                   0.9,
//                 ),
//                 borderRadius:
//                     BorderRadius.circular(28),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black
//                         .withOpacity(0.1),
//                     blurRadius: 20,
//                     offset: const Offset(0, 8),
//                   ),
//                 ],
//               ),

//               child: Form(
//                 key: _formKey,

//                 child: Column(
//                   children: [

//                     // LOGO
//                     Image.asset(
//                       'assets/images/smiu_logo.png',
//                       width: 90,
//                     ),

//                     const SizedBox(height: 15),

//                     const Text(
//                       'Welcome Back',
//                       style: TextStyle(
//                         fontSize: 28,
//                         fontWeight:
//                             FontWeight.w800,
//                         color:
//                             AuthBackground.green,
//                       ),
//                     ),

//                     const SizedBox(height: 6),

//                     Text(
//                       'Sign in to continue',
//                       style: TextStyle(
//                         color: Colors.grey[600],
//                       ),
//                     ),

//                     const SizedBox(height: 30),

//                     // EMAIL
//                     AppTextField(
//                       controller: _emailCtrl,
//                       label: 'Email',
//                       hint:
//                           'your@university.edu',
//                       keyboardType:
//                           TextInputType
//                               .emailAddress,
//                       validator: (v) =>
//                           v!.isEmpty
//                               ? 'Enter email'
//                               : null,
//                     ),

//                     const SizedBox(height: 18),

//                     // PASSWORD
//                     AppTextField(
//                       controller: _passCtrl,
//                       label: 'Password',
//                       hint:
//                           'Enter password',
//                       obscureText:
//                           _obscure,

//                       validator: (v) =>
//                           v!.isEmpty
//                               ? 'Enter password'
//                               : null,

//                       suffix: IconButton(
//                         icon: Icon(
//                           _obscure
//                               ? Icons
//                                   .visibility_off
//                               : Icons.visibility,
//                         ),

//                         onPressed: () {
//                           setState(() {
//                             _obscure =
//                                 !_obscure;
//                           });
//                         },
//                       ),
//                     ),

//                     const SizedBox(height: 10),

//                     Align(
//                       alignment:
//                           Alignment.centerRight,
//                       child: TextButton(
//                         onPressed: () {
//                           context.go(
//                             '/auth/forgot-password',
//                           );
//                         },

//                         child: const Text(
//                           'Forgot Password?',
//                         ),
//                       ),
//                     ),

//                     if (auth.error !=
//                         null) ...[
//                       AppErrorBanner(
//                         message:
//                             auth.error!,
//                       ),
//                       const SizedBox(
//                           height: 15),
//                     ],

//                     const SizedBox(height: 10),

//                     // LOGIN BUTTON
//                     SizedBox(
//                       width:
//                           double.infinity,

//                       child: ElevatedButton(
//                         style:
//                             ElevatedButton
//                                 .styleFrom(
//                           backgroundColor:
//                               AuthBackground
//                                   .green,
//                           padding:
//                               const EdgeInsets
//                                   .symmetric(
//                             vertical: 16,
//                           ),
//                           shape:
//                               RoundedRectangleBorder(
//                             borderRadius:
//                                 BorderRadius
//                                     .circular(
//                               18,
//                             ),
//                           ),
//                         ),

//                         onPressed:
//                             auth.isLoading
//                                 ? null
//                                 : _login,

//                         child: auth
//                                 .isLoading
//                             ? const CircularProgressIndicator(
//                                 color: Colors
//                                     .white,
//                               )
//                             : const Text(
//                                 'SIGN IN',
//                                 style:
//                                     TextStyle(
//                                   color: Colors
//                                       .white,
//                                   fontWeight:
//                                       FontWeight
//                                           .bold,
//                                 ),
//                               ),
//                       ),
//                     ),

//                     const SizedBox(height: 18),

//                     OutlinedButton(
//                       onPressed: () {
//                         context.go(
//                           '/auth/signup',
//                         );
//                       },

//                       child: const Text(
//                         'Create Account',
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ============================================================
// // SMART SIGNUP SCREEN
// // ============================================================

// class SmartSignupScreen
//     extends StatefulWidget {

//   const SmartSignupScreen({
//     super.key,
//   });

//   @override
//   State<SmartSignupScreen>
//       createState() =>
//           _SmartSignupScreenState();
// }

// class _SmartSignupScreenState
//     extends State<SmartSignupScreen> {

//   final TextEditingController
//       _passCtrl =
//       TextEditingController();

//   final ImagePicker picker =
//       ImagePicker();

//   final IdScanner scanner =
//       IdScanner();

//   final FaceService faceService =
//       FaceService();

//   final EmailService emailService =
//       EmailService();

//   final FirebaseService firebase =
//       FirebaseService();

//   bool loading = false;

//   String? frontCard;
//   String? backCard;
//   String? selfie;

//   Student? student;

//   // =========================================================
//   // FRONT SCAN
//   // =========================================================

//   Future<void> scanFront() async {

//     try {

//       final image =
//           await picker.pickImage(
//         source: ImageSource.camera,
//       );

//       if (image == null) return;

//       setState(() {
//         loading = true;
//       });

//       final result =
//           await scanner.scan(
//         image.path,
//       );

//       final parsedStudent =
//           Student.fromMap(result);

//       setState(() {
//         student = parsedStudent;
//         frontCard = image.path;
//         loading = false;
//       });

//     } catch (e) {

//       setState(() {
//         loading = false;
//       });

//       debugPrint(e.toString());
//     }
//   }

//   // =========================================================
//   // BACK SCAN
//   // =========================================================

//   Future<void> scanBack() async {

//     final image =
//         await picker.pickImage(
//       source: ImageSource.camera,
//     );

//     if (image == null) return;

//     setState(() {
//       backCard = image.path;
//     });
//   }

//   // =========================================================
//   // SELFIE
//   // =========================================================

//   Future<void> takeSelfie() async {

//     final image =
//         await picker.pickImage(
//       source: ImageSource.camera,
//     );

//     if (image == null) return;

//     final hasFace =
//         await faceService.hasFace(
//       image.path,
//     );

//     if (!hasFace) {

//       if (mounted) {
//         ScaffoldMessenger.of(context)
//             .showSnackBar(
//           const SnackBar(
//             content:
//                 Text("No face detected"),
//           ),
//         );
//       }

//       return;
//     }

//     setState(() {
//       selfie = image.path;
//     });
//   }

//   bool get canSignup {

//     return frontCard != null &&
//         backCard != null &&
//         selfie != null &&
//         student != null;
//   }

//   // =========================================================
//   // SIGNUP
//   // =========================================================

//   Future<void> signup() async {

//     if (!canSignup) return;

//     try {

//       setState(() {
//         loading = true;
//       });

//       await firebase.createStudent(
//         student: student!,
//         password: _passCtrl.text,
//         selfie: selfie!,
//       );

//       setState(() {
//         loading = false;
//       });

//       if (mounted) {
//         context.go('/verify');
//       }

//     } catch (e) {

//       setState(() {
//         loading = false;
//       });

//       debugPrint(e.toString());
//     }
//   }

//   @override
//   Widget build(BuildContext context) {

//     final email = student == null
//         ? ""
//         : emailService.generate(
//             student!.id,
//           );

//     return Scaffold(
//       body: AuthBackground(
//         child: SingleChildScrollView(
//           padding:
//               const EdgeInsets.all(24),

//           child: Column(
//             children: [

//               const SizedBox(height: 20),

//               Image.asset(
//                 'assets/images/smiu_logo.png',
//                 width: 85,
//               ),

//               const SizedBox(height: 10),

//               const Text(
//                 'AI Smart Signup',
//                 style: TextStyle(
//                   fontSize: 28,
//                   fontWeight:
//                       FontWeight.bold,
//                   color:
//                       AuthBackground.green,
//                 ),
//               ),

//               const SizedBox(height: 25),

//               _buildButton(
//                 title: "Scan Front ID",
//                 icon: Icons.badge,
//                 onTap: scanFront,
//               ),

//               const SizedBox(height: 14),

//               _buildButton(
//                 title: "Scan Back ID",
//                 icon: Icons.credit_card,
//                 onTap: scanBack,
//               ),

//               const SizedBox(height: 14),

//               _buildButton(
//                 title: "Take Selfie",
//                 icon: Icons.face,
//                 onTap: takeSelfie,
//               ),

//               const SizedBox(height: 25),

//               if (student != null)
//                 Container(
//                   width: double.infinity,
//                   padding:
//                       const EdgeInsets.all(
//                     18,
//                   ),

//                   decoration: BoxDecoration(
//                     color: Colors.white
//                         .withOpacity(0.9),

//                     borderRadius:
//                         BorderRadius.circular(
//                       20,
//                     ),
//                   ),

//                   child: Column(
//                     crossAxisAlignment:
//                         CrossAxisAlignment
//                             .start,

//                     children: [

//                       Text(
//                         "Name: ${student!.name}",
//                       ),

//                       Text(
//                         "ID: ${student!.id}",
//                       ),

//                       Text(
//                         "Department: ${student!.department}",
//                       ),

//                       Text(
//                         "Degree: ${student!.degree}",
//                       ),

//                       const SizedBox(
//                           height: 10),

//                       const Text(
//                         "Microsoft ID:",
//                         style: TextStyle(
//                           fontWeight:
//                               FontWeight
//                                   .bold,
//                         ),
//                       ),

//                       Text(email),
//                     ],
//                   ),
//                 ),

//               const SizedBox(height: 20),

//               TextField(
//                 controller: _passCtrl,
//                 obscureText: true,

//                 decoration:
//                     InputDecoration(
//                   filled: true,
//                   fillColor:
//                       Colors.white,
//                   labelText:
//                       "Password",

//                   border:
//                       OutlineInputBorder(
//                     borderRadius:
//                         BorderRadius
//                             .circular(
//                       18,
//                     ),
//                   ),
//                 ),
//               ),

//               const SizedBox(height: 25),

//               SizedBox(
//                 width: double.infinity,

//                 child: ElevatedButton(
//                   style: ElevatedButton
//                       .styleFrom(
//                     backgroundColor:
//                         AuthBackground
//                             .green,
//                     padding:
//                         const EdgeInsets
//                             .symmetric(
//                       vertical: 16,
//                     ),
//                   ),

//                   onPressed:
//                       loading ||
//                               !canSignup
//                           ? null
//                           : signup,

//                   child: loading
//                       ? const CircularProgressIndicator(
//                           color:
//                               Colors.white,
//                         )
//                       : const Text(
//                           "CREATE ACCOUNT",
//                           style: TextStyle(
//                             color:
//                                 Colors.white,
//                             fontWeight:
//                                 FontWeight
//                                     .bold,
//                           ),
//                         ),
//                 ),
//               ),

//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // =========================================================
//   // BUTTON WIDGET
//   // =========================================================

//   Widget _buildButton({
//     required String title,
//     required IconData icon,
//     required VoidCallback onTap,
//   }) {

//     return SizedBox(
//       width: double.infinity,

//       child: ElevatedButton.icon(
//         style:
//             ElevatedButton.styleFrom(
//           backgroundColor:
//               AuthBackground.green,
//           foregroundColor:
//               Colors.white,
//           padding:
//               const EdgeInsets.symmetric(
//             vertical: 16,
//           ),

//           shape:
//               RoundedRectangleBorder(
//             borderRadius:
//                 BorderRadius.circular(
//               18,
//             ),
//           ),
//         ),

//         onPressed: onTap,

//         icon: Icon(icon),

//         label: Text(
//           title,
//           style: const TextStyle(
//             fontWeight:
//                 FontWeight.bold,
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ============================================================
// // FORGOT PASSWORD SCREEN
// // ============================================================

// class ForgotPasswordScreen
//     extends StatefulWidget {

//   const ForgotPasswordScreen({
//     super.key,
//   });

//   @override
//   State<ForgotPasswordScreen>
//       createState() =>
//           _ForgotPasswordScreenState();
// }

// class _ForgotPasswordScreenState
//     extends State<ForgotPasswordScreen> {

//   final _emailCtrl =
//       TextEditingController();

//   bool sent = false;

//   @override
//   Widget build(BuildContext context) {

//     final auth =
//         context.watch<AppAuthProvider>();

//     return Scaffold(
//       body: AuthBackground(
//         child: Center(
//           child: SingleChildScrollView(
//             padding:
//                 const EdgeInsets.all(24),

//             child: Container(
//               padding:
//                   const EdgeInsets.all(
//                 24,
//               ),

//               decoration: BoxDecoration(
//                 color: Colors.white
//                     .withOpacity(0.9),

//                 borderRadius:
//                     BorderRadius.circular(
//                   25,
//                 ),
//               ),

//               child: Column(
//                 children: [

//                   Image.asset(
//                     'assets/images/smiu_logo.png',
//                     width: 80,
//                   ),

//                   const SizedBox(height: 15),

//                   const Text(
//                     'Forgot Password',
//                     style: TextStyle(
//                       fontSize: 26,
//                       fontWeight:
//                           FontWeight.bold,
//                       color:
//                           AuthBackground.green,
//                     ),
//                   ),

//                   const SizedBox(height: 20),

//                   if (!sent) ...[

//                     AppTextField(
//                       controller:
//                           _emailCtrl,

//                       label:
//                           'University Email',

//                       hint:
//                           'your@university.edu',

//                       keyboardType:
//                           TextInputType
//                               .emailAddress,
//                     ),

//                     const SizedBox(
//                         height: 20),

//                     SizedBox(
//                       width:
//                           double.infinity,

//                       child:
//                           ElevatedButton(
//                         onPressed:
//                             auth.isLoading
//                                 ? null
//                                 : () async {

//                                     final ok =
//                                         await auth
//                                             .sendPasswordResetEmail(
//                                       _emailCtrl
//                                           .text
//                                           .trim(),
//                                     );

//                                     if (ok) {
//                                       setState(() {
//                                         sent =
//                                             true;
//                                       });
//                                     }
//                                   },

//                         child: const Text(
//                           'Send Reset Link',
//                         ),
//                       ),
//                     ),
//                   ] else ...[

//                     const Icon(
//                       Icons.check_circle,
//                       color:
//                           Colors.green,
//                       size: 90,
//                     ),

//                     const SizedBox(
//                         height: 20),

//                     const Text(
//                       'Reset Email Sent',
//                       style: TextStyle(
//                         fontSize: 22,
//                         fontWeight:
//                             FontWeight
//                                 .bold,
//                       ),
//                     ),

//                     const SizedBox(
//                         height: 10),

//                     Text(
//                       'Check your inbox.',
//                       style: TextStyle(
//                         color:
//                             Colors.grey[600],
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// ============================================================
// ALTERNATE DESIGN: LOGIN SCREEN (MODERN MINIMAL CARD)
// ============================================================
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/providers.dart';
import '../../main.dart';
import '../../widgets/widgets.dart';


import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/providers.dart';
import '../../widgets/widgets.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _emailCtrl = TextEditingController();
//   final _passCtrl = TextEditingController();
//   bool _obscure = true;

//   static const Color _brandColor = Color(0xFF0F766E);
//   static const Color _bgColor = Color(0xFFF1F9F6);

//   @override
//   void dispose() {
//     _emailCtrl.dispose();
//     _passCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _login() async {
//     if (!_formKey.currentState!.validate()) return;

//     final auth = FirebaseAuth.instance;

//     try {
//       final credential = await auth.signInWithEmailAndPassword(
//         email: _emailCtrl.text.trim(),
//         password: _passCtrl.text.trim(),
//       );

//       final user = credential.user;
//       await user!.reload();

//       if (!user.emailVerified) {
//         // Go to verify screen while maintaining active instance
//         if (mounted) context.go('/verify');
//         return;
//       }

//       if (mounted) context.go('/home');
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(e.toString())),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final auth = context.watch<AppAuthProvider>();

//     return Scaffold(
//       backgroundColor: _bgColor,
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Image.asset('assets/images/smiu_logog.PNG', width: 1300, height: 140),
//                 const SizedBox(height: 5),
//                 const Text(
//                   'SMIU PORTAL',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.w800,
//                     color: _brandColor,
//                     letterSpacing: 1.2,
//                   ),
//                 ),
//                 const Text(
//                   'Lost & Found Management System',
//                   style: TextStyle(
//                       fontSize: 13,
//                       color: Colors.black45,
//                       fontWeight: FontWeight.w500),
//                 ),
//                 const SizedBox(height: 32),
//                 Container(
//                   padding: const EdgeInsets.all(24),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(20),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.04),
//                         blurRadius: 16,
//                         offset: const Offset(0, 8),
//                       ),
//                     ],
//                   ),
//                   child: Form(
//                     key: _formKey,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.stretch,
//                       children: [
//                         const Text(
//                           'Sign In',
//                           style: TextStyle(
//                               fontSize: 22,
//                               fontWeight: FontWeight.w700,
//                               color: Colors.black87),
//                         ),
//                         const SizedBox(height: 20),
//                         AppTextField(
//                           controller: _emailCtrl,
//                           label: 'University Email',
//                           hint: 'username@smiu.edu.pk',
//                           keyboardType: TextInputType.emailAddress,
//                           validator: (v) =>
//                               v!.isEmpty ? 'Please enter your email' : null,
//                         ),
//                         const SizedBox(height: 16),
//                         AppTextField(
//                           controller: _passCtrl,
//                           label: 'Password',
//                           hint: '••••••••',
//                           obscureText: _obscure,
//                           validator: (v) =>
//                               v!.isEmpty ? 'Please enter your password' : null,
//                           suffix: IconButton(
//                             icon: Icon(
//                                 _obscure
//                                     ? Icons.visibility_off_outlined
//                                     : Icons.visibility_outlined,
//                                 color: Colors.grey[400]),
//                             onPressed: () =>
//                                 setState(() => _obscure = !_obscure),
//                           ),
//                         ),
//                         Align(
//                           alignment: Alignment.centerRight,
//                           child: TextButton(
//                             onPressed: () => context.go('/auth/forgot-password'),
//                             child: const Text(
//                               'Forgot password?',
//                               style: TextStyle(
//                                   color: _brandColor,
//                                   fontWeight: FontWeight.w600,
//                                   fontSize: 13),
//                             ),
//                           ),
//                         ),
//                         if (auth.error != null) ...[
//                           AppErrorBanner(message: auth.error!),
//                           const SizedBox(height: 16),
//                         ],
//                         ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: _brandColor,
//                             foregroundColor: Colors.white,
//                             padding: const EdgeInsets.symmetric(vertical: 15),
//                             shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12)),
//                             elevation: 0,
//                           ),
//                           onPressed: auth.isLoading ? null : _login,
//                           child: auth.isLoading
//                               ? const SizedBox(
//                                   width: 20,
//                                   height: 20,
//                                   child: CircularProgressIndicator(
//                                       color: Colors.white, strokeWidth: 2))
//                               : const Text('Login Account',
//                                   style: TextStyle(
//                                       fontSize: 15,
//                                       fontWeight: FontWeight.bold)),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Text("Don't have an account? ",
//                         style: TextStyle(color: Colors.black54, fontSize: 14)),
//                     GestureDetector(
//                       onTap: () => context.go('/auth/signup'),
//                       child: const Text(
//                         'Register here',
//                         style: TextStyle(
//                             color: _brandColor,
//                             fontWeight: FontWeight.bold,
//                             fontSize: 14),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }




class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  // Modern Theme Color Configuration matching Splash, Signup & Forgot Screens
  final Color primaryGreen = const Color(0xFF0D6B4D); 
  final Color accentGreen = const Color(0xFF1B4D3E);

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = FirebaseAuth.instance;

    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );

      final user = credential.user;
      await user!.reload();

      if (!user.emailVerified) {
        if (mounted) context.go('/verify');
        return;
      }

      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();

    return Scaffold(
      body: Stack(
        children: [
          // 1. Dynamic Campus-Green Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accentGreen, primaryGreen],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          
          // Subtle top-accent asset decoration circle
          Positioned(
            top: -50,
            right: -50,
            child: CircleAvatar(
              radius: 130,
              backgroundColor: Colors.white.withOpacity(0.06),
            ),
          ),

          // 2. Interactive Scrollable Core UI Main Frame
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // TOP INSIGNIA / SMIU CAMPUS LOGO REGION
                    Image.asset(
                      'assets/images/smiu_logog.PNG', 
                      width: 1300, 
                      height: 140,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'SMIU PORTAL',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lost & Found Management System',
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.85),
                          fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 32),

                    // 3. Main Glassmorphism Form Container Sheet
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.96),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Sign In',
                              style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87),
                            ),
                            const SizedBox(height: 20),
                            
                            // ================= UNIVERSITY EMAIL =================
                            AppTextField(
                              controller: _emailCtrl,
                              label: 'University Email',
                              hint: 'username@smiu.edu.pk',
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) =>
                                  v!.isEmpty ? 'Please enter your email' : null,
                            ),
                            const SizedBox(height: 16),
                            
                            // ================= PASSWORD =================
                            AppTextField(
                              controller: _passCtrl,
                              label: 'Password',
                              hint: '••••••••',
                              obscureText: _obscure,
                              keyboardType: TextInputType.visiblePassword, // Rebuild text loss protection
                              validator: (v) =>
                                  v!.isEmpty ? 'Please enter your password' : null,
                              suffix: IconButton(
                                icon: Icon(
                                    _obscure
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: Colors.grey[500]),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                            ),
                            
                            // ================= FORGOT PASSWORD LINK =================
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => context.go('/auth/forgot-password'),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(50, 30),
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  'Forgot password?',
                                  style: TextStyle(
                                      color: primaryGreen,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13),
                                ),
                              ),
                            ),
                            
                            if (auth.error != null) ...[
                              const SizedBox(height: 12),
                              AppErrorBanner(message: auth.error!),
                              const SizedBox(height: 16),
                            ],
                            const SizedBox(height: 20),
                            
                            // ================= CALL TO ACTION SUBMIT BUTTON =================
                            SizedBox(
                              height: 54,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryGreen,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14)),
                                  elevation: 1,
                                ),
                                onPressed: auth.isLoading ? null : _login,
                                child: auth.isLoading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                            color: Colors.white, strokeWidth: 2.5),
                                      )
                                    : const Text(
                                        'LOGIN ACCOUNT',
                                        style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.5),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            
                            // ROUTE LINK TO SIGNUP
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Don't have an account? ",
                                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                ),
                                GestureDetector(
                                  onTap: () => context.go('/auth/signup'),
                                  child: Text(
                                    'Register here',
                                    style: TextStyle(
                                        color: primaryGreen,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        decoration: TextDecoration.underline),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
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
// class SignupScreen extends StatefulWidget {
//   const SignupScreen({super.key});

//   @override
//   State<SignupScreen> createState() => _SignupScreenState();
// }

// class _SignupScreenState extends State<SignupScreen> {
//   final _formKey = GlobalKey<FormState>();

//   final _nameCtrl = TextEditingController();
//   final _studentIdCtrl = TextEditingController();
//   final _passCtrl = TextEditingController();
//   final _confirmPassCtrl = TextEditingController();

//   bool loading = false;

//   String generateEmail(String id) {
//     final cleaned = id.toLowerCase().replaceAll("-", "").replaceAll(" ", "");
//     return "$cleaned@stu.smiu.edu.pk";
//   }

//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     _studentIdCtrl.dispose();
//     _passCtrl.dispose();
//     _confirmPassCtrl.dispose();
//     super.dispose();
//   }

//  Future<void> _signup() async {
//   if (!_formKey.currentState!.validate()) return;

//   if (_passCtrl.text != _confirmPassCtrl.text) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Passwords do not match")),
//     );
//     return;
//   }

//   // Use your built-in provider architecture instead of calling straight to instance
//   final authProvider = context.read<AppAuthProvider>();

//   setState(() => loading = true);

//   try {
//     final email = generateEmail(_studentIdCtrl.text.trim());

//     // 1. Create the user
//     final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
//       email: email,
//       password: _passCtrl.text.trim(),
//     );

//     // 2. Send email verification trigger 
//     await userCredential.user?.sendEmailVerification();

//     // 3. Document the initial unverified profile map inside firestore
//     await FirebaseFirestore.instance
//         .collection("users")
//         .doc(userCredential.user!.uid)
//         .set({
//       "name": _nameCtrl.text.trim(),
//       "studentId": _studentIdCtrl.text.trim(),
//       "email": email,
//       "isVerified": false,
//       "createdAt": DateTime.now(),
//     });

//     // 4. Clear instance using provider sign out if your provider features a custom method
//     // If not, keep auth.signOut() but ensure GoRouter blocks automatic progression
//     // await FirebaseAuth.instance.signOut();

//     if (!mounted) return;

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Account created! Check your email to verify.")),
//     );

//     // 5. Navigate explicitly to verification layout
//     context.go('/verify');

//   } catch (e) {
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.toString())),
//       );
//     }
//   } finally {
//     if (mounted) setState(() => loading = false);
//   }
// }
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Signup")),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               TextFormField(
//                 controller: _nameCtrl,
//                 decoration: const InputDecoration(labelText: "Full Name"),
//                 validator: (v) => v!.isEmpty ? "Enter name" : null,
//               ),
//               TextFormField(
//                 controller: _studentIdCtrl,
//                 decoration: const InputDecoration(
//                   labelText: "Student ID (BSE-23-F-093)",
//                 ),
//                 validator: (v) => v!.isEmpty ? "Enter Student ID" : null,
//               ),
//               TextFormField(
//                 controller: _passCtrl,
//                 obscureText: true,
//                 decoration: const InputDecoration(labelText: "Password"),
//                 validator: (v) =>
//                     v!.length < 6 ? "Min 6 characters" : null,
//               ),
//               TextFormField(
//                 controller: _confirmPassCtrl,
//                 obscureText: true,
//                 decoration:
//                     const InputDecoration(labelText: "Confirm Password"),
//                 validator: (v) =>
//                     v!.isEmpty ? "Confirm password" : null,
//               ),

//               const SizedBox(height: 20),

//               ElevatedButton(
//                 onPressed: loading ? null : _signup,
//                 child: loading
//                     ? const CircularProgressIndicator(color: Colors.white)
//                     : const Text("Create Account"),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }



class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key, String? initialPhone});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _studentIdCtrl = TextEditingController();
  final _departmentCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  bool loading = false;
  bool obscure1 = true;
  bool obscure2 = true;

  // Modern Theme Color Configuration matching Splash/Login
  final Color primaryGreen = const Color(0xFF0D6B4D); 
  final Color accentGreen = const Color(0xFF1B4D3E);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _studentIdCtrl.dispose();
    _departmentCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

@override
   void initState() {
     super.initState();
     _loadSavedData();
   }

  Future<void> _loadSavedData() async {
  final prefs = await SharedPreferences.getInstance();

  _nameCtrl.text = prefs.getString('saved_name') ?? '';
  _studentIdCtrl.text = prefs.getString('saved_id') ?? '';
  _departmentCtrl.text = prefs.getString('saved_dept') ?? '';
  _phoneCtrl.text = prefs.getString('saved_phone') ?? '';
  _passCtrl.text = prefs.getString('saved_pass') ?? '';

  _confirmPassCtrl.text =
      prefs.getString('saved_confirm_pass') ?? '';

  if (mounted) {
    setState(() {});
  }
}
  // ================= EMAIL GENERATOR =================
  String generateEmail(String id) {
    final cleaned = id
        .toLowerCase()
        .replaceAll("-", "")
        .replaceAll(" ", "");

    if (cleaned.isEmpty) return "yourid@stu.smiu.edu.pk";
    return "$cleaned@stu.smiu.edu.pk";
  }

  // ================= STUDENT ID VALIDATION =================
  bool isValidStudentId(String id) {
    final regex = RegExp(r'^BSE-\d{2}F-\d{3}$');
    return regex.hasMatch(id);
  }

  // ================= PASSWORD VALIDATION =================
  bool isStrongPassword(String password) {
    final regex = RegExp(
      r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$',
    );
    return regex.hasMatch(password);
  }

  // ================= SIGNUP =================
  Future<void> _signup() async {
final prefs = await SharedPreferences.getInstance();

await prefs.setString('saved_name', _nameCtrl.text.trim());
await prefs.setString('saved_id', _studentIdCtrl.text.trim());
await prefs.setString('saved_dept', _departmentCtrl.text.trim());
await prefs.setString('saved_phone', _phoneCtrl.text.trim());
await prefs.setString('saved_pass', _passCtrl.text.trim());

await prefs.setString(
  'saved_confirm_pass',
  _confirmPassCtrl.text.trim(),
);
    if (!_formKey.currentState!.validate()) return;

    if (_passCtrl.text != _confirmPassCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Passwords do not match"),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final email = generateEmail(_studentIdCtrl.text.trim());

      // CREATE ACCOUNT
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: _passCtrl.text.trim(),
      );

      // SEND EMAIL VERIFICATION
      await credential.user?.sendEmailVerification();

      // SAVE USER
      await FirebaseFirestore.instance
          .collection("users")
          .doc(credential.user!.uid)
          .set({
        "name": _nameCtrl.text.trim(),
        "studentId": _studentIdCtrl.text.trim(),
        "department": _departmentCtrl.text.trim(),
        "phone": _phoneCtrl.text.trim(),
        "email": email,
        "isVerified": false,
        "createdAt": Timestamp.now(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Verification email sent to $email",
          ),
        ),
      );

      // GO VERIFY SCREEN
      context.go('/verify');
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? "Signup failed"),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final generatedEmail = generateEmail(_studentIdCtrl.text.trim());

    return Scaffold(
      body: Stack(
        children: [
          // 1. Dynamic Campus-Green Background Gradient matching Splash & Login Screens
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accentGreen, primaryGreen],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          
          // Subtle top-accent asset decoration circle (Optional aesthetic layer)
          Positioned(
            top: -50,
            right: -50,
            child: CircleAvatar(
              radius: 130,
              backgroundColor: Colors.white.withOpacity(0.06),
            ),
          ),

          // 2. Interactive Scrollable Core UI Main Frame
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  children: [
                    // TOP INSIGNIA / WELCOME REGION
                    const Icon(
                      Icons.school_rounded,
                      size: 65,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Student Registration",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Setup your secure institutional credentials",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // 3. Main Glassmorphism Form Container Sheet
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.96),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            // ================= NAME =================
                            TextFormField(
                              controller: _nameCtrl,
                              decoration: InputDecoration(
                                labelText: "Full Name",
                                prefixIcon: Icon(Icons.person_outline_rounded, color: primaryGreen),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: primaryGreen, width: 2),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return "Enter full name";
                                }
                                if (v.trim().length < 3) {
                                  return "Name too short";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // ================= STUDENT ID =================
                            TextFormField(
                              controller: _studentIdCtrl,
                              decoration: InputDecoration(
                                labelText: "Student ID",
                                hintText: "BSE-23F-093",
                                prefixIcon: Icon(Icons.badge_outlined, color: primaryGreen),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: primaryGreen, width: 2),
                                ),
                              ),
                              onChanged: (_) {
                                setState(() {});
                              },
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return "Enter student ID";
                                }
                                if (!isValidStudentId(v.trim())) {
                                  return "Format: BSE-23F-093";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // ================= AUTO EMAIL PANEL (Optimized Premium Display) =================
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: primaryGreen.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: primaryGreen.withOpacity(0.15)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.alternate_email_rounded, color: primaryGreen, size: 22),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          "Auto-Generated Portal Email",
                                          style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          generatedEmail,
                                          style: TextStyle(
                                            color: primaryGreen,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // ================= DEPARTMENT =================
                            TextFormField(
                              controller: _departmentCtrl,
                              decoration: InputDecoration(
                                labelText: "Department",
                                hintText: "BS Software Engineering",
                                prefixIcon: Icon(Icons.school_outlined, color: primaryGreen),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: primaryGreen, width: 2),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return "Enter department";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // ================= PHONE =================
                            TextFormField(
                              controller: _phoneCtrl,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                labelText: "Phone Number",
                                hintText: "03XXXXXXXXX",
                                prefixIcon: Icon(Icons.phone_android_rounded, color: primaryGreen),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: primaryGreen, width: 2),
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return "Enter phone number";
                                }
                                if (!RegExp(r'^03\d{9}$').hasMatch(v.trim())) {
                                  return "Invalid Pakistani phone number";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // ================= PASSWORD =================
                            TextFormField(
                              controller: _passCtrl,
                              obscureText: obscure1,
                              decoration: InputDecoration(
                                labelText: "Password",
                                prefixIcon: Icon(Icons.lock_open_rounded, color: primaryGreen),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: primaryGreen, width: 2),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    obscure1 ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                    color: Colors.grey,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      obscure1 = !obscure1;
                                    });
                                  },
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return "Enter password";
                                }
                                if (!isStrongPassword(v)) {
                                  return "Requires 8+ chars (Upper, Lower, Number & Symbol)";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // ================= CONFIRM PASSWORD =================
                            TextFormField(
                              controller: _confirmPassCtrl,
                              obscureText: obscure2,
                              decoration: InputDecoration(
                                labelText: "Confirm Password",
                                prefixIcon: Icon(Icons.lock_outline_rounded, color: primaryGreen),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: primaryGreen, width: 2),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    obscure2 ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                    color: Colors.grey,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      obscure2 = !obscure2;
                                    });
                                  },
                                ),
                              ),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return "Confirm password";
                                }
                                if (v != _passCtrl.text) {
                                  return "Passwords do not match";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 26),

                            // ================= CALL TO ACTION SUBMIT BUTTON =================
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryGreen,
                                  foregroundColor: Colors.white,
                                  elevation: 1,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: loading ? null : _signup,
                                child: loading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : const Text(
                                        "CREATE ACCOUNT",
                                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 18),

                            // ROUTE LINK BACK TO LOGIN 
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Already registered? ",
                                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                ),
                                GestureDetector(
                                  onTap: () => context.go('/auth/login'),
                                  child: Text(
                                    "Sign In",
                                    style: TextStyle(
                                      color: primaryGreen,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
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

// class SignupScreen extends StatefulWidget {
//   const SignupScreen({super.key});

//   @override
//   State<SignupScreen> createState() => _SignupScreenState();
// }

// class _SignupScreenState extends State<SignupScreen> {
//   final _formKey = GlobalKey<FormState>();

//   final _nameCtrl = TextEditingController();
//   final _studentIdCtrl = TextEditingController();
//   final _departmentCtrl = TextEditingController();
//   final _phoneCtrl = TextEditingController();
//   final _passCtrl = TextEditingController();
//   final _confirmPassCtrl = TextEditingController();

//   bool loading = false;
//   bool obscure1 = true;
//   bool obscure2 = true;

//   // ================= EMAIL GENERATOR =================
//   String generateEmail(String id) {
//     final cleaned = id
//         .toLowerCase()
//         .replaceAll("-", "")
//         .replaceAll(" ", "");

//     return "$cleaned@stu.smiu.edu.pk";
//   }

//   // ================= STUDENT ID VALIDATION =================
//   bool isValidStudentId(String id) {
//     final regex = RegExp(r'^BSE-\d{2}F-\d{3}$');
//     return regex.hasMatch(id);
//   }

//   // ================= PASSWORD VALIDATION =================
//   bool isStrongPassword(String password) {
//     final regex = RegExp(
//       r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$',
//     );

//     return regex.hasMatch(password);
//   }

//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     _studentIdCtrl.dispose();
//     _departmentCtrl.dispose();
//     _phoneCtrl.dispose();
//     _passCtrl.dispose();
//     _confirmPassCtrl.dispose();
//     super.dispose();
//   }

//   // ================= SIGNUP =================
//   Future<void> _signup() async {
//     if (!_formKey.currentState!.validate()) return;

//     if (_passCtrl.text != _confirmPassCtrl.text) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Passwords do not match"),
//         ),
//       );
//       return;
//     }

//     setState(() => loading = true);

//     try {
//       final email = generateEmail(_studentIdCtrl.text.trim());

//       // CREATE ACCOUNT
//       final credential =
//           await FirebaseAuth.instance.createUserWithEmailAndPassword(
//         email: email,
//         password: _passCtrl.text.trim(),
//       );

//       // SEND EMAIL VERIFICATION
//       await credential.user?.sendEmailVerification();

//       // SAVE USER
//       await FirebaseFirestore.instance
//           .collection("users")
//           .doc(credential.user!.uid)
//           .set({
//         "name": _nameCtrl.text.trim(),
//         "studentId": _studentIdCtrl.text.trim(),
//         "department": _departmentCtrl.text.trim(),
//         "phone": _phoneCtrl.text.trim(),
//         "email": email,
//         "isVerified": false,
//         "createdAt": Timestamp.now(),
//       });

//       if (!mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             "Verification email sent to $email",
//           ),
//         ),
//       );

//       // GO VERIFY SCREEN
//       context.go('/verify');
//     } on FirebaseAuthException catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(e.message ?? "Signup failed"),
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(e.toString()),
//         ),
//       );
//     }

//     if (mounted) {
//       setState(() => loading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final generatedEmail =
//         generateEmail(_studentIdCtrl.text.trim());

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Student Signup"),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [

//               // ================= NAME =================
//               TextFormField(
//                 controller: _nameCtrl,
//                 decoration: const InputDecoration(
//                   labelText: "Full Name",
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: (v) {
//                   if (v == null || v.trim().isEmpty) {
//                     return "Enter full name";
//                   }

//                   if (v.trim().length < 3) {
//                     return "Name too short";
//                   }

//                   return null;
//                 },
//               ),

//               const SizedBox(height: 16),

//               // ================= STUDENT ID =================
//               TextFormField(
//                 controller: _studentIdCtrl,
//                 decoration: const InputDecoration(
//                   labelText: "Student ID",
//                   hintText: "BSE-23F-093",
//                   border: OutlineInputBorder(),
//                 ),
//                 onChanged: (_) {
//                   setState(() {});
//                 },
//                 validator: (v) {
//                   if (v == null || v.trim().isEmpty) {
//                     return "Enter student ID";
//                   }

//                   if (!isValidStudentId(v.trim())) {
//                     return "Format: BSE-23F-093";
//                   }

//                   return null;
//                 },
//               ),

//               const SizedBox(height: 16),

//               // ================= AUTO EMAIL =================
//               TextFormField(
//                 enabled: false,
//                 decoration: InputDecoration(
//                   labelText: "University Email",
//                   border: const OutlineInputBorder(),
//                   hintText: generatedEmail,
//                 ),
//               ),

//               const SizedBox(height: 16),

//               // ================= DEPARTMENT =================
//               TextFormField(
//                 controller: _departmentCtrl,
//                 decoration: const InputDecoration(
//                   labelText: "Department",
//                   hintText: "BS Software Engineering",
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: (v) {
//                   if (v == null || v.trim().isEmpty) {
//                     return "Enter department";
//                   }

//                   return null;
//                 },
//               ),

//               const SizedBox(height: 16),

//               // ================= PHONE =================
//               TextFormField(
//                 controller: _phoneCtrl,
//                 keyboardType: TextInputType.phone,
//                 decoration: const InputDecoration(
//                   labelText: "Phone Number",
//                   hintText: "03XXXXXXXXX",
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: (v) {
//                   if (v == null || v.trim().isEmpty) {
//                     return "Enter phone number";
//                   }

//                   if (!RegExp(r'^03\d{9}$').hasMatch(v.trim())) {
//                     return "Invalid Pakistani phone number";
//                   }

//                   return null;
//                 },
//               ),

//               const SizedBox(height: 16),

//               // ================= PASSWORD =================
//               TextFormField(
//                 controller: _passCtrl,
//                 obscureText: obscure1,
//                 decoration: InputDecoration(
//                   labelText: "Password",
//                   border: const OutlineInputBorder(),
//                   suffixIcon: IconButton(
//                     icon: Icon(
//                       obscure1
//                           ? Icons.visibility_off
//                           : Icons.visibility,
//                     ),
//                     onPressed: () {
//                       setState(() {
//                         obscure1 = !obscure1;
//                       });
//                     },
//                   ),
//                 ),
//                 validator: (v) {
//                   if (v == null || v.isEmpty) {
//                     return "Enter password";
//                   }

//                   if (!isStrongPassword(v)) {
//                     return "Use 8+ chars, upper, lower, number & symbol";
//                   }

//                   return null;
//                 },
//               ),

//               const SizedBox(height: 16),

//               // ================= CONFIRM PASSWORD =================
//               TextFormField(
//                 controller: _confirmPassCtrl,
//                 obscureText: obscure2,
//                 decoration: InputDecoration(
//                   labelText: "Confirm Password",
//                   border: const OutlineInputBorder(),
//                   suffixIcon: IconButton(
//                     icon: Icon(
//                       obscure2
//                           ? Icons.visibility_off
//                           : Icons.visibility,
//                     ),
//                     onPressed: () {
//                       setState(() {
//                         obscure2 = !obscure2;
//                       });
//                     },
//                   ),
//                 ),
//                 validator: (v) {
//                   if (v == null || v.isEmpty) {
//                     return "Confirm password";
//                   }

//                   if (v != _passCtrl.text) {
//                     return "Passwords do not match";
//                   }

//                   return null;
//                 },
//               ),

//               const SizedBox(height: 30),

//               // ================= BUTTON =================
//               SizedBox(
//                 width: double.infinity,
//                 height: 55,
//                 child: ElevatedButton(
//                   onPressed: loading ? null : _signup,
//                   child: loading
//                       ? const CircularProgressIndicator(
//                           color: Colors.white,
//                         )
//                       : const Text(
//                           "Create Account",
//                           style: TextStyle(fontSize: 16),
//                         ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class ForgotPasswordScreen extends StatefulWidget {
//   const ForgotPasswordScreen({super.key});
//   @override
//   State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
// }

// class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
//   final _emailCtrl = TextEditingController();
//   bool _sent = false;

//   static const Color _brandColor = Color(0xFF0F766E);
//   static const Color _bgColor = Color(0xFFF8FAFC);

//   @override
//   void dispose() {
//     _emailCtrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final auth = context.watch<AppAuthProvider>();

//     return Scaffold(
//       backgroundColor: _bgColor,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new_rounded,
//               color: Colors.black87, size: 20),
//           onPressed: () => context.go('/auth/login'),
//         ),
//         title: const Text('Reset Security',
//             style: TextStyle(
//                 color: Colors.black87,
//                 fontWeight: FontWeight.bold,
//                 fontSize: 18)),
//       ),
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(24),
//             child: Container(
//               padding: const EdgeInsets.all(24),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(20),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.04),
//                     blurRadius: 16,
//                     offset: const Offset(0, 8),
//                   ),
//                 ],
//               ),
//               child: _sent
//                   ? Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         CircleAvatar(
//                           radius: 32,
//                           backgroundColor: _brandColor.withOpacity(0.1),
//                           child: const Icon(Icons.mark_email_read_outlined,
//                               color: _brandColor, size: 32),
//                         ),
//                         const SizedBox(height: 20),
//                         const Text('Recovery Email Sent',
//                             style: TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.black87)),
//                         const SizedBox(height: 8),
//                         const Text(
//                           'Check your university email account for instructions to change your security key.',
//                           textAlign: TextAlign.center,
//                           style: TextStyle(
//                               color: Colors.black54, fontSize: 13, height: 1.4),
//                         ),
//                         const SizedBox(height: 24),
//                         SizedBox(
//                           width: double.infinity,
//                           child: ElevatedButton(
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: _brandColor,
//                               foregroundColor: Colors.white,
//                               padding: const EdgeInsets.symmetric(vertical: 14),
//                               shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(12)),
//                               elevation: 0,
//                             ),
//                             onPressed: () => context.go('/auth/login'),
//                             child: const Text('Back to Login',
//                                 style: TextStyle(fontWeight: FontWeight.bold)),
//                           ),
//                         ),
//                       ],
//                     )
//                   : Column(
//                       mainAxisSize: MainAxisSize.min,
//                       crossAxisAlignment: CrossAxisAlignment.stretch,
//                       children: [
//                         const Text('Recover Password',
//                             style: TextStyle(
//                                 fontSize: 20,
//                                 fontWeight: FontWeight.w700,
//                                 color: Colors.black87)),
//                         const SizedBox(height: 6),
//                         const Text(
//                             "Provide your system email to receive a password recovery trigger.",
//                             style:
//                                 TextStyle(color: Colors.black45, fontSize: 12)),
//                         const SizedBox(height: 24),
//                         AppTextField(
//                             controller: _emailCtrl,
//                             label: 'Registered Email',
//                             hint: 'youraccount@smiu.edu.pk',
//                             keyboardType: TextInputType.emailAddress),
//                         if (auth.error != null) ...[
//                           const SizedBox(height: 12),
//                           AppErrorBanner(message: auth.error!)
//                         ],
//                         const SizedBox(height: 24),
//                         ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: _brandColor,
//                             foregroundColor: Colors.white,
//                             padding: const EdgeInsets.symmetric(vertical: 15),
//                             shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12)),
//                             elevation: 0,
//                           ),
//                           onPressed: auth.isLoading
//                               ? null
//                               : () async {
//                                   final ok = await auth.sendPasswordResetEmail(
//                                       _emailCtrl.text.trim());
//                                   if (ok) setState(() => _sent = true);
//                                 },
//                           child: auth.isLoading
//                               ? const SizedBox(
//                                   width: 20,
//                                   height: 20,
//                                   child: CircularProgressIndicator(
//                                       color: Colors.white, strokeWidth: 2))
//                               : const Text('Send Recovery Link',
//                                   style: TextStyle(
//                                       fontSize: 15,
//                                       fontWeight: FontWeight.bold)),
//                         ),
//                       ],
//                     ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }



// Assuming standard provider wrapper configuration based on your code context
// Replace with the exact import path of your AppAuthProvider file
// import 'package:lost_found_campus/providers/app_auth_provider.dart'; 

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _sent = false;

  // Modern Theme Color Configuration matching Splash/Login/Signup
  final Color primaryGreen = const Color(0xFF0D6B4D); 
  final Color accentGreen = const Color(0xFF1B4D3E);

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();

    return Scaffold(
      body: Stack(
        children: [
          // 1. Dynamic Campus-Green Background Gradient matching Signup Screen
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accentGreen, primaryGreen],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          
          // Subtle top-accent asset decoration circle
          Positioned(
            top: -50,
            right: -50,
            child: CircleAvatar(
              radius: 130,
              backgroundColor: Colors.white.withOpacity(0.06),
            ),
          ),

          // Back Arrow Button integrated neatly on top of stack
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0, top: 8.0),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 22),
                  onPressed: () => context.go('/auth/login'),
                ),
              ),
            ),
          ),

          // 2. Interactive Scrollable Core UI Main Frame
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  children: [
                    // TOP INSIGNIA / WELCOME REGION
                    const Icon(
                      Icons.lock_reset_rounded,
                      size: 65,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Reset Security",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _sent 
                          ? "Check your inbox for next steps"
                          : "Recover your forgotten institutional access keys",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),

                    // 3. Main Glassmorphism Form Container Sheet
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.96),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: _sent
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 36,
                                  backgroundColor: primaryGreen.withOpacity(0.1),
                                  child: Icon(Icons.mark_email_read_outlined,
                                      color: primaryGreen, size: 36),
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  'Recovery Email Sent',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Check your university email account for instructions to change your security key.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: Colors.black54, fontSize: 13, height: 1.4),
                                ),
                                const SizedBox(height: 26),
                                SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryGreen,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14)),
                                      elevation: 1,
                                    ),
                                    onPressed: () => context.go('/auth/login'),
                                    child: const Text(
                                      'BACK TO LOGIN',
                                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  'Recover Password',
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black87),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                    "Provide your system email to receive a password recovery trigger.",
                                    style: TextStyle(color: Colors.black45, fontSize: 12)),
                                const SizedBox(height: 24),
                                
                                // ================= REGISTERED EMAIL =================
                                AppTextField(
                                    controller: _emailCtrl,
                                    label: 'Registered Email',
                                    hint: 'youraccount@smiu.edu.pk',
                                    keyboardType: TextInputType.emailAddress),
                                
                                if (auth.error != null) ...[
                                  const SizedBox(height: 12),
                                  AppErrorBanner(message: auth.error!)
                                ],
                                const SizedBox(height: 26),
                                
                                // ================= CALL TO ACTION SUBMIT BUTTON =================
                                SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryGreen,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14)),
                                      elevation: 1,
                                    ),
                                    onPressed: auth.isLoading
                                        ? null
                                        : () async {
                                            final ok = await auth.sendPasswordResetEmail(
                                                _emailCtrl.text.trim());
                                            if (ok) setState(() => _sent = true);
                                          },
                                    child: auth.isLoading
                                        ? const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                                color: Colors.white, strokeWidth: 2.5),
                                          )
                                        : const Text(
                                            'SEND RECOVERY LINK',
                                            style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.5),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                
                                // ROUTE LINK BACK TO LOGIN
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "Remember password? ",
                                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                                    ),
                                    GestureDetector(
                                      onTap: () => context.go('/auth/login'),
                                      child: Text(
                                        "Sign In",
                                        style: TextStyle(
                                          color: primaryGreen,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  ],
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