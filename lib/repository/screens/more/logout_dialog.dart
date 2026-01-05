
import 'package:flutter/material.dart';

void logout(BuildContext context) {
  Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
}
