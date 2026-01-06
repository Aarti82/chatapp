import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitial());

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  File? profileImage;

  // Pick image from camera or gallery
  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (pickedFile != null) {
        profileImage = File(pickedFile.path);
        print("✅ Image picked: ${pickedFile.path}");
        emit(ProfileInitial()); // Trigger rebuild to show image
      }
    } catch (e) {
      print("❌ Image picker error: $e");
      emit(ProfileError("Failed to pick image: ${e.toString()}"));
    }
  }

  // Submit profile data to Firebase
  Future<void> submitProfile({
    required String firstName,
    required String lastName,
  }) async {
    emit(ProfileLoading());

    try {
      final user = _auth.currentUser;
      if (user == null) {
        emit(ProfileError("User not authenticated"));
        return;
      }

      print("👤 Current user: ${user.uid}");

      String? imageUrl;

      // Upload image to Firebase Storage if selected
      if (profileImage != null) {
        try {
          imageUrl = await _uploadImageToStorage(user.uid, profileImage!);
          print("✅ Image uploaded successfully: $imageUrl");
        } catch (e) {
          print("⚠️ Image upload failed: $e");
          // Continue without image - don't fail the entire profile save
          imageUrl = '';
        }
      } else {
        imageUrl = '';
        print("ℹ️ No image selected");
      }

      // Update Firebase Auth display name
      String displayName = lastName.isEmpty
          ? firstName
          : "$firstName $lastName";

      await user.updateDisplayName(displayName);
      print("✅ Display name updated: $displayName");

      if (imageUrl != null && imageUrl.isNotEmpty) {
        await user.updatePhotoURL(imageUrl);
        print("✅ Photo URL updated in Auth");
      }

      // Save user data to Firestore
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'firstName': firstName,
        'lastName': lastName,
        'displayName': displayName,
        'phoneNumber': user.phoneNumber ?? '',
        'photoURL': imageUrl ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      print("✅ Profile saved to Firestore");
      print("📸 photoURL in Firestore: $imageUrl");

      emit(ProfileSuccess());
    } on FirebaseException catch (e) {
      print("❌ Firebase Error: ${e.code} - ${e.message}");
      emit(ProfileError(e.message ?? "Failed to save profile"));
    } catch (e) {
      print("❌ Error: $e");
      emit(ProfileError("An error occurred: ${e.toString()}"));
    }
  }

  // Upload image to Firebase Storage
  Future<String> _uploadImageToStorage(String uid, File imageFile) async {
    try {
      print("📤 Starting upload for user: $uid");

      // Create reference with proper path
      final ref = _storage.ref().child('profile_images/$uid.jpg');

      print("📍 Upload path: ${ref.fullPath}");
      print("📂 Bucket: ${ref.bucket}");

      // Upload file
      final uploadTask = await ref.putFile(
        imageFile,
        SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {'userId': uid},
        ),
      );

      print("✅ Upload complete");

      // Get download URL
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      print("🔗 Download URL: $downloadUrl");
      return downloadUrl;
    } on FirebaseException catch (e) {
      print("❌ Storage Error Code: ${e.code}");
      print("❌ Storage Error Message: ${e.message}");
      print("❌ Full error: $e");
      throw Exception("Failed to upload image: [${e.code}] ${e.message}");
    } catch (e) {
      print("❌ Unexpected error: $e");
      throw Exception("Failed to upload image: ${e.toString()}");
    }
  }
}
