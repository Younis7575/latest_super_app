import 'package:fuodz/zocdoc/en.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpCenter extends StatefulWidget {
  @override
  _HelpCenterState createState() => _HelpCenterState();
}

class _HelpCenterState extends State<HelpCenter> {
  String fileText = "";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHtmlFromAssets();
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
                      onLinkTap: (url, _, __, ___) {
                        launch(url!);
                      },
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
                HELP_CENTER,
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600, color: WHITE, fontSize: 22),
              )
            ],
          ),
        ),
      ],
    );
  }

  _loadHtmlFromAssets() async {
    String x = await rootBundle.loadString('assets/helpcenter.html');

    setState(() {
      fileText = x;
      isLoading = false;
    });
  }
}
