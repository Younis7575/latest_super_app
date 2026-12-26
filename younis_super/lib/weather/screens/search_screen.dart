import 'package:fuodz/utils/safe.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/weather/model/location_search.dart';
import 'package:fuodz/weather/provider/weather_provider.dart';
import 'package:fuodz/weather/translations/locale_keys.g.dart';
import 'package:fuodz/weather/utils/colors.dart';
import 'package:fuodz/weather/utils/config.dart';
import 'package:fuodz/weather/utils/snackbar.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  _SearchScreen createState() => _SearchScreen();
}

class _SearchScreen extends State<SearchScreen> {
  late double heightScale, widthScale;
  List<LocationSuggestion> savedLocationList = [];
  List<dynamic> _placeList = [];
  final _controller = TextEditingController();
  bool isFirstTime = false;
  Position? position;
  bool isLoading = false;

  @override
  initState() {
    getSavedLocation();
    if (savedLocationList.isEmpty) {
      isFirstTime = true;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    widthScale = MediaQuery.of(context).size.width / 6.7;
    heightScale = MediaQuery.of(context).size.height / 14;
    return Scaffold( 
      backgroundColor: PaintColor.bgColor,
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
       Padding(
         padding: const EdgeInsets.only(left: 30,right: 30,top: 60),
         child: Center(
           child: CustomPaint(
            painter: CustomSuperForm(),
             child: TextField(
               textAlignVertical: TextAlignVertical.center,
               onChanged: (text) {
                 _onChanged(text);
               },
               controller: _controller,
               style: TextStyle(fontSize: widthScale / 3.5,color: Theme.of(context).textTheme.bodySmall!.color),
               decoration: InputDecoration(
                 hintStyle: TextStyle(fontSize: widthScale / 3.5,color: Theme.of(context).textTheme.bodyMedium!.color),
                 border: InputBorder.none, 
           
           
                 hintText: LocaleKeys.search.tr,
                 focusColor: Colors.white,
                 floatingLabelBehavior: FloatingLabelBehavior.never,
                 prefixIcon: Material(
                   color: Colors.transparent,
                   shape: const CircleBorder(),
                   clipBehavior: Clip.hardEdge,
                   child: IconButton(
                       onPressed: () {
                         Navigator.pop(context);
                       },
                       icon: Icon(Icons.arrow_back_ios_rounded,color: AppColor.shimmerBaseColor,
                           size: widthScale * 0.38)),
                 ),
                 suffixIcon: Material(
                   color: Colors.transparent,
                   shape: const CircleBorder(),
                   clipBehavior: Clip.hardEdge,
                   child: IconButton(
                     icon: Icon(Icons.close, size: widthScale * 0.38,color: AppColor.shimmerBaseColor,),
                     onPressed: () {
                       _controller.clear();
                       setState(() {
                         _placeList.clear();
                       });
                     },
                   ),
                 ),
               ),
             ),
           ),
         ),
       ),
        const SizedBox(height: 16),
        !isLoading
            ? Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: _placeList.isNotEmpty
                      ? Container(
                          padding: EdgeInsets.all(0.2 * widthScale),
                          decoration: BoxDecoration(
                            color: PaintColor.bgColor,
                            borderRadius: BorderRadius.circular(36),
                          ),
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: _placeList.length,
                            itemBuilder: (context, index) {
                              return Column(
                                children: [
                                  ListTile(
                                    onTap: () {
                                      setState(() {
                                        FocusScope.of(context)
                                            .requestFocus(FocusNode());
      
                                        if (savedLocationList.any((item) =>
                                            item.id == _placeList[index].id)) {
                                          SnackBarMessage.show(
                                            context: context,
                                            message: LocaleKeys.already_loc.tr,
                                          );
                                        } else if (savedLocationList.length ==
                                            8) {
                                          SnackBarMessage.show(
                                            context: context,
                                            message: LocaleKeys.max_loc_text.tr,
                                          );
                                        } else {
                                          _controller.clear();
                                          saveLocation(_placeList[index]);
                                          WeatherController provider =
                                              Get.find<WeatherController>();
                                          //provider.setSelectedLocation(_placeList[index]);
                                          provider.setIsEmpty(false);
                                          provider.getLocationList(
                                              context, true);
                                          provider.setSaveData(true);
                                          provider.getAllDataSave(
                                            context,
                                          );
                                          //locController.text = _placeList[index]["description"];
                                          Navigator.pop(context);
                                        }
                                      });
                                    },
                                    title: Text('${_placeList[index].name}',
                                        style: TextStyle(
                                            fontSize: widthScale / 3.5 ,color: PaintColor.textColor)),
                                    subtitle: Text(
                                        '${_placeList[index].region}${_placeList[index].region == null ? '' : ' '}${_placeList[index].country}',
                                        style: TextStyle(
                                            fontSize: widthScale / 4.3)),
                                  ),
                                  index != _placeList.length - 1
                                      ? const Divider()
                                      : Container()
                                ],
                              );
                            },
                          ),
                        )
                      : Container(),
                ),
              )
            : Expanded(
                child: Center(
                  child: SpinKitFadingFour(
                    color: kAccentBlue,
                    size: widthScale,
                  ),
                ),
              ),
      ]),
      floatingActionButton: FloatingActionButton(
      
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        onPressed: () async {
          setState(() {
            isLoading = true;
          });
          position = await _determinePosition();

          LocationSuggestion loc = LocationSuggestion();

          WeatherController provider = Get.find<WeatherController>();
          provider.setIsLoading(true);
          provider.getWeatherData(
              context, position?.latitude ?? 0, position?.longitude ?? 0);
          await Future.delayed(const Duration(seconds: 2));
          loc.lat = position?.latitude;
          loc.lon = position?.longitude;
          loc.id = DateTime.now().millisecondsSinceEpoch;
          loc.name = provider.weatherData.value.location?.name;
          loc.country = provider.weatherData.value.location?.country;
          loc.region = provider.weatherData.value.location?.region;

          saveLocation(loc);
          provider.setIsEmpty(false);
          provider.getLocationList(context, true);

          setState(() {
            isLoading = false;
          });
          Navigator.pop(context);
        },
        backgroundColor:PaintColor.appBarColor,
        child:   Icon(
          Icons.my_location,
          color: AppColor.shimmerBaseColor,
        ),
      ),
    );
  }

  _onChanged(text) {
    getSuggestion(text);
  }

  // http request for location search
  void getSuggestion(String input) async {
    String baseURL = Config.searchLocation + "&q=$input";

    var response = await http.get(Uri.parse(baseURL));
    if (response.statusCode == 200) {
      setState(() {
        _placeList = locationFromJson(response.body);
        print("${response.body}");
      });
    } else {
      throw Exception('Failed to load predictions');
    }
  }

  List<LocationSuggestion> locationFromJson(String str) =>
      List<LocationSuggestion>.from(
          Safe.list(json.decode(str)).map((x) => LocationSuggestion.fromJson(Safe.map(x))));

  // get saved locations from shared pref
  getSavedLocation() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var stringValue = prefs.getString('LOCATION_LIST');
    if (stringValue != null) {
      savedLocationList = locationFromJson(stringValue);
    }
  }

  // save locations to shared pref
  saveLocation(LocationSuggestion loc) async {
    savedLocationList.add(loc);
    String location = jsonEncode(savedLocationList);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('LOCATION_LIST', location);
  }

  // get GPS location
  Future<Position> _determinePosition() async {
    LocationPermission permission;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissions are denied, next time you could try
        // requesting permissions again (this is also where
        // Android's shouldShowRequestPermissionRationale
        // returned true. According to Android guidelines
        // your App should show an explanatory UI now.
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    // When we reach here, permissions are granted and we can
    // continue accessing the position of the device.
    return await Geolocator.getCurrentPosition();
  }
}
