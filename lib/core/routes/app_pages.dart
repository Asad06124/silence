import 'package:get/get.dart';
import 'package:silence/core/bindings/app_binding.dart';
import 'package:silence/presentation/auth/create%20account/view/create_account_screen.dart';
import 'package:silence/presentation/auth/login/view/login_screen.dart';
import 'package:silence/presentation/auth/otp/view/otp_verification_screen.dart';
import 'package:silence/presentation/camera/view/camera_screen.dart';
import 'package:silence/presentation/camera/view/gallery_screen.dart';
import 'package:silence/presentation/camera/view/review_and_share_screen.dart';
import 'package:silence/presentation/camera/view/review_video_and_share_screen.dart';
import 'package:silence/presentation/camera/view/video_gallery_screen.dart';
import 'package:silence/presentation/contacts/view/contacts_screen.dart';
import 'package:silence/presentation/contacts/view/search_contact.dart';
import 'package:silence/presentation/helpandsupport/view/help_support_screen.dart';
import 'package:silence/presentation/layout/bottomnavigationbar/view/bottom_navigation_bar_screen.dart';
import 'package:silence/presentation/layout/layoutchat/archivechat/view/archive_chat_screen.dart';
import 'package:silence/presentation/layout/layoutchat/chat/view/chat_screen.dart';
import 'package:silence/presentation/layout/layoutchat/inbox/view/inbox_screen.dart';
import 'package:silence/presentation/layout/layoutchat/search/view/search_chat_screen.dart';
import 'package:silence/presentation/onboarding/view/onboarding_one_screen.dart';
import 'package:silence/presentation/onboarding/view/onboarding_three_screen.dart';
import 'package:silence/presentation/onboarding/view/onboarding_two_screen.dart';
import 'package:silence/presentation/profile/view/edit_profile_screen.dart';
import 'package:silence/presentation/profile/view/profile_screen.dart';
import 'package:silence/presentation/scanqr/view/scan_qr_code_screen.dart';
import 'package:silence/presentation/splash/view/splash_screen.dart';
import 'package:silence/presentation/language/view/language_screen.dart';
import 'package:silence/presentation/status/view/status_screen.dart';
import 'package:silence/presentation/termsofservice/privacy_policy_screen.dart';
import 'package:silence/presentation/termsofservice/terms_of_service_screen.dart';
import 'package:silence/presentation/widgets/loading_indicator.dart';
import 'app_routes.dart';

class AppPages {
  static const initial = AppRoutes.splash;

  static final routes = [
    // Splash & Onboarding
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(name: AppRoutes.language, page: () => const LanguageScreen()),
    GetPage(name: AppRoutes.onboarding1, page: () => const OnboardingScreen1()),
    GetPage(name: AppRoutes.onboarding2, page: () => const OnboardingScreen2()),
    GetPage(name: AppRoutes.onboarding3, page: () => const OnboardingScreen3()),

    // Auth & Create Account
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: AppBinding(),
    ),
    GetPage(
      name: AppRoutes.otp,
      page: () => const OtpVerificationScreen(),
      binding: AppBinding(),
    ),
    GetPage(
      name: AppRoutes.createAccount,
      page: () => const CreateAccountScreen(),
      binding: AppBinding(),
    ),

    // Chat & Inbox
    GetPage(name: AppRoutes.inboxscreen, page: () => const InboxScreen(), binding: AppBinding()),
    GetPage(name: AppRoutes.navigationbar, page: () => BottomNavBarScreen(), binding: AppBinding()),
    GetPage(name: AppRoutes.chatscreen, page: () => ChatScreen(), binding: AppBinding()),
    GetPage(name: AppRoutes.archivechat, page: () => const ArchiveScreen(), binding: AppBinding()),
    GetPage(name: AppRoutes.statusscreen, page: () => StatusScreen(), binding: AppBinding()),
    GetPage(name: AppRoutes.searchchat, page: () => SearchChatScreen(), binding: AppBinding()),

    // Contacts
    GetPage(
      name: AppRoutes.contactscreen,
      page: () => ContactsScreen(),
      binding: AppBinding(),
    ),
    GetPage(
      name: AppRoutes.invitecontactscreen,
      page: () => SearchContactScreen(),
      binding: AppBinding(),
    ),

    // Camera
    GetPage(name: AppRoutes.camerascreen, page: () => CameraScreen(), binding: AppBinding()),
    GetPage(name: AppRoutes.galleryscreen, page: () => GalleryScreen(), binding: AppBinding()),
    GetPage(name: AppRoutes.reviewandshare, page: () => ReviewAndShareScreen(), binding: AppBinding()),
    GetPage(name: AppRoutes.videogallery, page: () => VideoGalleryScreen(), binding: AppBinding()),
    GetPage(name: AppRoutes.reviewvideo, page: () => ReviewVideoAndShareScreen(), binding: AppBinding()),

    // Profile
    GetPage(name: AppRoutes.profilescreen, page: () => ProfileScreen(), binding: AppBinding()),
    GetPage(name: AppRoutes.editprofile, page: () => EditProfileScreen(), binding: AppBinding()),

    // Terms / Privacy / Help
    GetPage(name: AppRoutes.termsofservice, page: () => TermsOfServiceScreen()),
    GetPage(name: AppRoutes.privacypolicy, page: () => PrivacyPolicyScreen()),
    GetPage(name: AppRoutes.helpandsupport, page: () => const HelpAndSupportScreen(), binding: AppBinding()),

    // Scan QR
    GetPage(name: AppRoutes.scanqr, page: () => ScanQrScreen()),

    // Loading indicator
    GetPage(name: AppRoutes.loadingindicator, page: () => AppLoader()),
  ];
}