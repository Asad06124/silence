import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:silence/core/theme/app_colors.dart';
import 'package:silence/core/theme/app_typography.dart';

class AddContactScreen extends StatefulWidget {
  final String name;
  final String phone;

  const AddContactScreen({
    super.key,
    required this.name,
    required this.phone,
  });

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  late TextEditingController nameController;
  late TextEditingController phoneController;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    phoneController = TextEditingController(text: widget.phone);
  }

  Future<void> saveToNativeContacts(String name, String phone) async {
    setState(() => isSaving = true);

    try {
      final granted = await FlutterContacts.requestPermission();
      if (!granted) {
        setState(() => isSaving = false);
        Get.snackbar("Permission Denied", "Please allow contact permission");
        return;
      }

      if (phone.trim().isEmpty) {
        setState(() => isSaving = false);
        Get.snackbar("Error", "Phone number is required to save contact");
        return;
      }

      final newContact = Contact()
        ..name.first = name.isNotEmpty ? name : "Unknown"
        ..phones = [Phone(phone)];

      await newContact.insert();

      // small delay to show spinner momentarily
      await Future.delayed(const Duration(milliseconds: 600));

      setState(() => isSaving = false);

      Get.snackbar(
        "Success",
        "Contact saved successfully!",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );

      // Navigate back after 1.5s delay so snackbar is visible
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) Get.back();
      });
    } catch (e) {
      setState(() => isSaving = false);
      Get.snackbar("Error", "Failed to save contact: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Contact"),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeadingText(
              "Scanned Contact Info",
              fontSize: 20.sp,
              color: AppColors.textDark,
              isBold: true,
            ),
            SizedBox(height: 25.h),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            TextField(
              controller: phoneController,
              decoration: InputDecoration(
                labelText: "Phone Number",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              keyboardType: TextInputType.phone,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save, color: Colors.white),
                label: Text(
                  isSaving ? "Saving..." : "Save to Contacts",
                  style: const TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onPressed: isSaving
                    ? null
                    : () => saveToNativeContacts(
                          nameController.text.trim(),
                          phoneController.text.trim(),
                        ),
              ),
            ),
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: isSaving ? null : () => Get.back(),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.primary),
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: const Text("Cancel"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }
}
