import 'dart:io';

import 'package:fuodz/E-School/Controller/appConfigurationCubit.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart'; // Changed from flutter_bloc to get
import 'package:url_launcher/url_launcher.dart';

class ForceUpdateDialogContainer extends StatelessWidget {
  const ForceUpdateDialogContainer({Key? key}) : super(key: key);

  Widget _buildUpdateButton(BuildContext context) {
    return CupertinoButton(
      child: Text(UiUtils.getTranslatedLabel(context, updateKey)),
      onPressed: () async {
        final appUrl = Get.find<AppConfigurationController>().getAppLink();
        if (await canLaunchUrl(Uri.parse(appUrl))) {
          launchUrl(Uri.parse(appUrl));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      child: Center(
        child: Platform.isIOS
            ? CupertinoAlertDialog(
                title: Text(
                  UiUtils.getTranslatedLabel(context, newUpdateAvailableKey),
                ),
                actions: [_buildUpdateButton(context)],
              )
            : AlertDialog(
                title: Text(
                  UiUtils.getTranslatedLabel(context, newUpdateAvailableKey),
                ),
                actions: [_buildUpdateButton(context)],
              ),
      ),
    );
  }
}
