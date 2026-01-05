import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitial());

  File? profileImage;

  final ImagePicker _picker = ImagePicker();

  Future<void> pickImage(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 70,
    );

    if (picked != null) {
      profileImage = File(picked.path);
      emit(ProfileImageSelected(profileImage!));
    }
  }

  Future<void> submitProfile({
    required String firstName,
    required String lastName,
  }) async {
    emit(ProfileLoading());

    try {
     
      await Future.delayed(const Duration(seconds: 2));

      // Example payload:
      // {
      //   "first_name": firstName,
      //   "last_name": lastName,
      //   "profile_image": multipart
      // }

      emit(ProfileSuccess());
    } catch (e) {
      emit(ProfileError("Failed to save profile"));
    }
  }
}
