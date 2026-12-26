// ignore_for_file: empty_catches
import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/carlink/utils/light_scaffold.dart';
import 'dart:convert';
import 'package:fuodz/carlink/utils/Dark_lightmode.dart';
import 'package:get/get.dart';
import 'package:fuodz/carlink/utils/own_server_http.dart' as http;
import 'package:fuodz/carlink/utils/config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import '../../model/policy_modal.dart';
import '../../utils/Colors.dart';
import '../../utils/common.dart';
import '../../utils/fontfameli_model.dart';

class PageListScreen extends StatefulWidget {
  final String title;
  final String description;
  const PageListScreen({super.key, required this.title, required this.description});

  @override
  State<PageListScreen> createState() => _PageListScreenState();
}

class _PageListScreenState extends State<PageListScreen> {
  // late ColorNotifire notifire;
  late PolicyPage pPage;
  bool loading = true;
  Future policy() async {
    try{
      var response = await http.post(Uri.parse(Config.baseUrl+Config.policy), headers: {
        'Content-Type': 'application/json',
      });
      if(response.statusCode == 200){
        setState(() {
          pPage = policyPageFromJson(response.body);
          loading = false;
        });
        var data = jsonDecode(response.body.toString());
        return data;
      } else {}
    } catch(e){}
  }
  @override
  Widget build(BuildContext context) {
    // final notifire = Get.find<ColorNotifire>();
    return LightScaffold(
      // backgroundColor: notifire.getbgcolor,
      appBar: AppBar(
        backgroundColor: SuperLook.bar,
        centerTitle: true,
        elevation: 0,
        title: Text(widget.title, style: TextStyle(fontFamily: FontFamily.europaBold, color: WhiteColor, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Center(
            child: HtmlWidget(
              renderMode: RenderMode.column,
              onLoadingBuilder: (context, element, loadingProgress) {
                return SizedBox(
                    height: MediaQuery.of(context).size.height,
                    width: MediaQuery.of(context).size.width,
                    child: loader());
              },
              widget.description,
              textStyle: TextStyle(
                // color: notifire.getwhiteblackcolor,
                 fontSize: 17, fontFamily: FontFamily.europaWoff),
            ),
          ),
        ),
      ),
    );
  }
}
