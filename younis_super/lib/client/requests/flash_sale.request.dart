import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/client/models/api_response.dart';
import 'package:fuodz/client/models/flash_sale.dart';
import 'package:fuodz/client/models/product.dart';
import 'package:fuodz/services/http.service.dart';

class FlashSaleRequest extends HttpService {
  Future<List<FlashSale>> getFlashSales({
    Map<String, dynamic>? queryParams,
  }) async {
    Map<String, dynamic> params = {
      ...(queryParams != null ? queryParams : {}),
    };

    final apiResult = await get(
      Api.flashSales,
      queryParameters: params,
    );

    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      return (Safe.list(apiResponse.body))
          .map((jsonObject) => FlashSale.fromJson(jsonObject))
          .toList();
    }

    throw apiResponse.message!;
  }

  //
  Future<List<Product>> getProdcuts({
    Map<String, dynamic>? queryParams,
    int page = 1,
  }) async {
    Map<String, dynamic> params = {
      ...(queryParams != null ? queryParams : {}),
      "page": "$page",
    };

    final apiResult = await get(
      Api.flashSales,
      queryParameters: params,
    );

    final apiResponse = ApiResponse.fromResponse(apiResult);
    if (apiResponse.allGood) {
      final List rows = apiResponse.body is List ? apiResponse.body : apiResponse.data;
      final List<Product> products = [];
      for (final row in rows) {
        if (row is! Map) continue;
        // The server sends whole sales with their items inside, or the items by themselves.
        if (row["items"] is List) {
          final wanted = params["flash_sale_id"];
          // A whole sale comes in one go, so there is no second page.
          if (page > 1 || (wanted != null && "${row["id"]}" != "$wanted")) continue;
          for (final item in row["items"]) {
            final product = item is Map ? (item["item"] ?? item["product"]) : null;
            if (product is Map<String, dynamic>) products.add(Product.fromJson(product));
          }
        } else {
          final product = row["item"] ?? row["product"];
          if (product is Map<String, dynamic>) products.add(Product.fromJson(product));
        }
      }
      return products;
    }

    throw apiResponse.message!;
  }
}
