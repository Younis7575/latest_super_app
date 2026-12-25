import 'package:flutter/material.dart';
import 'package:fuodz/client/views/pages/payment/custom_webview.page.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:share/share.dart';

class ViewNews extends StatefulWidget {
  final String title;
  final String link;
  ViewNews(this.title, this.link);

  @override
  _ViewNewsState createState() => _ViewNewsState();
}

class _ViewNewsState extends State<ViewNews> {
  bool isLoading = false;

  @override
  void initState() {
    setState(() {
      isLoading = true;
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: CustomWebviewPage(
          selectedUrl: widget.link,
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColor.primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        onPressed: () {
          Share.share(widget.link);
        },
        label: Text('Share',style: TextStyle(color: AppColor.shimmerBaseColor),),
        icon: Icon(Icons.share,color: AppColor.shimmerBaseColor),
      ),
    );
  }
}
