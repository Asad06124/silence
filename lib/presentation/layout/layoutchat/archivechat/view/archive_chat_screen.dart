import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';
import 'package:silence/core/repositories/chat_repository.dart';
import 'package:silence/presentation/layout/layoutchat/inbox/view/inbox_screen.dart';
import 'package:silence/presentation/layout/layoutchat/inbox/viewmodel/inbox_controller.dart';
import 'package:easy_localization/easy_localization.dart' as easy;
class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedIndex = -1;
  final ChatRepository _chatRepository = ChatRepository();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<InboxController>();
    final currentUid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: AppColors.secondary,
      body: Obx(() {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30.r)),
              child: Container(
                color: AppColors.primary,
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HeaderWidget(
                        onBackPressed: () => Navigator.pop(context),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Container(
                          height: 50.h,
                          decoration: BoxDecoration(
                            color: const Color(0x33FFFFFF),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.search,
                                  color: Colors.white,
                                  size: 20.sp,
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    onChanged: controller.updateSearch,
                                    style: TextStyle(color: Colors.white, fontSize: 16.sp),
                                    decoration: InputDecoration(
                                      hintText:  easy.tr('search_hint'), // "Search..."
                                      hintStyle: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16.sp,
                                      ),
                                      border: InputBorder.none,
                                      filled: true,
                                      fillColor: Colors.transparent,
                                      contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
              child: HeadingText(
                 easy.tr('archive_title'), // "Archive"
                isBold: true,
                color: Colors.black,
                fontSize: 18.sp,
                align: TextAlign.start,
              ),
            ),
          Expanded(
  child: controller.isLoading.value
      ? const Center(child: CircularProgressIndicator())
      : controller.filteredArchivedChats.isEmpty
          ? Center(
              child: Text(
                easy.tr('no_chats_found'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: controller.filteredArchivedChats.length,
              itemBuilder: (context, index) {
                final chat = controller.filteredArchivedChats[index];
                final chatData = chat.toMap();
                final participants = List<String>.from(chatData['participants'] ?? []);
                final otherId = participants.firstWhere(
                  (id) => id != currentUid,
                  orElse: () => '',
                );

                final userData = controller.userProfiles[otherId]?.toJson() ?? {};
                final name = userData['name'] ?? easy.tr('unknown_user');
                final avatar = userData['profileImage'] ?? '';
                final isOnline = userData['isOnline'] ?? false;

                final message = chatData['lastMessage'] ?? easy.tr('no_messages_yet');
                final time = (chatData['lastTimestamp'] as Timestamp?)
                        ?.toDate()
                        .toLocal()
                        .toString()
                        .substring(11, 16) ??
                    '';
                final unreadCount = (chatData['unread']?[currentUid] as int?) ??
                    (chatData['unread.$currentUid'] as int?) ??
                    0;

                return GestureDetector(
                  onLongPress: () {
                    _chatRepository.unarchiveChat(otherId);
                    Get.snackbar(
                      easy.tr('chat_unarchived'),
                      easy.tr('moved_back_to_inbox'),
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                  child: ChatItem(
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
                      _chatRepository.markRead(otherId);
                      Get.toNamed(
                        '/chatscreen',
                        arguments: {'otherUid': otherId},
                      );
                    },
                  ),
                );
              },
            ),
)

          ],
        );
      }),
    );
  }
}

class HeaderWidget extends StatelessWidget {
  final String? title;
  final VoidCallback? onBackPressed;

  const HeaderWidget({super.key, this.title, this.onBackPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 28.sp),
            onPressed: onBackPressed ?? () => Navigator.pop(context),
          ),
          if (title != null && title!.isNotEmpty)
            Expanded(
              child: HeadingText(
                isBold: true,
                align: TextAlign.start,
                title!,
                color: Colors.white,
                fontSize: 28.sp,
              ),
            ),
        ],
      ),
    );
  }
}
