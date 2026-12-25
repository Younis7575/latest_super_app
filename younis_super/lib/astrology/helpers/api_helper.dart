import 'dart:convert';
import 'dart:developer';

import 'package:fuodz/constants/api.dart';
import 'package:http/http.dart' as http;

import '../models/astrology.dart';

class ApiHelper {
  ApiHelper._();
  static ApiHelper apiHelper = ApiHelper._();

  getAstrologyData({required String sunShine, required String day}) async {
    log(sunShine);
    http.Response response = await http.get( 
          Uri.parse(
            "https://best-daily-astrology-and-horoscope-api.p.rapidapi.com/api/Detailed-Horoscope/?zodiacSign=${sunShine.toLowerCase()}"),
        headers: {
          "x-rapidapi-key": astrologyApi,
          'x-rapidapi-host':
              "best-daily-astrology-and-horoscope-api.p.rapidapi.com"
        });

    log('response.body ${response.body}');
    Map decodedData = jsonDecode(response.body);

    Astrology astrology = Astrology.fromAPI(data: decodedData);

    return astrology;
  }
}
