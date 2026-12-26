import 'package:fuodz/utils/safe.dart';
import 'dart:async';
import 'dart:io';

import 'dart:ui' as ui;
import 'package:basic_utils/basic_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/models/vendor.dart';
import 'package:fuodz/vendor/models/vendor.dart' as vdModel;
import 'package:fuodz/services/http.service.dart';
import 'package:fuodz/services/location.service.dart';
import 'package:fuodz/vendor/pages/package_types/package_type_pricing.page.dart';
import 'package:fuodz/vendor/pages/product/products.page.dart';
import 'package:fuodz/vendor/pages/service/service.page.dart';
import 'package:geolocator/geolocator.dart';
import 'package:jiffy/jiffy.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class Utils {
  static bool get isArabic => translator.activeLocale.languageCode == "ar";

  static TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  static bool get currencyLeftSided {
    final uiConfig = AppStrings.uiConfig;
    if (uiConfig != null && uiConfig["currency"] != null) {
      final currencylOCATION = uiConfig["currency"]["location"] ?? 'left';
      return currencylOCATION.toLowerCase() == "left";
    } else {
      return true;
    }
  }

  static bool isDark(Color color) {
    return ColorUtils.calculateRelativeLuminance(
            color.red, color.green, color.blue) <
        0.5;
  }

  static bool isPrimaryColorDark([Color? mColor]) {
    final color = mColor ?? AppColor.primaryColor;
    return ColorUtils.calculateRelativeLuminance(
            color.red, color.green, color.blue) <
        0.5;
  }

  static Color textColorByTheme([bool reversed = false]) {
    if (reversed) {
      return !isPrimaryColorDark() ? Colors.white : Colors.black;
    }
    return isPrimaryColorDark() ? Colors.white : Colors.black;
  }

  static Color textColorByBrightness(BuildContext context,
      [bool reversed = false]) {
    if (reversed) {
      return !context.isDarkMode ? Colors.white : Colors.black;
    }
    return context.isDarkMode ? Colors.white : Colors.black;
  }

  static Color textColorByColor(Color color) {
    return isPrimaryColorDark(color) ? Colors.white : Colors.black;
  }

  static setJiffyLocale() async {
    String cLocale = translator.activeLocale.languageCode;
    List<String> supportedLocales = Jiffy.getAllAvailableLocales();
    if (supportedLocales.contains(cLocale)) {
      await Jiffy.locale(translator.activeLocale.languageCode);
    } else {
      await Jiffy.locale("en");
    }
  }

  static Future<File?> compressFile({
    required File file,
    String? targetPath,
    int quality = 40,
    CompressFormat format = CompressFormat.jpeg,
  }) async {
    if (targetPath == null) {
      targetPath =
          "${file.parent.path}/compressed_${file.path.split('/').last}";
    }

    if (kDebugMode) {
      print("file path ==> $targetPath");
    }

    FlutterImageCompress.validator.ignoreCheckExtName = true;
    final compressed = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      quality: quality,
      format: format,
    );
    final result = compressed == null ? null : File(compressed.path);
    if (kDebugMode) {
      print("unCompress file size ==> ${file.lengthSync()}");
      if (result != null) {
        print("Compress file size ==> ${result.lengthSync()}");
      } else {
        print("compress failed");
      }
    }

    return result;
  }

  static IconData vendorIconIndicator(vdModel.Vendor? vendor) {
    return ((vendor == null || (!vendor.isPackageType && !vendor.isServiceType))
        ? Icons.archive
        : vendor.isServiceType
            ? Icons.rss_feed
            : Icons.money);
  }

  static Widget vendorSectionPage(vdModel.Vendor? vendor) {
    return ((vendor == null || (!vendor.isPackageType && !vendor.isServiceType))
        ? ProductsPage()
        : vendor.isServiceType
            ? ServicePage()
            : PackagePricingPage());
  }

  //
  static String vendorTypeIndicator(vdModel.Vendor? vendor) {
    return ((vendor == null || (!vendor.isPackageType && !vendor.isServiceType))
        ? 'Products'
        : vendor.isServiceType
            ? "Services"
            : 'Pricing');
  }

  Future<Uint8List> getBytesFromCanvas(int width, int height, urlAsset) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);

    final ByteData datai = await rootBundle.load(urlAsset);
    var imaged = await loadImage(new Uint8List.view(datai.buffer));
    canvas.drawImageRect(
      imaged,
      Rect.fromLTRB(
          0.0, 0.0, imaged.width.toDouble(), imaged.height.toDouble()),
      Rect.fromLTRB(0.0, 0.0, width.toDouble(), height.toDouble()),
      new Paint(),
    );

    final img = await pictureRecorder.endRecording().toImage(width, height);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List() ?? Uint8List(0);
  }

  Future<ui.Image> loadImage(Uint8List img) async {
    final Completer<ui.Image> completer = new Completer();
    ui.decodeImageFromList(img, (ui.Image img) {
      return completer.complete(img);
    });
    return completer.future;
  }

  static bool isDefaultImg(String? url) {
    return url == null ||
        url.isEmpty ||
        url == "default.png" ||
        url == "default.jpg" ||
        url == "default.jpeg" ||
        url.contains("default.png");
  }

  //get vendor distance to current location
//   static double vendorDistance(Vendor vendor) {
//   if (vendor.latitude.isEmptyOrNull || vendor.longitude.isEmptyOrNull) {
//     return 0;
//   }
//
//   // If location service current location is not available
//   if (LocationService.currenctAddress == null) {
//     return 0;
//   }
//
//   // Clean the latitude and longitude values
//   double parseLatitude(String lat) {
//     return double.parse(lat.replaceAll(RegExp(r'[^\d.-]'), ''));
//   }
//
//   double parseLongitude(String lon) {
//     return double.parse(lon.replaceAll(RegExp(r'[^\d.-]'), ''));
//   }
//
//   // Get distance
//   double distance = Geolocator.distanceBetween(
//     LocationService.currenctAddress?.coordinates?.latitude ?? 0,
//     LocationService.currenctAddress?.coordinates?.longitude ?? 0,
//     parseLatitude(vendor.latitude),
//     parseLongitude(vendor.longitude),
//   );
//
//   // Convert distance to km
//   distance = distance / 1000;
//   return distance;
// }
  static double vendorDistance(Vendor vendor) {
    // Check if latitude or longitude is null or empty
    if (vendor.latitude.isEmptyOrNull || vendor.longitude.isEmptyOrNull) {
      return 0;
    }

    // Check if current location from LocationService is available
    if (LocationService.currenctAddress == null) {
      return 0;
    }

    // Helper function to clean and parse latitude
    double parseLatitude(String lat) {
      // Sanitize input
      String cleanedLat = lat.replaceAll(RegExp(r'[^\d.-]'), '');
      // Safely parse to avoid crashing on invalid data
      return double.tryParse(cleanedLat) ?? 0.0;
    }

    // Helper function to clean and parse longitude
    double parseLongitude(String lon) {
      // Sanitize input
      String cleanedLon = lon.replaceAll(RegExp(r'[^\d.-]'), '');
      // Safely parse to avoid crashing on invalid data
      return double.tryParse(cleanedLon) ?? 0.0;
    }

    // Calculate distance using Geolocator
    double distance = Geolocator.distanceBetween(
      LocationService.currenctAddress?.coordinates?.latitude ?? 0.0,
      LocationService.currenctAddress?.coordinates?.longitude ?? 0.0,
      parseLatitude(vendor.latitude),
      parseLongitude(vendor.longitude),
    );

    // Convert distance to kilometers
    return distance / 1000;
  }




  // static double vendorDistance(Vendor vendor) {
  //   if (vendor.latitude.isEmptyOrNull || vendor.longitude.isEmptyOrNull) {
  //     return 0;
  //   }
    

  //   //if location service current location is not available
  //   if (LocationService.currenctAddress == null) {
  //     return 0;
  //   }

  //   //get distance
  //   double distance = Geolocator.distanceBetween(
  //     LocationService.currenctAddress?.coordinates?.latitude ?? 0,
  //     LocationService.currenctAddress?.coordinates?.longitude ?? 0,
  //     double.parse(vendor.latitude),
  //     double.parse(vendor.longitude),
  //   );

  //   //convert distance to km
  //   distance = distance / 1000;
  //   return distance;
  // }




  //
  //get country code
  static Future<String> getCurrentCountryCode() async {
    String countryCode = "US";
    try {
      //make request to get country code
      final response = await HttpService().dio!.get(
            "http://ip-api.com/json/?fields=countryCode",
          );
      //get the country code
      countryCode = Safe.str(response.data["countryCode"]);
    } catch (e) {
      try {
        countryCode = AppStrings.countryCode
            .toUpperCase()
            .replaceAll("AUTO", "")
            .replaceAll("INTERNATIONAL", "")
            .split(",")[0];
      } catch (e) {
        countryCode = "us";
      }
    }

    return countryCode.toUpperCase();
  }
}
