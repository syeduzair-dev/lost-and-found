// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
// import '../../models/models.dart';
// import '../../providers/providers.dart';
// import '../../services/items_service.dart';
// import '../../services/services.dart';
// import '../../widgets/widgets.dart';
// import '../../main.dart';

// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});

//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }

// class _ProfileScreenState extends State<ProfileScreen>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabCtrl;

//   @override
//   void initState() {
//     super.initState();
//     _tabCtrl = TabController(length: 2, vsync: this);
//   }

//   @override
//   void dispose() {
//     _tabCtrl.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final auth = context.watch<AppAuthProvider>();
//     final user = auth.userProfile;

//     if (user == null) {
//       return const Scaffold(body: Center(child: CircularProgressIndicator()));
//     }

//     return Scaffold(
//       body: NestedScrollView(
//         headerSliverBuilder: (context, innerScrolled) => [
//           SliverAppBar(
//             expandedHeight: 260,
//             pinned: true,
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back_ios_new_rounded),
//               onPressed: () => context.go('/home'),
//             ),
//             actions: [
//               IconButton(
//                 icon: const Icon(Icons.settings_rounded),
//                 onPressed: () => context.go('/settings'),
//               ),
//             ],
//             flexibleSpace: FlexibleSpaceBar(
//               background: _buildHeader(context, user),
//             ),
//             bottom: TabBar(
//               controller: _tabCtrl,
//               labelColor: AppTheme.primaryBlue,
//               unselectedLabelColor: const Color(0xFF94A3B8),
//               indicatorColor: AppTheme.primaryBlue,
//               indicatorSize: TabBarIndicatorSize.label,
//               tabs: const [
//                 Tab(text: 'My Posts'),
//                 Tab(text: 'My Claims'),
//               ],
//             ),
//           ),
//         ],
//         body: TabBarView(
//           controller: _tabCtrl,
//           children: [
//             _PostsTab(userId: user.uid),
//             _ClaimsTab(userId: user.uid),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader(BuildContext context, UserModel user) {
//     return Container(
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//           colors: [AppTheme.primaryBlue, Color(0xFF1D4ED8)],
//         ),
//       ),
//       child: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
//           child: Column(
//             children: [
//               Stack(
//                 children: [
//                   AvatarCircle(
//                     imageUrl: user.photoUrl,
//                     name: user.name,
//                     size: 76,
//                     fontSize: 28,
//                   ),
//                   Positioned(
//                     bottom: 0, right: 0,
//                     child: GestureDetector(
//                       onTap: () => context.go('/profile/edit'),
//                       child: Container(
//                         width: 26, height: 26,
//                         decoration: const BoxDecoration(
//                           color: Colors.white,
//                           shape: BoxShape.circle,
//                         ),
//                         child: const Icon(Icons.edit_rounded, size: 14, color: AppTheme.primaryBlue),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 10),
//               Text(
//                 user.name,
//                 style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
//               ),
//               const SizedBox(height: 2),
//               Text(
//                 user.email,
//                 style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13),
//               ),
//               if (user.department != null) ...[
//                 const SizedBox(height: 2),
//                 Text(
//                   '${user.department} · ${user.studentId ?? ""}',
//                   style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12),
//                 ),
//               ],
//               const SizedBox(height: 14),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   _StatChip(value: user.postsCount, label: 'Posts'),
//                   _StatDivider(),
//                   _StatChip(value: user.claimsCount, label: 'Claims'),
//                   _StatDivider(),
//                   _StatChip(value: user.resolvedCount, label: 'Resolved'),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _StatChip extends StatelessWidget {
//   final int value;
//   final String label;
//   const _StatChip({required this.value, required this.label});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Text('$value', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
//         Text(label, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
//       ],
//     );
//   }
// }

// class _StatDivider extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) => Container(
//     width: 1, height: 28,
//     margin: const EdgeInsets.symmetric(horizontal: 24),
//     color: Colors.white.withOpacity(0.3),
//   );
// }

// class _PostsTab extends StatelessWidget {
//   final String userId;
//   const _PostsTab({required this.userId});

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<List<ItemModel>>(
//       stream: ItemsService().getUserItems(userId),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return ListView.builder(
//             padding: const EdgeInsets.all(16),
//             itemCount: 3,
//             itemBuilder: (_, __) => const Padding(padding: EdgeInsets.only(bottom: 10), child: ShimmerItemCard()),
//           );
//         }
//         final items = snapshot.data!;
//         if (items.isEmpty) {
//           return EmptyState(
//             emoji: '📭',
//             title: 'No posts yet',
//             subtitle: 'Post a lost or found item to help the campus community.',
//             actionLabel: 'Post an Item',
//             onAction: () => context.go('/post-item'),
//           );
//         }
//         return ListView.separated(
//           padding: const EdgeInsets.all(16),
//           itemCount: items.length,
//           separatorBuilder: (_, __) => const SizedBox(height: 10),
//           itemBuilder: (context, i) => ItemCard(
//             item: items[i],
//             onTap: () => context.go('/item/${items[i].id}'),
//           ),
//         );
//       },
//     );
//   }
// }

// class _ClaimsTab extends StatelessWidget {
//   final String userId;
//   const _ClaimsTab({required this.userId});

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder<List<ClaimModel>>(
//       stream: ClaimsService().getUserClaims(userId),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }
//         final claims = snapshot.data!;
//         if (claims.isEmpty) {
//           return const EmptyState(
//             emoji: '📋',
//             title: 'No claims yet',
//             subtitle: 'When you claim a found item, it will appear here.',
//           );
//         }
//         return ListView.separated(
//           padding: const EdgeInsets.all(16),
//           itemCount: claims.length,
//           separatorBuilder: (_, __) => const SizedBox(height: 10),
//           itemBuilder: (context, i) => _ClaimCard(claim: claims[i]),
//         );
//       },
//     );
//   }
// }

// class _ClaimCard extends StatelessWidget {
//   final ClaimModel claim;
//   const _ClaimCard({required this.claim});

//   Color get _statusColor {
//     switch (claim.status) {
//       case ClaimStatus.pending: return const Color(0xFFF59E0B);
//       case ClaimStatus.approved: return const Color(0xFF16A34A);
//       case ClaimStatus.rejected: return const Color(0xFFDC2626);
//     }
//   }

//   String get _statusLabel {
//     switch (claim.status) {
//       case ClaimStatus.pending: return 'Pending';
//       case ClaimStatus.approved: return 'Approved';
//       case ClaimStatus.rejected: return 'Rejected';
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(14),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     claim.itemTitle,
//                     style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
//                   ),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: _statusColor.withOpacity(0.12),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     _statusLabel,
//                     style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _statusColor),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 6),
//             Text(
//               claim.message,
//               style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.4),
//               maxLines: 2,
//               overflow: TextOverflow.ellipsis,
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 const Icon(Icons.calendar_today_rounded, size: 12, color: Color(0xFF94A3B8)),
//                 const SizedBox(width: 4),
//                 Text(
//                   _formatDate(claim.createdAt),
//                   style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
//                 ),
//                 const SizedBox(width: 12),
//                 if (claim.proofUrl != null) ...[
//                   const Icon(Icons.attach_file_rounded, size: 12, color: Color(0xFF94A3B8)),
//                   const Text(' Proof attached', style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
//                 ],
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   String _formatDate(DateTime dt) =>
//       '${dt.day}/${dt.month}/${dt.year}';
// }




import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/items_service.dart';
import '../../services/services.dart';
import '../../widgets/widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Premium UI Color Palette to match exactly with your SMIU Splash Theme
  static const Color brandGreen = Color(0xFF0D6B4D);
  static const Color brandGreenDark = Color(0xFF084B35);
  static const Color surfaceLight = Color(0xFFF8FAFC);
  static const Color textDark = Color(0xFF1E293B);
  static const Color textMuted = Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final user = auth.userProfile;

    if (user == null) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(brandGreen),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white, // Pure white body
      body: NestedScrollView(
        headerSliverBuilder: (context, innerScrolled) => [
          // ── PREMIUM APP BAR ───────────────────────────────────────
          SliverAppBar(
            expandedHeight: 280, // Slightly taller for stats
            pinned: true,
            elevation: 0, // Zero elevation for blending
            backgroundColor: brandGreen,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.15),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: Colors.white),
                  onPressed: () => context.go('/home'),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.white.withOpacity(0.15),
                  child: IconButton(
                    icon: const Icon(Icons.settings_rounded, size: 18, color: Colors.white),
                    onPressed: () => context.go('/settings'),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _buildHeader(context, user),
            ),
            // ── MODERN TAB BAR CAPSULE ────────────────────────────────
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(50),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: TabBar(
                  controller: _tabCtrl,
                  labelColor: brandGreen,
                  unselectedLabelColor: textMuted,
                  indicatorColor: brandGreen,
                  indicatorWeight: 3.5,
                  indicatorSize: TabBarIndicatorSize.label,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                  tabs: const [
                    Tab(text: 'My Posts'),
                    Tab(text: 'My Claims'),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: Container(
          color: Colors.white, // Ensure body is pure white
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              _PostsTab(userId: user.uid),
              _ClaimsTab(userId: user.uid),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, UserModel user) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [brandGreen, brandGreenDark],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Avatar with Shadow & Edit Icon
              Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: AvatarCircle(
                      imageUrl: user.photoUrl,
                      name: user.name,
                      size: 80,
                      fontSize: 30,
                    ),
                  ),
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: () => context.go('/profile/edit'),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                            )
                          ],
                        ),
                        child: const Icon(Icons.edit_rounded, size: 14, color: brandGreen),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                user.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                user.email,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                ),
              ),
              if (user.department != null) ...[
                const SizedBox(height: 4),
                // Small Department Tag
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${user.department}  |  ${user.studentId ?? ""}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              // Glassmorphic Stats Panel
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _StatChip(value: user.postsCount, label: 'Posts'),
                    _StatDivider(),
                    _StatChip(value: user.claimsCount, label: 'Claims'),
                    _StatDivider(),
                    _StatChip(value: user.resolvedCount, label: 'Resolved'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final int value;
  final String label;
  const _StatChip({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.65), fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 24,
        color: Colors.white.withOpacity(0.15),
      );
}

class _PostsTab extends StatelessWidget {
  final String userId;
  const _PostsTab({required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ItemModel>>(
      stream: ItemsService().getUserItems(userId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return ListView.builder(
            padding: const EdgeInsets.all(20), // Standardized padding
            itemCount: 3,
            itemBuilder: (_, __) => const Padding(
              padding: EdgeInsets.only(bottom: 12), // Consistent separation
              child: ShimmerItemCard(),
            ),
          );
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return EmptyState(
            emoji: '📭',
            title: 'No posts yet',
            subtitle: 'Post a lost or found item to help the SMIU community.',
            actionLabel: 'Post an Item',
            onAction: () => context.go('/post-item'),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(20), // Standardized padding
          physics: const BouncingScrollPhysics(), // Premium feel
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12), // Consistent separation
          itemBuilder: (context, i) => ItemCard(
            item: items[i],
            onTap: () => context.go('/item/${items[i].id}'),
          ),
        );
      },
    );
  }
}

class _ClaimsTab extends StatelessWidget {
  final String userId;
  const _ClaimsTab({required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ClaimModel>>(
      stream: ClaimsService().getUserClaims(userId),
      builder: (context, snapshot) {
        
        // ✅ 1. LOADING (ONLY FIRST TIME)
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF0D6B4D),
            ),
          );
        }

        // ✅ 2. ERROR
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              "Failed to load claims",
              style: TextStyle(color: Colors.red),
            ),
          );
        }
        

        // ✅ 3. DATA SAFE HANDLING
        final claims = snapshot.data ?? [];

        // ✅ 4. EMPTY STATE
        if (claims.isEmpty) {
          return const EmptyState(
            emoji: '📋',
            title: 'No claims yet',
            subtitle: 'Your claims will appear here.',
          );
        }

        // ✅ 5. LIST
        return ListView.separated(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          itemCount: claims.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            return _ClaimCard(claim: claims[i]);
          },
        );
      },
    );
  }
}
class _ClaimCard extends StatelessWidget {
  final ClaimModel claim;
  const _ClaimCard({required this.claim});

  Color get _statusColor {
    switch (claim.status) {
      case ClaimStatus.pending: return const Color(0xFFD97706); // Darker warm amber
      case ClaimStatus.approved: return const Color(0xFF16A34A); // Standard safe green
      case ClaimStatus.rejected: return const Color(0xFFDC2626); // Strong alert red
    }
  }

  String get _statusLabel {
    switch (claim.status) {
      case ClaimStatus.pending: return 'Pending';
      case ClaimStatus.approved: return 'Approved';
      case ClaimStatus.rejected: return 'Rejected';
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title and Status Tag
            Row(
              children: [
                Expanded(
                  child: Text(
                    claim.itemTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor.withOpacity(0.2), width: 1),
                  ),
                  child: Text(
                    _statusLabel,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Message (shorter)
            Text(
              claim.message,
              style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.4),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 14),
            // Sleek Divider
            Divider(color: const Color(0xFFF1F5F9), height: 1),
            const SizedBox(height: 10),
            // Date & Proof Info
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 12, color: Color(0xFF94A3B8)),
                const SizedBox(width: 6),
                Text(
                  _formatDate(claim.createdAt),
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
                ),
                const Spacer(),
                if (claim.proofUrl != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.attach_file_rounded, size: 11, color: Color(0xFF64748B)),
                        SizedBox(width: 2),
                        Text(
                          'Proof Attached',
                          style: TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';
}