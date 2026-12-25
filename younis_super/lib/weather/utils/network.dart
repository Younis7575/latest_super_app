import 'dart:io';
import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/weather/translations/locale_keys.g.dart';

class NetworkHelper {
  static Future<bool> checkNetwork() async {
    bool networkResults = true;

    try {
      final result = await InternetAddress.lookup('google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        networkResults = true;
      }
    } catch (e) {
      networkResults = false;
    }
    return networkResults;
  }

  static void showAlert(BuildContext context, String title, String subtitle) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(title),
            content: Text(subtitle),
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(20.0))),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(LocaleKeys.ok.tr),
              ),
            ],
          );
        });
  }
}
