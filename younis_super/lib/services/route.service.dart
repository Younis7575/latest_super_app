import 'package:flutter/foundation.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:fuodz/client/models/api_response.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/app_map_settings.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/services/http.service.dart';

/// The driving route between two places, from our own backend (OpenStreetMap).
/// With a Google Maps key in the admin panel it asks Google, as before.
class RouteService extends HttpService {
  Future<PolylineResult> between(PointLatLng from, PointLatLng to) async {
    if (AppMapSettings.useGoogleOnApp) {
      return PolylinePoints().getRouteBetweenCoordinates(
        AppStrings.googleMapApiKey,
        from,
        to,
      );
    }
    final result = PolylineResult();
    try {
      final response = ApiResponse.fromResponse(
        await get(Api.geocoderRoute, queryParameters: {
          "from_lat": from.latitude,
          "from_lng": from.longitude,
          "to_lat": to.latitude,
          "to_lng": to.longitude,
        }),
      );
      if (response.allGood) {
        result.points = response.data
            .map((p) => PointLatLng(
                (p[0] as num).toDouble(), (p[1] as num).toDouble()))
            .toList();
      } else {
        result.errorMessage = response.message;
      }
    } catch (error) {
      // The trip goes on without the line.
      debugPrint("route ==> $error");
      result.errorMessage = "$error";
    }
    return result;
  }
}
