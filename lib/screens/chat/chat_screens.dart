// // ============================================================
// // CLAIM SCREEN
// // ============================================================
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:provider/provider.dart';
// import 'package:image_picker/image_picker.dart';
// import '../../models/models.dart';
// import '../../providers/providers.dart';
// import '../../services/services.dart';
// import '../../services/items_service.dart';
// import '../../widgets/widgets.dart';

// class ClaimScreen extends StatefulWidget {
//   final String itemId;
//   const ClaimScreen({super.key, required this.itemId});

//   @override
//   State<ClaimScreen> createState() => _ClaimScreenState();
// }

// class _ClaimScreenState extends State<ClaimScreen> {
//   final _msgCtrl = TextEditingController();
//   final _claimsService = ClaimsService();
//   final _itemsService = ItemsService();
//   File? _proofFile;
//   bool _isSubmitting = false;

//   @override
//   void dispose() { _msgCtrl.dispose(); super.dispose(); }

//   Future<void> _pickProof() async {
//     final picker = ImagePicker();
//     final picked = await picker.pickImage(source: ImageSource.gallery);
//     if (picked != null) setState(() => _proofFile = File(picked.path));
//   }

//   Future<void> _submit() async {
//     if (_msgCtrl.text.trim().isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please write a claim message')));
//       return;
//     }
//     final auth = context.read<AppAuthProvider>();
//     if (auth.userId == null) return;

//     setState(() => _isSubmitting = true);
//     try {
//       final item = await _itemsService.getItem(widget.itemId);
//       await _claimsService.submitClaim(
//         itemId: widget.itemId,
//         itemTitle: item?.title ?? '',
//         claimedById: auth.userId!,
//         claimedByName: auth.userProfile?.name ?? '',
//         message: _msgCtrl.text.trim(),
//         proofFile: _proofFile,
//       );
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Claim submitted! ✅'), backgroundColor: Color(0xFF16A34A)));
//         context.go('/home');
//       }
//     } finally {
//       if (mounted) setState(() => _isSubmitting = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: () => context.go('/item/${widget.itemId}')),
//         title: const Text('Claim Item'),
//       ),
//       body: FutureBuilder<ItemModel?>(
//         future: _itemsService.getItem(widget.itemId),
//         builder: (context, snapshot) {
//           final item = snapshot.data;
//           return SingleChildScrollView(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 if (item != null) _buildItemPreview(item),
//                 const SizedBox(height: 16),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text('Your Claim Message', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
//                     const SizedBox(height: 6),
//                     TextFormField(
//                       controller: _msgCtrl,
//                       maxLines: 5,
//                       decoration: const InputDecoration(
//                         hintText: 'Explain why this item belongs to you. Include identifying details like name inside, serial number, unique marks...',
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 const Text('Attach Proof (Optional)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
//                 const SizedBox(height: 8),
//                 GestureDetector(
//                   onTap: _pickProof,
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 200),
//                     width: double.infinity,
//                     padding: const EdgeInsets.symmetric(vertical: 20),
//                     decoration: BoxDecoration(
//                       border: Border.all(color: _proofFile != null ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0), width: 2, style: BorderStyle.solid),
//                       borderRadius: BorderRadius.circular(14),
//                       color: _proofFile != null ? const Color(0xFFEFF6FF) : null,
//                     ),
//                     child: _proofFile != null
//                         ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
//                             const Icon(Icons.check_circle, color: Color(0xFF2563EB)),
//                             const SizedBox(width: 8),
//                             const Text('Proof attached', style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.w600)),
//                           ])
//                         : Column(children: [
//                             const Text('📎', style: TextStyle(fontSize: 28)),
//                             const SizedBox(height: 6),
//                             const Text('Attach photo of receipt, ID, or proof', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
//                             const Text('JPG, PNG, PDF up to 5MB', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 11)),
//                           ]),
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(12)),
//                   child: Row(
//                     children: [
//                       const Text('⚠️', style: TextStyle(fontSize: 16)),
//                       const SizedBox(width: 10),
//                       const Expanded(child: Text('False claims may result in account suspension. Be honest and provide genuine proof.', style: TextStyle(fontSize: 12, color: Color(0xFF92400E), height: 1.5))),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 ElevatedButton(
//                   onPressed: _isSubmitting ? null : _submit,
//                   child: _isSubmitting
//                       ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
//                       : const Text('Send Claim Request'),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildItemPreview(ItemModel item) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(14)),
//       child: Row(
//         children: [
//           Text(item.categoryEmoji, style: const TextStyle(fontSize: 32)),
//           const SizedBox(width: 12),
//           Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//             Text(item.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
//             Text('${item.location} · ${item.status.name.toUpperCase()}', style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
//           ]),
//         ],
//       ),
//     );
//   }
// }

// // ============================================================
// // CHAT LIST SCREEN
// // ============================================================
// class ChatListScreen extends StatelessWidget {
//   const ChatListScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final auth = context.watch<AppAuthProvider>();
//     final chatProvider = context.watch<ChatProvider>();

//     return Scaffold(
//       appBar: AppBar(title: const Text('Messages')),
//       body: auth.userId == null
//           ? const EmptyState(emoji: '💬', title: 'Sign in to chat', subtitle: '')
//           : StreamBuilder<List<ChatModel>>(
//               stream: ChatService().getUserChats(auth.userId!),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//                 final chats = snapshot.data!;
//                 if (chats.isEmpty) {
//                   return const EmptyState(emoji: '💬', title: 'No messages yet', subtitle: 'Start a conversation from any item post');
//                 }
//                 return ListView.separated(
//                   itemCount: chats.length,
//                   separatorBuilder: (_, __) => const Divider(height: 1),
//                   itemBuilder: (_, i) => _ChatTile(chat: chats[i], currentUserId: auth.userId!),
//                 );
//               },
//             ),
//     );
//   }
// }

// class _ChatTile extends StatelessWidget {
//   final ChatModel chat;
//   final String currentUserId;
//   const _ChatTile({required this.chat, required this.currentUserId});

//   @override
//   Widget build(BuildContext context) {
//     final otherUserId = chat.participantIds.firstWhere((id) => id != currentUserId, orElse: () => '');
//     final otherName = chat.participantNames[otherUserId] ?? 'User';

//     return ListTile(
//       onTap: () => context.go('/chat/${chat.id}', extra: {'name': otherName, 'userId': otherUserId}),
//       leading: AvatarCircle(name: otherName, size: 48),
//       title: Text(otherName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
//       subtitle: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           if (chat.itemTitle != null) Text('Re: ${chat.itemTitle}', style: const TextStyle(fontSize: 11, color: Color(0xFF2563EB))),
//           Text(chat.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
//         ],
//       ),
//       trailing: chat.unreadCount > 0
//           ? Container(
//               width: 20, height: 20,
//               decoration: const BoxDecoration(color: Color(0xFF2563EB), shape: BoxShape.circle),
//               child: Center(child: Text('${chat.unreadCount}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
//             )
//           : null,
//     );
//   }
// }

// // ============================================================
// // CHAT SCREEN
// // ============================================================
// class ChatScreen extends StatefulWidget {
//   final String chatId;
//   final String otherUserName;
//   final String otherUserId;
//   const ChatScreen({super.key, required this.chatId, required this.otherUserName, required this.otherUserId});

//   @override
//   State<ChatScreen> createState() => _ChatScreenState();
// }

// class _ChatScreenState extends State<ChatScreen> {
//   final _msgCtrl = TextEditingController();
//   final _scrollCtrl = ScrollController();
//   final _chatService = ChatService();

//   @override
//   void initState() {
//     super.initState();
//     _chatService.markMessagesRead(widget.chatId);
//   }

//   @override
//   void dispose() { _msgCtrl.dispose(); _scrollCtrl.dispose(); super.dispose(); }

//   void _scrollToBottom() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_scrollCtrl.hasClients) {
//         _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
//       }
//     });
//   }

//   Future<void> _sendMessage() async {
//     final text = _msgCtrl.text.trim();
//     if (text.isEmpty) return;
//     _msgCtrl.clear();
//     final auth = context.read<AppAuthProvider>();
//     if (auth.userId == null) return;
//     await _chatService.sendMessage(chatId: widget.chatId, senderId: auth.userId!, senderName: auth.userProfile?.name ?? '', content: text);
//     _scrollToBottom();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final auth = context.watch<AppAuthProvider>();
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF2563EB),
//         foregroundColor: Colors.white,
//         leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: () => context.go('/chat')),
//         title: Row(
//           children: [
//             AvatarCircle(name: widget.otherUserName, size: 36, fontSize: 14),
//             const SizedBox(width: 10),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(widget.otherUserName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
//                 const Text('Online', style: TextStyle(fontSize: 11, color: Colors.white70)),
//               ],
//             ),
//           ],
//         ),
//         titleSpacing: 0,
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: StreamBuilder<List<MessageModel>>(
//               stream: _chatService.getMessages(widget.chatId),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//                 final messages = snapshot.data!;
//                 _scrollToBottom();
//                 if (messages.isEmpty) {
//                   return const Center(child: Text('Send a message to start chatting 👋', style: TextStyle(color: Color(0xFF94A3B8))));
//                 }
//                 return ListView.builder(
//                   controller: _scrollCtrl,
//                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                   itemCount: messages.length,
//                   itemBuilder: (_, i) {
//                     final msg = messages[i];
//                     final isMe = msg.senderId == auth.userId;
//                     return _MessageBubble(message: msg, isMe: isMe);
//                   },
//                 );
//               },
//             ),
//           ),
//           _buildInputBar(context),
//         ],
//       ),
//     );
//   }

//   Widget _buildInputBar(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
//       color: Colors.white,
//       child: Row(
//         children: [
//           Expanded(
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
//               decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(24)),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: TextField(
//                       controller: _msgCtrl,
//                       decoration: const InputDecoration(hintText: 'Type a message...', border: InputBorder.none, fillColor: Colors.transparent, filled: false, contentPadding: EdgeInsets.zero),
//                       textInputAction: TextInputAction.send,
//                       onSubmitted: (_) => _sendMessage(),
//                     ),
//                   ),
//                   const Icon(Icons.attach_file_rounded, color: Color(0xFF94A3B8), size: 20),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           GestureDetector(
//             onTap: _sendMessage,
//             child: Container(
//               width: 44, height: 44,
//               decoration: const BoxDecoration(color: Color(0xFF2563EB), shape: BoxShape.circle),
//               child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _MessageBubble extends StatelessWidget {
//   final MessageModel message;
//   final bool isMe;
//   const _MessageBubble({required this.message, required this.isMe});

//   @override
//   Widget build(BuildContext context) {
//     return Align(
//       alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
//       child: Padding(
//         padding: const EdgeInsets.only(bottom: 8),
//         child: Column(
//           crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//           children: [
//             Container(
//               constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//               decoration: BoxDecoration(
//                 color: isMe ? const Color(0xFF2563EB) : const Color(0xFFF1F5F9),
//                 borderRadius: BorderRadius.only(
//                   topLeft: const Radius.circular(18),
//                   topRight: const Radius.circular(18),
//                   bottomLeft: Radius.circular(isMe ? 18 : 4),
//                   bottomRight: Radius.circular(isMe ? 4 : 18),
//                 ),
//               ),
//               child: Text(message.content, style: TextStyle(color: isMe ? Colors.white : const Color(0xFF0F172A), fontSize: 14, height: 1.4)),
//             ),
//             const SizedBox(height: 2),
//             Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   '${message.sentAt.hour.toString().padLeft(2, '0')}:${message.sentAt.minute.toString().padLeft(2, '0')}',
//                   style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
//                 ),
//                 if (isMe) ...[
//                   const SizedBox(width: 4),
//                   Icon(message.isRead ? Icons.done_all_rounded : Icons.done_rounded, size: 12, color: message.isRead ? const Color(0xFF2563EB) : const Color(0xFF94A3B8)),
//                 ],
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


// ============================================================
// CLAIM SCREEN
// ============================================================
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/models.dart';
import '../../providers/providers.dart';
import '../../services/services.dart';
import '../../services/items_service.dart';
import '../../widgets/widgets.dart';

class ClaimScreen extends StatefulWidget {
  final String itemId;
  const ClaimScreen({super.key, required this.itemId});

  @override
  State<ClaimScreen> createState() => _ClaimScreenState();
}

class _ClaimScreenState extends State<ClaimScreen> {
  final _msgCtrl = TextEditingController();
  final _claimsService = ClaimsService();
  final _itemsService = ItemsService();
  File? _proofFile;
  bool _isSubmitting = false;

  // SMIU Unified Branding Colors
  static const Color brandGreen = Color(0xFF0D6B4D);
  static const Color brandGreenDark = Color(0xFF084B35);
  static const Color textDark = Color(0xFF1E293B);
  static const Color textMuted = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickProof() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _proofFile = File(picked.path));
  }

  Future<void> _submit() async {
    if (_msgCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a claim message')),
      );
      return;
    }
    final auth = context.read<AppAuthProvider>();
    if (auth.userId == null) return;

    setState(() => _isSubmitting = true);
    try {
      final item = await _itemsService.getItem(widget.itemId);
      await _claimsService.submitClaim(
        itemId: widget.itemId,
        itemTitle: item?.title ?? '',
        claimedById: auth.userId!,
        claimedByName: auth.userProfile?.name ?? '',
        message: _msgCtrl.text.trim(),
        proofFile: _proofFile,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Claim submitted! ✅'),
            backgroundColor: Color(0xFF16A34A),
          ),
        );
        context.go('/home');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: textDark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => context.go('/item/${widget.itemId}'),
        ),
        title: const Text(
          'Claim Item',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<ItemModel?>(
        future: _itemsService.getItem(widget.itemId),
        builder: (context, snapshot) {
          final item = snapshot.data;
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item != null) _buildItemPreview(item),
                const SizedBox(height: 20),
                const Text(
                  'Your Claim Message',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textDark),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _msgCtrl,
                  maxLines: 4,
                  style: const TextStyle(fontSize: 14, color: textDark),
                  decoration: InputDecoration(
                    hintText: 'Explain why this item belongs to you. Include identifying details like name inside, unique marks...',
                    hintStyle: const TextStyle(color: textMuted, fontSize: 13),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.all(16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: borderLight),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: brandGreen, width: 1.5),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: borderLight),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Attach Proof (Optional)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textDark),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickProof,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _proofFile != null ? brandGreen : const Color(0xFFCBD5E1),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      color: _proofFile != null ? const Color(0xFFE6F4EA) : const Color(0xFFF8FAFC),
                    ),
                    child: _proofFile != null
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.check_circle_rounded, color: brandGreen, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Proof attached successfully',
                                  style: const TextStyle(color: brandGreen, fontWeight: FontWeight.bold, fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          )
                        : const Column(
                            children: [
                              Icon(Icons.cloud_upload_outlined, size: 32, color: textMuted),
                              SizedBox(height: 8),
                              Text('Upload document receipt, ID, or visual proof', style: TextStyle(color: textDark, fontSize: 13, fontWeight: FontWeight.w500)),
                              SizedBox(height: 4),
                              Text('JPG, PNG up to 5MB', style: TextStyle(color: textMuted, fontSize: 11)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFEDD5)),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFC2410C)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'False claims may result in strict administrative or university portal account suspension.',
                          style: TextStyle(fontSize: 12, color: Color(0xFFC2410C), height: 1.4, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: _isSubmitting
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Send Claim Request', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildItemPreview(ItemModel item) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: Center(child: Text(item.categoryEmoji, style: const TextStyle(fontSize: 24))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textDark)),
                const SizedBox(height: 3),
                Text('${item.location} · ${item.status.name.toUpperCase()}', style: const TextStyle(fontSize: 11, color: textMuted, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// CHAT LIST SCREEN
// ============================================================
class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  static const Color brandGreen = Color(0xFF0D6B4D);
  static const Color textDark = Color(0xFF1E293B);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: textDark,
        title: const Text('Messages', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        centerTitle: true,
      ),
      body: auth.userId == null
          ? const EmptyState(emoji: '💬', title: 'Sign in to chat', subtitle: '')
          : StreamBuilder<List<ChatModel>>(
              stream: ChatService().getUserChats(auth.userId!),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(brandGreen)));
                }
                final chats = snapshot.data!;
                if (chats.isEmpty) {
                  return const EmptyState(emoji: '💬', title: 'No messages yet', subtitle: 'Start a conversation from any item post');
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  physics: const BouncingScrollPhysics(),
                  itemCount: chats.length,
                  separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF1F5F9), indent: 76),
                  itemBuilder: (_, i) => _ChatTile(chat: chats[i], currentUserId: auth.userId!),
                );
              },
            ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  final ChatModel chat;
  final String currentUserId;
  const _ChatTile({required this.chat, required this.currentUserId});

  @override
  Widget build(BuildContext context) {
    final otherUserId = chat.participantIds.firstWhere((id) => id != currentUserId, orElse: () => '');
    final otherName = chat.participantNames[otherUserId] ?? 'User';

    return ListTile(
      onTap: () => context.go('/chat/${chat.id}', extra: {'name': otherName, 'userId': otherUserId}),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: AvatarCircle(name: otherName, size: 46),
      title: Text(otherName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF1E293B))),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (chat.itemTitle != null) 
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text('Re: ${chat.itemTitle}', style: const TextStyle(fontSize: 11, color: Color(0xFF0D6B4D), fontWeight: FontWeight.bold)),
              ),
            Text(chat.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
          ],
        ),
      ),
      trailing: chat.unreadCount > 0
          ? Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(color: Color(0xFF0D6B4D), shape: BoxShape.circle),
              child: Text('${chat.unreadCount}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
            )
          : null,
    );
  }
}

// ============================================================
// CHAT SCREEN
// ============================================================
class ChatScreen extends StatefulWidget {
  final String chatId;
  final String otherUserName;
  final String otherUserId;
  const ChatScreen({super.key, required this.chatId, required this.otherUserName, required this.otherUserId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _chatService = ChatService();
  static const Color brandGreen = Color(0xFF0D6B4D);

  @override
  void initState() {
    super.initState();
    _chatService.markMessagesRead(widget.chatId);
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();
    final auth = context.read<AppAuthProvider>();
    if (auth.userId == null) return;
    await _chatService.sendMessage(chatId: widget.chatId, senderId: auth.userId!, senderName: auth.userProfile?.name ?? '', content: text);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 1,
        shadowColor: const Color(0xFFE2E8F0),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: () => context.go('/chat')),
        title: Row(
          children: [
            AvatarCircle(name: widget.otherUserName, size: 36, fontSize: 13),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.otherUserName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  const SizedBox(height: 2),
                  const Text('Active Connection', style: TextStyle(fontSize: 11, color: brandGreen, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ],
        ),
        titleSpacing: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: _chatService.getMessages(widget.chatId),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(brandGreen)));
                }
                final messages = snapshot.data!;
                _scrollToBottom();
                if (messages.isEmpty) {
                  return const Center(child: Text('Send a message to start chatting 👋', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13)));
                }
                return ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  physics: const BouncingScrollPhysics(),
                  itemCount: messages.length,
                  itemBuilder: (_, i) {
                    final msg = messages[i];
                    final isMe = msg.senderId == auth.userId;
                    return _MessageBubble(message: msg, isMe: isMe);
                  },
                );
              },
            ),
          ),
          _buildInputBar(context),
        ],
      ),
    );
  }

  Widget _buildInputBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(24)),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _msgCtrl,
                        style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
                        decoration: const InputDecoration(
                          hintText: 'Type a message...',
                          hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                          border: InputBorder.none,
                        ),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.attach_file_rounded, color: Color(0xFF64748B), size: 20),
                      onPressed: () {}, // Handled conditionally or kept placeholder
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _sendMessage,
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: brandGreen, shape: BoxShape.circle),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  const _MessageBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isMe ? const Color(0xFF0D6B4D) : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
              ),
              child: Text(
                message.content,
                style: TextStyle(
                  color: isMe ? Colors.white : const Color(0xFF1E293B),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${message.sentAt.hour.toString().padLeft(2, '0')}:${message.sentAt.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    message.isRead ? Icons.done_all_rounded : Icons.done_rounded,
                    size: 13,
                    color: message.isRead ? const Color(0xFF0D6B4D) : const Color(0xFF94A3B8),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}