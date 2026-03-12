import 'package:flutter/material.dart';
import 'package:voting_system/helper/resources/dimension_resources.dart';

class CustomSnackBar {
  static void show(
      BuildContext context, {
        required String message,
        Color backgroundColor = Colors.redAccent,
      }) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.all(Dim.D_20),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dim.D_8)),
      padding: EdgeInsets.all(Dim.D_20),
      backgroundColor: backgroundColor,
      content: Text(
        message,
        style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold),
      ),
    ));
  }
}
