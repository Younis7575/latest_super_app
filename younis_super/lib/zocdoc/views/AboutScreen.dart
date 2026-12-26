import 'package:fuodz/utils/safe.dart';
import 'dart:convert';
import 'package:fuodz/zocdoc/en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';

class AboutScreen extends StatefulWidget {
  @override
  _AboutScreenState createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String fileText = "";
  bool isLoading = true;

  InAppWebViewController? webViewController;
  String url = "";
  double progress = 0;
  final GlobalKey webViewKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    AboutUs();
  }

  AboutUs() async {
    final response =
        await get(Uri.parse("$SERVER_ADDRESS/about")).catchError((e) {
      setState(() {
        isLoading = true;
      });
      return e;
    });

    print("API : " + response.request!.url.toString());

    final jsonResponse = jsonDecode(response.body);
    print(jsonResponse.toString());
    if (response.statusCode == 200 && jsonResponse['status'] == 1) {
      if (mounted) {
        setState(() {
          fileText = Safe.str(jsonResponse['data']["about"]);
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
          appBar: AppBar(
            flexibleSpace: header(),
            leading: Container(),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: isLoading
                  ? Center(
                      child: CircularProgressIndicator(),
                    )
                  : Html(
                      data: """$fileText""",
                    ),
            ),
          )),
    );
  }

  Widget header() {
    return Stack(
      children: [
    
        Container(
          height: 60,
          child: Row(
            children: [
              SizedBox(
                width: 15,
              ),
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Icon(Icons.arrow_back, color: Colors.white),
              ),
              SizedBox(
                width: 10,
              ),
              Text(
                ABOUT_US,
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w600, color: WHITE, fontSize: 22),
              )
            ],
          ),
        ),
      ],
    );
  }

}
