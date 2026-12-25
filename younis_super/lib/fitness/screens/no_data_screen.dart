import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/utils/app_images.dart';

class NoDataScreen extends StatefulWidget {
  static String tag = '/NoDataScreen';

  final String? mTitle;
  NoDataScreen({this.mTitle});
  @override
  NoDataScreenState createState() => NoDataScreenState();
}

class NoDataScreenState extends State<NoDataScreen> {
  @override
  void initState() {
    super.initState();
    init();
  }

  init() async {
    //
  }

  @override
  void setState(fn) {
    if (mounted) super.setState(fn);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(no_data_found, height: context.height() * 0.2, width: context.width() * 0.4),
          16.height,
          Text(widget.mTitle?? "NoFoundData", style: boldTextStyle()),
        ],
      ).center(),
    );
  }
}
