import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:velocity_x/velocity_x.dart';

class HtmlTextView extends StatelessWidget {
  const HtmlTextView(this.htmlContent, {Key? key}) : super(key: key);

  final String htmlContent;

  @override
  Widget build(BuildContext context) {
    return HtmlWidget(
      textStyle: TextStyle(color: PaintColor.textColor),
      htmlContent,
      onTapImage: (ImageMetadata imageMetadata) {
        try {
          launchUrlString(imageMetadata.sources.first.url);
        } catch (e) {
          print(e);
        }
      },
      onTapUrl: (url) {
        return launchUrlString(url);
      },

    ).px20();
  }
}
