import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:chatapp/domain/constants/appcolors.dart';

class UiHelper {
  static Widget customImage({required String imgUrl}) {
    return Image.asset("assets/images/$imgUrl");
  }

  static Widget customTextField({
    required TextEditingController controller,
    required String text, // ✅ CHANGED: Text → text (lowercase)
    required TextInputType
    textInputType, // ✅ CHANGED: TextInputType → textInputType
    required BuildContext context,
    required ValueChanged<String> onChanged,
    String? errorText,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 45,
          width: 350,
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.containerdarkmode
                : AppColors.containerlightmode,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: errorText != null ? Colors.red : Colors.transparent,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.only(left: 10),
            child: TextField(
              controller: controller,
              keyboardType: textInputType, // ✅ CHANGED: lowercase
              onChanged: onChanged,
              maxLength: maxLength,
              inputFormatters: inputFormatters,
              decoration: InputDecoration(
                counterText: "",
                hintText: text, // ✅ CHANGED: lowercase
                hintStyle: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.hintdarkmode
                      : AppColors.hintlightmode,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              errorText,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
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
