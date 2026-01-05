import 'package:flutter/material.dart';
import 'package:chatapp/domain/constants/appcolors.dart';

class UiHelper {
  static Widget customImage({required String imgUrl}) {
    return Image.asset("assets/images/$imgUrl");
  }

  static Widget customTextField({
    required TextEditingController controller,
    required String Text,
    required TextInputType TextInputType,
    required BuildContext context,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      height: 45,
      width: 350,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.containerdarkmode
            : AppColors.containerlightmode,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: TextField(
          controller: controller,
          keyboardType: TextInputType,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: Text,
            hintStyle: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.hintdarkmode
                  : AppColors.hintlightmode,
            ),
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  static Widget customButton({
    required String buttonName,
    required VoidCallback callback,
    Color? buttonColor,
  }) {
    return SizedBox(
      height: 52,
      width: 327,
      child: ElevatedButton(
        onPressed: callback,
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor ?? AppColors.buttonlightmode,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text(
          buttonName,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  static Widget customText({
    required String text,
    required int fontSize,
    required BuildContext context,
    required FontWeight fontWeight,
    required String fontFamily,
  }) {
    return Text(
      text,
      style: TextStyle(
        fontSize: fontSize.toDouble(),
        fontWeight: fontWeight,
        fontFamily: fontFamily.isEmpty ? null : fontFamily,
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : Colors.black,
      ),
    );
  }
}