import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/driver/models/product.dart';

class Category {
  int id;
  String name;
  String imageUrl;
  List<Product> products;
  List<Category>? subcategories;

  Category({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.products = const [],
    this.subcategories = const [],
  });

  factory Category.fromJson(dynamic jsonObject) {
    final category = Category(
      id: Safe.integer(jsonObject["id"]),
      name: Safe.str(jsonObject["name"]),
      imageUrl: Safe.str(jsonObject["photo"]),
      products: jsonObject["products"] == null
          ? []
          : List<Product>.from(
              jsonObject["products"].map(
                (x) => Product.fromJson(Safe.map(x)),
              ),
            ),
      subcategories: jsonObject["sub_categories"] == null
          ? []
          : List<Category>.from(
              jsonObject["sub_categories"].map(
                (x) => Category.fromJson(Safe.map(x)),
              ),
            ),
    );
    return category;
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "photo": imageUrl,
        "products": List<dynamic>.from(products.map((x) => x.toJson())),
        "subcategories": List<dynamic>.from(products.map((x) => x.toJson())),
      };
}
