import 'package:fuodz/E-School/Controller/appSettingsCubit.dart';
import 'package:fuodz/E-School/ui/widgets/appSettingsBlocBuilder.dart';
import 'package:fuodz/E-School/ui/widgets/customAppbar.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({Key? key}) : super(key: key);

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();

  static Route route(RouteSettings routeSettings) {
    return CupertinoPageRoute(
      builder: (_) => const PrivacyPolicyScreen(),
    );
  }
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  final String privacyPolicyType = "privacy_policy";

  @override
  void initState() {
    Future.delayed(Duration.zero, () {
      Get.find<AppSettingsController>()
          .fetchAppSettings(type: privacyPolicyType);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          AppSettingsBlocBuilder(
            appSettingsType: privacyPolicyType,
          ),
          CustomAppBar(
            title: UiUtils.getTranslatedLabel(context, privacyPolicyKey),
          )
        ],
      ),
    );
  }
}
