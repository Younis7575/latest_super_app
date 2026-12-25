import 'dart:async';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';


import 'dart:async';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DoubleBackToCloseApp extends StatelessWidget {
  final SnackBar snackBar;
  final Widget child;

  const DoubleBackToCloseApp({
    Key? key,
    required this.snackBar,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => _handleWillPop(context),
      child: child,
    );
  }

  Future<bool> _handleWillPop(BuildContext context) async {
    if (Get.isSnackbarOpen) {
      // If the Snackbar is already visible, allow the pop
      return true;
    } else {
      // Hide current Snackbar if any
      Get.closeCurrentSnackbar();
      // Show new Snackbar
      Get.showSnackbar(snackBar.toGetSnackbar());
      return false;
    }
  }
}

extension SnackBarExtension on SnackBar {
  // Convert Flutter SnackBar to GetX Snackbar
  GetSnackBar toGetSnackbar() {
    return GetSnackBar(
      message: this.content.toString(),
      duration: this.duration ?? const Duration(seconds: 2),
      // You can customize more properties as needed
    );
  }
}
