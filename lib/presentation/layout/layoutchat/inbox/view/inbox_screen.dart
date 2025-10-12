import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/presentation/layout/bottomnavigationbar/view/side_drawer_screen.dart';
import 'package:silence/presentation/layout/layoutchat/inbox/viewmodel/inbox_controller.dart';
import 'package:silence/presentation/status/viewmodel/status_controller.dart';
import 'package:silence/core/repositories/chat_repository.dart';  // Updated import

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  int _selectedIndex = -1;
  final ChatRepository _chatRepository = ChatRepository();  // For markRead

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Good Morning!';
    if (hour >= 12 && hour < 17) return 'Good Afternoon!';
    if (hour >= 17 && hour < 21) return 'Good Evening!';
    return 'Good Night!';
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(InboxController());
    final statusController = Get.put(StatusController());
    final currentUid = FirebaseAuth.instance.currentUser!.uid;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        drawer: const SideDrawerScreen(),
        backgroundColor: AppColors.secondary,
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('chats')
              .where('participants', arrayContains: currentUid)  // Standardized to 'participants'
              .orderBy('lastTimestamp', descending: true)
              .snapshots(),
          builder: (context, chatSnapshot) {
            if (chatSnapshot.hasData) {
              print(
                  '✅ [Data Received] Firestore Chat Stream: Received ${chatSnapshot.data!.docs.length} chat documents.');
            } else if (chatSnapshot.hasError) {
              print('❌ [ERROR] Firestore Chat Stream Error: ${chatSnapshot.error}');
            }

            if (chatSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final chats = chatSnapshot.data?.docs ?? [];

            return Column(
              children: [
                _buildHeader(context),
                SizedBox(height: 15.h),
                _buildStatusRow(statusController),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.only(top: 10.h),
                    itemCount: chats.length,
                    itemBuilder: (context, index) {
                      final chatDoc = chats[index];
                      final chatData = chatDoc.data() as Map<String, dynamic>;

                      print('   - [Chat #$index Data] Document ID: ${chatDoc.id}, Data: $chatData');

                      final participants = List<String>.from(chatData['participants'] ?? []);  // Standardized
                      final otherId = participants.firstWhere(
                        (id) => id != currentUid,
                        orElse: () => '',
                      );

                      final unreadFieldName = 'unread.$currentUid';
                      final unreadCount = (chatData[unreadFieldName] as int?) ?? 0;

                      print('   - [Unread Check] Field: $unreadFieldName, Count: $unreadCount');

                      return StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .doc(otherId)
                            .snapshots(),
                        builder: (context, userSnap) {
                          if (!userSnap.hasData) return const SizedBox.shrink();

                          final userData = userSnap.data!.data() as Map<String, dynamic>? ?? {};
                          final name = userData['name'] ?? 'Unknown';
                          final avatar = userData['profileImage'] ?? '';
                          final isOnline = userData['isOnline'] ?? false;

                          final message = chatData['lastMessage'] ?? 'No messages yet';
                          final time = (chatData['lastTimestamp'] as Timestamp?)
                                  ?.toDate()
                                  .toLocal()
                                  .toString()
                                  .substring(11, 16) ??
                              '';

                          return ChatItem(
                            isOnline: isOnline,
                            avatarPath: avatar,
                            name: name,
                            message: message,
                            time: time,
                            unreadCount: unreadCount,
                            isSelected: _selectedIndex == index,
                            onTap: () {
                              setState(() {
                                _selectedIndex = index;
                              });
                              // Fallback mark read on tap (in case stream load is delayed)
                              _chatRepository.markRead(otherId);
                              Get.toNamed(
                                '/chatscreen',
                                arguments: {'otherUid': otherId},
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ... (rest of the code remains the same as your original InboxScreen, including _buildHeader, _buildStatusRow, ChatItem, OnlineAvatar, UnreadBadge)


  /// ✅ Header with greeting + user stream
  Widget _buildHeader(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser!;
    final greeting = _getGreeting();

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final userData = snapshot.data?.data() as Map<String, dynamic>? ?? {};
        final name = userData['name'] ?? 'User';

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(36.67.r),
              bottomRight: Radius.circular(36.67.r),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                offset: const Offset(0, 2),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ],
          ),
          padding: EdgeInsets.only(
            top: 40.h,
            left: 20.w,
            right: 20.w,
            bottom: 14.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Builder(
                    builder: (innerCtx) {
                      return GestureDetector(
                        onTap: () => Scaffold.of(innerCtx).openDrawer(),
                        child: SvgPicture.asset(
                          'assets/icons/menu.svg',
                          width: 45.w,
                          height: 45.h,
                        ),
                      );
                    },
                  ),
                  GestureDetector(
                    onTap: () => Get.toNamed('/contactscreen'),
                    child: SvgPicture.asset(
                      'assets/icons/add_contact.svg',
                      width: 45.w,
                      height: 45.h,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              BodyText(
                greeting,
                color: AppColors.textPrimary,
                style: TextStyle(fontSize: 20.sp),
              ),
              Row(
                children: [
                  SubHeadingDm16(name, color: AppColors.textPrimary),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Get.toNamed('/searchchat'),
                    child: SvgPicture.asset(
                      'assets/icons/search_chat.svg',
                      width: 28.w,
                      height: 28.h,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// ✅ Real-time Status Row
  Widget _buildStatusRow(StatusController controller) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('statuses')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink();
        }

        final Map<String, List<Map<String, dynamic>>> groupedStatuses = {};
        for (var doc in snapshot.data!.docs) {
          final data = doc.data() as Map<String, dynamic>;
          final userId = data['userId'];
          groupedStatuses.putIfAbsent(userId, () => []).add(data);
        }

        final userIds = groupedStatuses.keys.toList();

        return SizedBox(
          height: 100.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            itemCount: userIds.length,
            itemBuilder: (context, index) {
              final userId = userIds[index];
              final userStatuses = groupedStatuses[userId]!;

              return StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(userId)
                    .snapshots(),
                builder: (context, userSnap) {
                  if (!userSnap.hasData) return const SizedBox.shrink();

                  final userData =
                      userSnap.data!.data() as Map<String, dynamic>? ?? {};
                  final name = userData['name'] ?? 'User';
                  // 🗑️ Uses empty string as fallback, OnlineAvatar handles icon placeholder
                  final profileImage = userData['profileImage'] ?? ''; 

                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Get.toNamed(
                              '/statusscreen',
                              arguments: {
                                'userId': userId,
                                'statuses': userStatuses,
                              },
                            );
                          },
                          // 💡 Status Avatar: hasUnseenStatus is true here (will show primary border)
                          child: OnlineAvatar(
                            avatarPath: profileImage,
                            radius: 30,
                            hasUnseenStatus: true,
                            hasSeenStatus: false,
                          ),
                        ),
                        SizedBox(height: 5.h),
                        SubHeadingDm16(
                          name,
                          fontSize: 15.sp,
                          color: const Color(0xFF1A202C),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

/// ✅ Chat Item (with Unread + Selected + Bold message)
class ChatItem extends StatelessWidget {
  final bool isOnline;
  final String avatarPath;
  final String name;
  final String message;
  final String time;
  final int unreadCount;
  final bool isSelected;
  final VoidCallback? onTap;

  const ChatItem({
    super.key,
    required this.isOnline,
    required this.avatarPath,
    required this.name,
    required this.message,
    required this.time,
    this.unreadCount = 0,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15.r),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 5.h),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 15.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF0F0FF) : Colors.white,
          borderRadius: BorderRadius.circular(15.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 💡 Chat List Avatar: Status props default to false, resulting in a transparent border
            OnlineAvatar(
              avatarPath: avatarPath,
              isOnline: isOnline,
              radius: 28,
            ),
            SizedBox(width: 15.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ChatTypography(
                    text: name,
                    fontSize: 18.33,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A202C),
                  ),
                  SizedBox(height: 4.h),
                  ChatTypography(
                    text: message,
                    fontSize: 16.04,
                    fontWeight: unreadCount > 0 ? FontWeight.w700 : FontWeight.w400,
                    color: unreadCount > 0
                        ? AppColors.primary
                        : const Color(0xFFA0AEC0),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                BodyText(
                  time,
                  color: AppColors.textSecondary.withOpacity(0.6),
                  style: TextStyle(fontSize: 12.sp),
                ),
                if (unreadCount > 0)
                  Padding(
                    padding: EdgeInsets.only(top: 8.h),
                    child: UnreadBadge(count: unreadCount),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// ✅ Online Avatar component (Now uses CachedNetworkImage and Icon fallback)
class OnlineAvatar extends StatelessWidget {
  final String avatarPath;
  final double radius;
  final bool isOnline;
  final bool hasUnseenStatus;
  final bool hasSeenStatus;

  const OnlineAvatar({
    super.key,
    required this.avatarPath,
    this.radius = 25,
    this.isOnline = false,
    this.hasUnseenStatus = false,
    this.hasSeenStatus = false,
  });

  // Helper widget to provide a fallback icon when image fails or is unavailable
  Widget _buildFallbackIcon(double size) {
    return Icon(
      Icons.person,
      size: size * 0.7,
      color: Colors.grey.shade500,
    );
  }

  // Helper function to build the image content using caching or assets
  Widget _buildImageContent(double size) {
    // Check if the path is a network URL (starts with http/https) and not empty
    if (avatarPath.isNotEmpty && avatarPath.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: avatarPath,
        imageBuilder: (context, imageProvider) => Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image: imageProvider,
              fit: BoxFit.cover,
            ),
          ),
        ),
        // ⏳ Placeholder: Show loading indicator while image downloads
        placeholder: (context, url) => Center(
          child: SizedBox(
            width: size * 0.5,
            height: size * 0.5,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
        // ❌ Error Widget: Show fallback icon on error
        errorWidget: (context, url, error) => _buildFallbackIcon(size),
      );
    } else {
      // 📌 Fallback for empty path or non-network path (replacing static asset)
      return Center(
        child: _buildFallbackIcon(size),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Total size of the container, including padding/border
    final containerSize = radius * 2;

    // Determine border color based on status flags (kept as requested)
    Color borderColor;
    if (hasUnseenStatus) {
      borderColor = AppColors.primary; // Unseen status border
    } else if (hasSeenStatus) {
      borderColor = const Color(0xFFD1D5DB); // Seen status border
    } else {
      // Default for chat list items: Transparent border (kept as requested)
      borderColor = Colors.transparent;
    }

    return Container(
      width: containerSize,
      height: containerSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.shade200, // Background color for the loading state/fallback
        border: Border.all(
          color: borderColor,
          width: 2.w,
        ),
      ),
      child: ClipOval(
        child: _buildImageContent(containerSize),
      ),
    );
  }
}

class UnreadBadge extends StatelessWidget {
  final int count;
  const UnreadBadge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      constraints: BoxConstraints(minWidth: 20.w, minHeight: 20.h),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Center(
        child: Text(
          count.toString(),
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 10.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
