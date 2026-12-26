import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/extensions/common.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/shared_pref.dart';
import 'package:fuodz/fitness/extensions/system_utils.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';

class ThemeSelectionDialog extends StatefulWidget {
  static String tag = '/ThemeSelectionDialog';

  @override
  ThemeSelectionDialogState createState() => ThemeSelectionDialogState();
}

class ThemeSelectionDialogState extends State<ThemeSelectionDialog> {
  List<String> themeModeList = [ "Light",  "Dark",  "SystemDefault"];

  int? currentIndex = 0;

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    // currentIndex = getIntAsync(THEME_MODE_INDEX);
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.width(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            alignment: Alignment.topLeft,
            decoration: boxDecorationWithShadow(backgroundColor: SuperLook.raised, borderRadius: radiusOnly(topRight: defaultRadius, topLeft: defaultRadius)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text( "SelectTheme", style: boldTextStyle(size: 20, color: Colors.white)).paddingLeft(12),
                CloseButton(color: Colors.white),
              ],
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.only(bottom: 8),
            itemCount: themeModeList.length,
            itemBuilder: (BuildContext context, int index) {
              return RadioListTile(
                value: index,
                dense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 8),
                groupValue: currentIndex,
                activeColor: primaryColor,
                title: Text(themeModeList[index], style: primaryTextStyle()),
                onChanged: (dynamic val) {
                  currentIndex = val;
                  // setValue(THEME_MODE_INDEX, val);
                  // if (val == ThemeModeSystem) {
                  //   appStore.setDarkMode(MediaQuery.of(context).platformBrightness == Brightness.dark);
                  // } else if (val == ThemeModeLight) {
                  //   appStore.setDarkMode(false);
                  // } else if (val == ThemeModeDark) {
                  //   appStore.setDarkMode(true);
                  // }
                  setState(() {});
                  afterBuildCreated(() {
                    finish(context);
                  });
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
