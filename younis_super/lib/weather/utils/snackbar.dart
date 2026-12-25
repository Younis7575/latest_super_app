import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SnackBarMessage {
  static void show(
      {required BuildContext context,
      required String message,
      int duration = 2}) {
    // Remove current visible snack-bar
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    // Show snack-bar
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
            color: Colors.white, fontStyle: FontStyle.normal, fontSize: 15.0),
        textScaleFactor: MediaQuery.of(context).size.width / 405,
      ),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(36))),
      duration: Duration(seconds: duration),
      backgroundColor: const Color(0x2255000000),
      elevation: (8 * MediaQuery.of(context).size.width) / 405,
      behavior: SnackBarBehavior.floating,
    ));
  }
}
