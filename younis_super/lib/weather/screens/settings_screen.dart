import 'package:get/get.dart';
import 'package:flutter/material.dart';

import 'package:flutter_html/flutter_html.dart';

import 'package:fuodz/weather/provider/weather_provider.dart';
import 'package:fuodz/weather/screens/location_manage_screen.dart';
import 'package:fuodz/weather/translations/locale_keys.g.dart';
import 'package:fuodz/weather/utils/colors.dart';
import 'package:fuodz/weather/utils/config.dart';

import 'package:fuodz/weather/utils/shared_pref.dart';
import 'package:collection/collection.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    Key? key,
  }) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double height, width;
  String? unit;
  String? language;
  int selectedRadio = -1;
  int selectedLanguage = -1;
  bool isDarkMode = true;
  String htmlPrivacy = '';
  String htmlTerms = '';

  @override
  void initState() {
    super.initState();
    getSavedUnit();
    loadAsset(context);
  }

  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width / 6.7;
    height = MediaQuery.of(context).size.height / 14;

    return   Scaffold(
        backgroundColor:
            kLightBackground,
        body: SingleChildScrollView(
          child: Column(
            children: [
              /// header
              Padding(
                padding: EdgeInsets.only(
                    top: height * 0.7, bottom: 0.5 * height, left: 4),
                child: Row(
                  children: [
                    IconButton(
                      splashRadius: 24,
                      icon: Icon(
                        Icons.arrow_back_ios_rounded,
                        size: width * 0.38,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                    const SizedBox(
                      width: 4,
                    ),
                    Text(
                      LocaleKeys.weatherSettings.tr,
                      style: TextStyle(fontSize: width / 3.4),
                    )
                  ],
                ),
              ),

              /// menu title - general
              Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 0.4 * width),
                    child: Text(
                      LocaleKeys.general.tr,
                      style: TextStyle(
                          fontSize: width / 4.2,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold),
                    ),
                  )),

              /// menu general section
              Container(
                width: double.infinity,
                margin: EdgeInsets.only(
                    top: 0.1 * height, bottom: 0.3 * height, left: 2, right: 2),
                padding: EdgeInsets.all(0.28 * height),
                decoration: BoxDecoration(
                    color:  kLightCardBackground,
                    borderRadius: const BorderRadius.all(Radius.circular(25))),
                child: Column(
                  children: [
                    ListTile(
                      title: Text(
                        LocaleKeys.unit.tr,
                        style: TextStyle(fontSize: width / 3.6),
                      ),
                      subtitle: Text(
                        '$unit',
                        style: TextStyle(fontSize: width / 4.3),
                      ),
                      onTap: () {
                        showTempOptions();
                      },
                    ),
                    const Divider(),
                    ListTile(
                      title: Text(LocaleKeys.manageLocations.tr,
                          style: TextStyle(fontSize: width / 3.6)),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => (const LocationManage()),
                          ),
                        );
                      },
                    ),
                    const Divider(),
                    ListTile(
                      title: Text(LocaleKeys.selectLanguage.tr,
                          style: TextStyle(fontSize: width / 3.6)),
                      subtitle: Text('$language',
                          style: TextStyle(fontSize: width / 4.3)),
                      onTap: () {
                        showLanguageOptions();
                      },
                    ),
                   ],
                ),
              ),

              /// menu title - about
              Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 0.4 * width),
                    child: Text(LocaleKeys.about.tr,
                        style: TextStyle(
                            fontSize: width / 4.2,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold)),
                  )),

              /// menu about section
              Container(
                width: double.infinity,
                margin: EdgeInsets.only(
                    top: 0.1 * height, bottom: 0.3 * height, left: 2, right: 2),
                padding: EdgeInsets.all(0.28 * height),
                decoration: BoxDecoration(
                    color:  kLightCardBackground,
                    borderRadius: const BorderRadius.all(Radius.circular(25))),
                child: Column(
                  children: [
                    ListTile(
                      title: Text(LocaleKeys.about.tr,
                          style: TextStyle(fontSize: width / 3.6)),
                      subtitle: Text(LocaleKeys.about_text.tr,
                          style: TextStyle(fontSize: width / 4.3)),
                    ),
                    const Divider(),
                    ListTile(
                      title: Text(LocaleKeys.privacyPolicy.tr,
                          style: TextStyle(fontSize: width / 3.6)),
                      onTap: () {
                        showPrivacyAndTerms(
                            LocaleKeys.privacyPolicy.tr, htmlPrivacy);
                      },
                    ),
                    const Divider(),
                    ListTile(
                      title: Text(LocaleKeys.termsConditions.tr,
                          style: TextStyle(fontSize: width / 3.6)),
                      onTap: () {
                        showPrivacyAndTerms(
                            LocaleKeys.termsConditions.tr, htmlTerms);
                      },
                    ),
                    const Divider(),
                    ListTile(
                      title: Text(LocaleKeys.version.tr,
                          style: TextStyle(fontSize: width / 3.6)),
                      subtitle: Text(Config.appVersion,
                          style: TextStyle(fontSize: width / 4.3)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    
  }

  // get saved unit
  getSavedUnit() async {
    String val = await getTempUnit();
    setState(() {
      if (val == 'C') {
        selectedRadio = 1;
        unit = LocaleKeys.celsius.tr;
      } else if (val == 'F') {
        selectedRadio = 2;
        unit = LocaleKeys.fahrenheit.tr;
      }
    });
  }

  // temp unit radio button handler
  radioButtonHandler(int value) {
    WeatherController provider = Get.find<WeatherController>();

    setState(() {
      selectedRadio = value;
      if (selectedRadio == 1) {
        unit = LocaleKeys.celsius.tr;
        provider.setTempUnit('C');
        saveTempUnit('C');
      } else if (selectedRadio == 2) {
        unit = LocaleKeys.fahrenheit.tr;
        provider.setTempUnit('F');
        saveTempUnit('F');
      }
    });
  }

  // temp unit showing alert
  showTempOptions() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(25.0))),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(mainAxisSize: MainAxisSize.min, children: [
                RadioListTile(
                  value: 1,
                  groupValue: selectedRadio,
                  onChanged: (int? value) {
                    radioButtonHandler(value!);
                    Navigator.pop(context);
                  },
                  title: Text(LocaleKeys.celsius.tr),
                ),
                RadioListTile(
                  value: 2,
                  groupValue: selectedRadio,
                  onChanged: (int? value) {
                    radioButtonHandler(value!);
                    Navigator.pop(context);
                  },
                  title: Text(LocaleKeys.fahrenheit.tr),
                ),
              ]);
            },
          ),
        );
      },
    );
  }

  // temp unit showing alert
  showLanguageOptions() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(25.0))),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: Config.languages
                      .mapIndexed<Widget>((index, item) => RadioListTile(
                            activeColor: kAccentBlue,
                            value: index,
                            groupValue: selectedLanguage,
                            onChanged: (int? value) {
                              Navigator.pop(context);
                            },
                            title: Text('${item.name}'),
                          ))
                      .toList());
            },
          ),
        );
      },
    );
  }

  // show privacy & terms alert
  showPrivacyAndTerms(String type, String content) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          insetPadding: EdgeInsets.symmetric(
              horizontal: 0.4 * width, vertical: height * 14 * 0.1),
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(35.0))),
          child: Container(
            width: double.infinity,
            //height: height*14*0.8,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    left: width * 0.3,
                    right: width * 0.3,
                    top: 0.2 * height,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        type,
                        style: TextStyle(
                            fontSize: width / 3, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        splashRadius: 24,
                        icon: Icon(
                          Icons.close,
                          size: width * 0.38,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(
                              left: width * 0.2,
                              right: width * 0.2,
                              bottom: 0.2 * height),
                          child: Html(
                            data: content,
                          ),
                        )
                      ],
                    ),
                    //),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  // load from privacy & terms from assets
  loadAsset(BuildContext context) async {
    String privacy = await DefaultAssetBundle.of(context)
        .loadString('assets/privacy_policy.html');
    String terms = await DefaultAssetBundle.of(context)
        .loadString('assets/terms_conditions.html');
    setState(() {
      htmlPrivacy = privacy;
      htmlTerms = terms;
    });
  }
}
