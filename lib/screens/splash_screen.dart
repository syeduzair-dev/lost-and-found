// // ============================================================
// // SPLASH SCREEN
// // ============================================================
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
// import '../providers/providers.dart';
// import '../main.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen>
//     with TickerProviderStateMixin {
//   late AnimationController _logoController;
//   late AnimationController _dotsController;
//   late Animation<double> _logoScale;
//   late Animation<double> _logoOpacity;

//   @override
//   void initState() {
//     super.initState();

//     _logoController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//     _dotsController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     )..repeat(reverse: true);

//     _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
//       CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
//     );
//     _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _logoController, curve: Curves.easeIn),
//     );

//     _logoController.forward();

//     Future.delayed(const Duration(seconds: 2), () {
//       if (!mounted) return;
//       final auth = context.read<AppAuthProvider>();
//       if (auth.isAuthenticated) {
//         context.go('/home');
//       } else {
//         context.go('/auth/login');
//       }
//     });
//   }

//   @override
//   void dispose() {
//     _logoController.dispose();
//     _dotsController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppTheme.primaryBlue,
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             AnimatedBuilder(
//               animation: _logoController,
//               builder: (context, child) {
//                 return Transform.scale(
//                   scale: _logoScale.value,
//                   child: Opacity(
//                     opacity: _logoOpacity.value,
//                     child: child,
//                   ),
//                 );
//               },
//               child: Container(
//                 width: 88,
//                 height: 88,
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.18),
//                   borderRadius: BorderRadius.circular(28),
//                 ),
//                 child: const Center(
//                   child: Text('🔍', style: TextStyle(fontSize: 44)),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 20),
//             const Text(
//               'Lost & Found',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 26,
//                 fontWeight: FontWeight.w800,
//                 letterSpacing: -0.5,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               'Campus',
//               style: TextStyle(
//                 color: Colors.white.withOpacity(0.8),
//                 fontSize: 15,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             const SizedBox(height: 60),
//             _AnimatedDots(controller: _dotsController),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _AnimatedDots extends StatelessWidget {
//   final AnimationController controller;
//   const _AnimatedDots({required this.controller});

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: List.generate(3, (index) {
//         return AnimatedBuilder(
//           animation: controller,
//           builder: (context, child) {
//             final delay = index * 0.2;
//             final t = ((controller.value - delay).clamp(0.0, 1.0));
//             return Transform.translate(
//               offset: Offset(0, -6 * t),
//               child: child,
//             );
//           },
//           child: Container(
//             margin: const EdgeInsets.symmetric(horizontal: 4),
//             width: 8,
//             height: 8,
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.9 - index * 0.2),
//               shape: BoxShape.circle,
//             ),
//           ),
//         );
//       }),
//     );
//   }
// }


// // ============================================================
// // SPLASH SCREEN (ALWAYS GO TO LOGIN)
// // ============================================================
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen>
//     with TickerProviderStateMixin {
//   late AnimationController _logoController;
//   late AnimationController _dotsController;
//   late Animation<double> _logoScale;
//   late Animation<double> _logoOpacity;

//   @override
//   void initState() {
//     super.initState();

//     _logoController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );

//     _dotsController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     )..repeat(reverse: true);

//     _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
//       CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
//     );

//     _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _logoController, curve: Curves.easeIn),
//     );

//     _logoController.forward();

//     // 🔥 ALWAYS GO TO LOGIN SCREEN
//     Future.delayed(const Duration(seconds: 20), () {
//       if (!mounted) return;
//       context.go('/auth/login');
//     });
//   }

//   @override
//   void dispose() {
//     _logoController.dispose();
//     _dotsController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,

//         // 🔹 Background Image
//         decoration: const BoxDecoration(
//           image: DecorationImage(
//             image: AssetImage('assets/images/image.png'),
//             fit: BoxFit.cover,
//           ),
//         ),

//         // 🔹 Gradient Overlay
//         child: Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [
//                 Colors.black.withValues(alpha: 0.7),
//                 Colors.black.withValues(alpha: 0.3),
//                 Colors.transparent,
//               ],
//               begin: Alignment.bottomCenter,
//               end: Alignment.topCenter,
//             ),
//           ),

//           child: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
                
//                 // 🔹 Animated Logo
//                 AnimatedBuilder(
//                   animation: _logoController,
//                   builder: (context, child) {
//                     return Transform.scale(
//                       scale: _logoScale.value,
//                       child: Opacity(
//                         opacity: _logoOpacity.value,
//                         child: child,
//                       ),
//                     );
//                   },
//                   child: Container(
//                     width: 90,
//                     height: 90,
//                     decoration: BoxDecoration(
//                       color: Colors.white.withValues(alpha:0.2),
//                       borderRadius: BorderRadius.circular(25),
//                     ),
//                     child: const Center(
//                       child: Text(
//                         '🔍',
//                         style: TextStyle(fontSize: 42),
//                       ),
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 20),

//                 const Text(
//                   'Lost & Found',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 26,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),

//                 const SizedBox(height: 4),

//                 Text(
//                   'Campus',
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.8),
//                     fontSize: 14,
//                   ),
//                 ),

//                 const SizedBox(height: 60),

//                 // 🔹 Animated Dots
//                 _AnimatedDots(controller: _dotsController),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ============================================================
// // DOTS ANIMATION
// // ============================================================
// class _AnimatedDots extends StatelessWidget {
//   final AnimationController controller;
//   const _AnimatedDots({required this.controller});

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: List.generate(3, (index) {
//         return AnimatedBuilder(
//           animation: controller,
//           builder: (context, child) {
//             final delay = index * 0.2;
//             final t = (controller.value - delay).clamp(0.0, 1.0);

//             return Transform.translate(
//               offset: Offset(0, -6 * t),
//               child: child,
//             );
//           },
//           child: Container(
//             margin: const EdgeInsets.symmetric(horizontal: 4),
//             width: 8,
//             height: 8,
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.9),
//               shape: BoxShape.circle,
//             ),
//           ),
//         );
//       }),
//     );
//   }
// }
// ============================================================
// SPLASH SCREEN (FIXED FULL SCREEN + BACKGROUND IMAGE)
// ============================================================

import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  static const Color _green = Color(0xFF0D6B4D);

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  int _loadingPercent = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    );

    _fadeController.forward();
    _progressController.forward();

    _startLoading();

    Future.delayed(const Duration(milliseconds: 4200), () {
      if (!mounted) return;
      context.go('/auth/login');
    });
  }

  void _startLoading() {
    _timer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (!mounted) return;

      setState(() {
        if (_loadingPercent < 100) {
          _loadingPercent++;
        } else {
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _progressController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [

          // ── BACKGROUND IMAGE (FIXED) ─────
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_mosque.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: Colors.white);
              },
            ),
          ),

          // ── GREEN + WHITE OVERLAY ────────
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white70,
                    Color(0xFFE8F5E9),
                    Color(0xFFC8E6C9),
                  ],
                ),
              ),
            ),
          ),

          // ── CONTENT ──────────────────────
          FadeTransition(
            opacity: _fadeAnimation,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    // ── LOGO ─────────────
                    Image.asset(
                      'assets/images/smiu_logo.png',
                      width: 90,
                      height: 90,
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'SMIU',
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w900,
                        color: _green,
                        letterSpacing: 2,
                      ),
                    ),

                    const Text(
                      'LOST & FOUND',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                        letterSpacing: 2,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ── MAIN IMAGE ─────────
                    SizedBox(
                      width: size.width,
                      height: size.height * 0.35,
                      child: Image.asset(
                        'assets/images/splash_illustration.png',
                        fit: BoxFit.contain,
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Reconnecting You with\nYour Belongings',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ── LOADING ───────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Loading...'),
                        Text(
                          '$_loadingPercent%',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _green,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: AnimatedBuilder(
                        animation: _progressAnimation,
                        builder: (_, __) {
                          return LinearProgressIndicator(
                            value: _progressAnimation.value,
                            minHeight: 8,
                            backgroundColor: Colors.white,
                            valueColor:
                                const AlwaysStoppedAnimation(_green),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Version 1.0.1 | © 2026 SMI University',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.black45,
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


