import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/services/location.service.dart';
import 'package:fuodz/weather/provider/weather_provider.dart';
import 'package:fuodz/weather/screens/search_screen.dart';
import 'package:fuodz/weather/translations/locale_keys.g.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';

import '../../constants/ui_data/square_card.dart';

class WeatherHomeScreen extends StatefulWidget {
  const WeatherHomeScreen({
    Key? key,
  }) : super(key: key);

  @override
  _WeatherHomeScreenState createState() => _WeatherHomeScreenState();
}

class _WeatherHomeScreenState extends State<WeatherHomeScreen> {
  late double height, width;

  @override
  void initState() {
    WeatherController provider = Get.find<WeatherController>();

    provider.getWeatherData(
        context,
        LocationService.currenctAddress?.coordinates!.latitude ?? 0.0,
        LocationService.currenctAddress?.coordinates!.longitude ?? 0.0);
    provider.getAllDataSave(context);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    width = MediaQuery.of(context).size.width / 6.7;
    height = MediaQuery.of(context).size.height / 14;

    return GetBuilder<WeatherController>(builder: (provider) {
      if (!provider.isLoading.value) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.amber,
                Colors.amber
              ],
            ),
          ),
          child: Scaffold(
            backgroundColor: PaintColor.bgColor,
            body: Stack(
              children: [
                CustomScrollView(
                  slivers: <Widget>[  
                    SliverAppBar(
                      backgroundColor:PaintColor.appBarColor,
                      actions: [
                        IconButton(
                          icon: Icon(
                            Icons.search,
                            color: PaintColor.iconColor2,
                            size: width / 2.5,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => (const SearchScreen()),
                              ),
                            );
                          },
                        ),
                      ],
                      pinned: false,
                      expandedHeight: 340,
                      flexibleSpace: FlexibleSpaceBar(
                        background: Center(
                          child: Column(
                            children: [
                              const SizedBox(
                                height: 70,
                              ),
                              Text(
                                '${provider.weatherData.value.location?.name}',
                                style: TextStyle(
                                    fontSize: width / 3.5,
                                    color:  PaintColor.textColor,
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(
                                height: 8,
                              ),
                              Text(
                                '${formatDate2(provider.weatherData.value.location?.localtime ?? '')}',
                                style: TextStyle(
                                    fontSize: width / 4.5,
                                    color:PaintColor.textColor,
                                        ),
                              ),
                              const Padding(
                                padding: EdgeInsets.only(bottom: 20),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CachedNetworkImage(
                                      imageUrl:
                                          "https:${provider.weatherData.value.current?.condition?.icon}",
                                      placeholder: (context, url) => Container(
                                          width: width / 2.9,
                                          height: width / 2.9,
                                          padding: EdgeInsets.all(4),
                                          child: const Center(
                                              child:
                                                  CircularProgressIndicator())),
                                      errorWidget: (context, url, error) =>
                                          const Icon(Icons.error),
                                      fit: BoxFit.cover,
                                      imageBuilder: (context, imageProvider) =>
                                          Container(
                                            width: width * 1.5,
                                            height: width * 1.5,
                                            decoration: BoxDecoration(
                                              image: DecorationImage(
                                                image: imageProvider,
                                                fit: BoxFit.fill,
                                              ),
                                            ),
                                          )),
                                  Text(
                                    '${provider.tempUnit == "C" ? provider.weatherData.value.current?.tempC?.toInt() ?? "n/a" : provider.weatherData.value.current?.tempF?.toInt() ?? "n/a"} °',
                                    style: TextStyle(
                                      fontSize: width,
                                      color: PaintColor.textColor,
                                    ),
                                  ),
                                ],
                              ),
                              const Padding(
                                padding: EdgeInsets.only(bottom: 20),
                              ),
                              Text(
                                  provider.tempUnit == "C"
                                      ? '${provider.weatherData.value.forecast?.forecastday?[0].day?.mintempC?.toInt()} ° / '
                                          '${provider.weatherData.value.forecast?.forecastday?[0].day?.maxtempC?.toInt()} ° '
                                          '${LocaleKeys.feelsLike.tr} ${provider.weatherData.value.current?.feelslikeC?.toInt()} °'
                                      : '${provider.weatherData.value.forecast?.forecastday?[0].day?.mintempF?.toInt()} ° / '
                                          '${provider.weatherData.value.forecast?.forecastday?[0].day?.maxtempF?.toInt()} ° '
                                          '${LocaleKeys.feelsLike.tr} ${provider.weatherData.value.current?.feelslikeF?.toInt()} °',
                                  style: TextStyle(
                                    fontSize: width / 3.5,
                                    color: PaintColor.textColor,
                                  )),
                              const Padding(
                                padding: EdgeInsets.only(bottom: 12),
                              ),
                              Text(
                                  '${provider.weatherData.value.current?.condition?.text}',
                                  style: TextStyle(
                                    fontSize: width / 3.5,
                                    color:PaintColor.textColor,
                                  )),
                              const SizedBox(
                                height: 16,
                              ),
                              Padding(
                                padding: EdgeInsets.only(left: width / 4),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${LocaleKeys.lastUpdated.tr} ${formatDate(provider.weatherData.value.current?.lastUpdated ?? '')}',
                                      style: TextStyle(
                                          color: PaintColor.textColor,
                                          fontSize: width / 4.6),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ),

                    /// First Card(Hours) ====================================
                    SliverToBoxAdapter(
                      child: Container(
                          height: 210.0,
                          margin: EdgeInsets.all(4),
                          padding: EdgeInsets.all(width / 5),
                          child: Center(
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: provider.weatherData.value.forecast
                                      ?.forecastday?[0].hour?.length ??
                                  0,
                              itemBuilder: (BuildContext context, int index) {
                                return hourRecord(
                                    "${provider.weatherData.value.forecast?.forecastday?[0].hour?[index].condition?.icon}",
                                    "${provider.weatherData.value.forecast?.forecastday?[0].hour?[index].time}",
                                    "${provider.weatherData.value.forecast?.forecastday?[0].hour?[index].humidity}",
                                    provider.tempUnit == "C"
                                        ? "${provider.weatherData.value.forecast?.forecastday?[0].hour?[index].tempC?.toInt()}"
                                        : "${provider.weatherData.value.forecast?.forecastday?[0].hour?[index].tempF?.toInt()}");
                              },
                            ),
                          )),
                    ),

                    /// Second Card(Days) ====================================
                    SliverToBoxAdapter(
                        child: Container(
                            height: 250.0,
                            margin: const EdgeInsets.all(4),
                            padding: EdgeInsets.all(width / 5),
                            decoration: BoxDecoration(
                              // image: DecorationImage(
                              //   image: AssetImage(
                              //       "assets/background/my_image.png"),
                              //   fit: BoxFit.cover,
                              // ),
                            ),
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: provider.weatherData.value.forecast
                                      ?.forecastday?.length ??
                                  0,
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (BuildContext context, int index) {
                                return dayRecord(
                                    "${provider.weatherData.value.forecast?.forecastday?[index].date}",
                                    "${provider.weatherData.value.forecast?.forecastday?[index].day?.condition?.icon}",
                                    "${provider.weatherData.value.forecast?.forecastday?[index].day?.condition?.text}",
                                    provider.tempUnit == "C"
                                        ? "${provider.weatherData.value.forecast?.forecastday?[index].day?.mintempC?.toInt()}"
                                        : "${provider.weatherData.value.forecast?.forecastday?[index].day?.mintempF?.toInt()}",
                                    provider.tempUnit == "C"
                                        ? "${provider.weatherData.value.forecast?.forecastday?[index].day?.maxtempC?.toInt()}"
                                        : "${provider.weatherData.value.forecast?.forecastday?[index].day?.maxtempF?.toInt()}",
                                    provider.tempUnit == "C"
                                        ? "${provider.weatherData.value.forecast?.forecastday?[index].day?.avgtempC?.toInt()}"
                                        : "${provider.weatherData.value.forecast?.forecastday?[index].day?.avgtempF?.toInt()}");
                              },
                            ))),

                    /// Third Card(details) ==================================
                    SliverToBoxAdapter(
                      child: Container(
                        margin: EdgeInsets.all(4),
                        padding: EdgeInsets.all(width / 5), 
                        child: Column(
                          children: [
                            itemRecord('icon_humidity', LocaleKeys.humidity.tr,
                                '${provider.weatherData.value.current?.humidity ?? 'n/a'} %'),
                            // itemRecord('icon_pressure', LocaleKeys.pressure.tr,
                            //     '${provider.weatherData.value.current?.pressureMb} mb'),
                            itemRecord('icon_wind', LocaleKeys.windSpeed.tr,
                                '${provider.weatherData.value.current?.windKph} Kph'),
                            itemRecord(
                                'icon_direction',
                                LocaleKeys.windDirection.tr,
                                '${provider.weatherData.value.current?.windDir}'),
                            itemRecord(
                                'icon_precipitation',
                                LocaleKeys.precipitation.tr,
                                '${provider.weatherData.value.current?.precipMm} mm'),
                            itemRecord('icon_eye', LocaleKeys.visibility.tr,
                                '${provider.weatherData.value.current?.visKm} Km'),
                            itemRecord('icon_uv', LocaleKeys.uvIndex.tr,
                                '${provider.weatherData.value.current?.uv}'),
                          ],
                        ),
                      ),
                    ),

                    /// Forth card(astro) ====================================
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          itemRecord('icon_sunrise', LocaleKeys.sunrise.tr,
                              '${provider.weatherData.value.forecast?.forecastday?[0].astro?.sunrise}'),
                          itemRecord('icon_sunset', LocaleKeys.sunset.tr,
                              '${provider.weatherData.value.forecast?.forecastday?[0].astro?.sunset}'),
                          itemRecord('icon_moonrise', LocaleKeys.moonrise.tr,
                              '${provider.weatherData.value.forecast?.forecastday?[0].astro?.moonrise}'),
                          itemRecord('icon_moonset', LocaleKeys.moonset.tr,
                              '${provider.weatherData.value.forecast?.forecastday?[0].astro?.moonset}'),
                          itemRecord(
                              'icon_moon_phase',
                              LocaleKeys.moonPhase.tr,
                              '${provider.weatherData.value.forecast?.forecastday?[0].astro?.moonPhase}'),
                        ],
                      ),
                    ),

                    /// Fifth card(air) ======================================
                    SliverToBoxAdapter(
                      child: Container(
                        //height: 270.0,
                        margin: const EdgeInsets.all(4),
                        padding: EdgeInsets.all(width / 5),
                        
                      
                        child: Column(
                          children: [
                            itemRecord('icon_co2', 'CO2',
                                '${(provider.weatherData.value.current?.airQuality?.co)?.toStringAsFixed(1)} µg/m3'),
                            itemRecord('icon_so2', 'SO2',
                                '${(provider.weatherData.value.current?.airQuality?.so2)?.toStringAsFixed(1)} µg/m3'),
                            itemRecord('icon_no2', 'NO2',
                                '${(provider.weatherData.value.current?.airQuality?.no2)?.toStringAsFixed(1)} µg/m3'),
                            itemRecord('icon_o3', 'O3',
                                '${(provider.weatherData.value.current?.airQuality?.o3)?.toStringAsFixed(1)} µg/m3'),
                            itemRecord(
                                'icon_aqi',
                                LocaleKeys.airQualityIndex.tr,
                                '${getDefraIndex(provider.weatherData.value.current?.airQuality?.gbDefraIndex ?? 20)}'),
                          ],
                        ),
                      ),
                    ),

                    /// Six card(tips) =======================================
                    SliverToBoxAdapter(
                      child: Container(
                        //height: 220.0,
                        margin: const EdgeInsets.all(4),
                        padding: EdgeInsets.all(width / 5),
                        
                      
                        child: Column(
                          children: [
                            itemRecord('icon_rain', LocaleKeys.havingRain.tr,
                                '${provider.weatherData.value.forecast?.forecastday?[0].day?.dailyWillItRain == 1 ? 'Yes' : 'No'}'),
                            itemRecord('icon_rainy', LocaleKeys.chanceOfRain.tr,
                                '${provider.weatherData.value.forecast?.forecastday?[0].day?.dailyChanceOfRain} %'),
                            itemRecord('icon_snow', LocaleKeys.havingSnow.tr,
                                '${provider.weatherData.value.forecast?.forecastday?[0].day?.dailyWillItSnow == 1 ? 'Yes' : 'No'}'),
                            itemRecord('icon_snowy', LocaleKeys.chanceOfSnow.tr,
                                '${provider.weatherData.value.forecast?.forecastday?[0].day?.dailyChanceOfSnow} %'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      } else {
        return loadingAlert();
        // : addLocationAlert(themeNotifier);
      }
    });
    // });
  }

  getBackgroundImage(num code) {
    if (code == 1000) {
      return 'assets/background/clear.png';
    } else if (code == 1006 || code == 1003) {
      return 'assets/background/sunny.jpg';
    } else if (code == 1009) {
      return 'assets/background/heavycloud.png';
    } else if (code == 1030 || code == 1135 || code == 1147) {
      return 'assets/background/fog.jpg';
    } else if (code == 1183 ||
        code == 1186 ||
        code == 1189 ||
        code == 1180 ||
        code == 1240 ||
        code == 1243 ||
        code == 1246 ||
        code == 1063 ||
        code == 1072 ||
        code == 1150 ||
        code == 1153 ||
        code == 1198 ||
        code == 1201 ||
        code == 1168) {
      return 'assets/background/lightrain.png';
    } else if (code == 1195 || code == 1192 || code == 1171) {
      return 'assets/background/heavyrain.jpg';
    } else if (code == 1069 ||
        code == 1204 ||
        code == 1207 ||
        code == 1249 ||
        code == 1252 ||
        code == 1261 ||
        code == 1264 ||
        code == 1237) {
      return 'assets/background/sleet.png';
    } else if (code == 1276 || code == 1273 || code == 1087) {
      return 'assets/background/thunder.jpg';
    } else {
      return 'assets/background/snow.png';
    }
  }

  getDefraIndex(num index) {
    String str = '';
    if (1 <= index) {
      str = 'Low';
    } else if (4 <= index) {
      str = 'Moderate';
    } else if (7 <= index) {
      str = 'High';
    } else if (10 <= index) {
      str = 'Very High';
    } else {
      str = 'Very High';
    }

    return str;
  }

  formatDate(String date) {
    DateFormat dateFormat = DateFormat("yyyy-MM-dd HH:mm");
    DateFormat newFormat = DateFormat("dd/MM HH:mm");
    DateTime dd = dateFormat.parse(date);
    return newFormat.format(dd);
  }

  formatDate2(String date) {
    DateFormat dateFormat = DateFormat("yyyy-MM-dd HH:mm", 'en');
    DateFormat newFormat = DateFormat("EEE, dd MMMM", 'en');
    DateTime dd = dateFormat.parse(date);
    return newFormat.format(dd);
  }

  //Hour Records Widget --------------------------------------------------------
  Widget hourRecord(String imgUrl, String time, String humidity, String temp) {
    DateFormat dateFormat = DateFormat("yyyy-MM-dd HH:mm");
    DateTime dd = dateFormat.parse(time);
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CutCard(
        painter: SquareCard(),
        child: Container(
          width: 100,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  Text(
                    DateFormat.Hm().format(dd),
                    style: TextStyle(fontSize: width / 4, color: PaintColor.textColor,),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  CachedNetworkImage(
                      imageUrl: "https:$imgUrl",
                      placeholder: (context, url) => Container(
                          width: width * 0.85,
                          height: width * 0.85,
                          padding: const EdgeInsets.all(4),
                          child: const Center(child: CircularProgressIndicator())),
                      errorWidget: (context, url, error) => const Icon(Icons.error),
                      fit: BoxFit.cover,
                      imageBuilder: (context, imageProvider) => Container(
                            width: width * 0.85,
                            height: width * 0.85,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: imageProvider,
                                fit: BoxFit.fill,
                              ),
                            ),
                          )),
                  const SizedBox(
                    height: 8,
                  ),
                  Row(children: [
                    Image.asset(
                      'assets/images/icon_drop.png',
                      width: width / 5,
                      height: width / 5,
                    ),
                    Text(
                      '$humidity%',
                      style: TextStyle(color:PaintColor.textColor, fontSize: width / 4.5),
                    ),
                  ]),
                  const SizedBox(
                    height: 10,
                  ),
                  Text(
                    '$temp°',
                    style: TextStyle(fontSize: width / 3.5, color: PaintColor.textColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  //Day Records Widget ---------------------------------------------------------
  Widget dayRecord(String day, String imgUrl, String condition, String min,
      String max, String temp) {
    DateFormat dateFormat = DateFormat("yyyy-MM-dd");
    DateTime dd = dateFormat.parse(day);
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CutCard(
        painter: SquareCard(),
        child: Container(
          width: 150,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Text(
                        DateFormat('EEE').format(dd),
                        style: TextStyle(
                          fontSize: width / 4,
                          color:PaintColor.textColor,
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      CachedNetworkImage(
                          imageUrl: "https:$imgUrl",
                          placeholder: (context, url) => Container(
                              width: width * 0.85,
                              height: width * 0.85,
                              padding: EdgeInsets.all(4),
                              child:
                                  const Center(child: CircularProgressIndicator())),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                          fit: BoxFit.cover,
                          imageBuilder: (context, imageProvider) => Container(
                                width: width * 0.85,
                                height: width * 0.85,
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: imageProvider,
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              )),
                      const SizedBox(
                        height: 8,
                      ),
                      Text(
                        condition,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style:
                            TextStyle(color: Theme.of(context).textTheme.bodySmall!.color, fontSize: width / 4.5),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      const SizedBox(
                        height: 8,
                      ),
                      Text(
                        '$min°/$max°',
                        style:
                            TextStyle(color:PaintColor.textColor, fontSize: width / 4.5),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                        '$temp°',
                        style:
                            TextStyle(fontSize: width / 3.5, color: PaintColor.textColor,),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  //One Record -----------------------------------------------------------------
  Widget itemRecord(String img, String name, dynamic value) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CustomOutline(
        child: Container(
          height: 40,
          margin: EdgeInsets.all(width / 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Image(
                    image: AssetImage('assets/icon/' + img + '.png'),
                    height: 20,
                    width: 20,
                    fit: BoxFit.fill,
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 10),
                    child: Text(
                      name,
                      style: TextStyle(
                        color: PaintColor.textColor,
                        fontSize: 8,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                '$value',
                style: TextStyle(
                  color: PaintColor.textColor,
                  fontSize: width / 4,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  // widget add location alert
  Widget addLocationAlert(themeNotifier) {
    return Scaffold(
        backgroundColor: PaintColor.PaintBlue,
        body: AlertDialog(
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(0))),
          elevation: 5,
          title: Text(LocaleKeys.addLocation.tr,style: TextStyle(color: PaintColor.textColor,),),
          content: Text(LocaleKeys.no_loc_text.tr),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => (SearchScreen()),
                  ),
                );
              },
              child: Text(LocaleKeys.add.tr),
            ),
          ],
        ));
  }

  Widget loadingAlert() {
    return Scaffold( 
      body: Center(
        child: CircularProgressIndicator(
          color: AppColor.primaryColor,
        ),
      ),
    );
  }
}
