import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

void showSnackBar(BuildContext context, String message, Color backgroundColor) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: backgroundColor,
      content: Text(message, style: TextStyle(color: AppColor.onStatus)),
    ),
  );
}
