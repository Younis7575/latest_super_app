

import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/Interior_Design/data/interior_api.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Interior_Design/components/interior_picture.dart';
import 'package:fuodz/Interior_Design/screens/widget/category_detail.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';

class ProductItem {
  final String name;
  final String imageUrl;

  ProductItem({required this.name, required this.imageUrl});
}

class SubCategoryItem {
  final String name;
  final List<ProductItem> products;

  SubCategoryItem({required this.name, required this.products});
}

class CategoryItem {
  final String name;
  final String imageUrl;
  final String description;
  final String specifications;
  final List<SubCategoryItem> subcategories;

  CategoryItem({
    required this.name,
    required this.imageUrl,
    required this.description,
    required this.specifications,
    required this.subcategories,
  });
}

class InteriorCategoryScreen extends StatelessWidget {
  final List<CategoryItem> builtIn = [
    CategoryItem(
      name: 'Dining & Kitchen',
      imageUrl:
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTLfZotCAH8_UBqDjy5ZT9EY3gjKIUdh3CmTA&s',
      description:
          'Stylish and functional spaces for dining and culinary experiences.',
      specifications: '''
      - Modular dining table with seating for 4-6
      - Stylish cabinets and open shelving
      - Wall-mounted microwave and oven
      - Granite countertop with backsplash
      - Pendant lighting over the dining area
      ''',
      subcategories: [
        SubCategoryItem(
          name: 'Dining Tables',
          products: [
            ProductItem(
                name: 'Wooden Table',
                imageUrl: 'assets/images/interior_wooden_table.png'),
            ProductItem(
                name: 'Glass Table',
                imageUrl: 'assets/images/interior_glass_table.png'),
          ],
        ),
        SubCategoryItem(
          name: 'Kitchen Cabinets',
          products: [
            ProductItem(
                name: 'White Cabinet',
                imageUrl: 'assets/images/interior_white_cabinet.png'),
            ProductItem(
                name: 'Dark Wood Cabinet',
                imageUrl: 'assets/images/interior_dark_wood_cabinet.png'),
          ],
        ),
      ],
    ),
    CategoryItem(
      name: 'Storage & Modular',
      imageUrl:
          'https://img-va.myshopline.com/image/store/1714728525071/7fb053b497384a019d1206999d3ed966.jpg?w=1024&h=571',
      description:
          'Smart storage solutions to maximize space and reduce clutter.',
      specifications: '''
- Walk-in wardrobe with sliding doors
- Modular shelving for versatile storage
- Drawers with organizers for small items
- Hidden storage compartments
- Stackable boxes and bins
      ''',
      subcategories: [
        SubCategoryItem(
          name: 'Dining Tables',
          products: [
            ProductItem(
                name: 'Wooden Table',
                imageUrl: 'assets/images/interior_wooden_table.png'),
            ProductItem(
                name: 'Glass Table',
                imageUrl: 'assets/images/interior_glass_table.png'),
          ],
        ),
        SubCategoryItem(
          name: 'Kitchen Cabinets',
          products: [
            ProductItem(
                name: 'White Cabinet',
                imageUrl: 'assets/images/interior_white_cabinet.png'),
            ProductItem(
                name: 'Dark Wood Cabinet',
                imageUrl: 'assets/images/interior_dark_wood_cabinet.png'),
          ],
        ),
      ],
    ),
    CategoryItem(
      name: 'Bedroom',
      imageUrl:
          'https://www.decoraid.com/wp-content/uploads/2021/04/modern-spacious-light-bedroom-scaled.jpg',
      description: 'A peaceful retreat designed for relaxation and rest.',
      specifications: '''
- Queen or king-size bed with headboard
- Nightstands with drawers
- Wardrobe with mirrored doors
- Ceiling fan and bedside lamps
- Wall-mounted bookshelf
      ''',
      subcategories: [
        SubCategoryItem(
          name: 'Dining Tables',
          products: [
            ProductItem(
                name: 'Wooden Table',
                imageUrl: 'assets/images/interior_wooden_table.png'),
            ProductItem(
                name: 'Glass Table',
                imageUrl: 'assets/images/interior_glass_table.png'),
          ],
        ),
        SubCategoryItem(
          name: 'Kitchen Cabinets',
          products: [
            ProductItem(
                name: 'White Cabinet',
                imageUrl: 'assets/images/interior_white_cabinet.png'),
            ProductItem(
                name: 'Dark Wood Cabinet',
                imageUrl: 'assets/images/interior_dark_wood_cabinet.png'),
          ],
        ),
      ],
    ),
    CategoryItem(
      name: 'Home Office',
      imageUrl:
          'assets/images/interior_room.png',
      description: 'An efficient workspace for productivity and focus.',
      specifications: '''
- Ergonomic desk and adjustable chair
- Built-in bookshelves for storage
- Computer monitor stand
- Cable management system
- Task lighting with adjustable arms
      ''',
      subcategories: [
        SubCategoryItem(
          name: 'Dining Tables',
          products: [
            ProductItem(
                name: 'Wooden Table',
                imageUrl: 'assets/images/interior_wooden_table.png'),
            ProductItem(
                name: 'Glass Table',
                imageUrl: 'assets/images/interior_glass_table.png'),
          ],
        ),
        SubCategoryItem(
          name: 'Kitchen Cabinets',
          products: [
            ProductItem(
                name: 'White Cabinet',
                imageUrl: 'assets/images/interior_white_cabinet.png'),
            ProductItem(
                name: 'Dark Wood Cabinet',
                imageUrl: 'assets/images/interior_dark_wood_cabinet.png'),
          ],
        ),
      ],
    ),
    CategoryItem(
      name: 'Outdoor',
      imageUrl:
          'https://media.koelnmesse.io/imm2021/redaktionell/imm/img/online_magazin/wohtrend_innen_aussen_/indoor_outdoor_adobestock_slavun_m24_full_m36_1025.jpg',
      description: 'A refreshing space to relax and enjoy nature.',
      specifications: '''
- Weather-resistant lounge chairs
- Outdoor dining set for family gatherings
- Potted plants and garden decor
- Umbrella or pergola for shade
- BBQ grill station
      ''',
      subcategories: [
        SubCategoryItem(
          name: 'Dining Tables',
          products: [
            ProductItem(
                name: 'Wooden Table',
                imageUrl: 'assets/images/interior_wooden_table.png'),
            ProductItem(
                name: 'Glass Table',
                imageUrl: 'assets/images/interior_glass_table.png'),
          ],
        ),
        SubCategoryItem(
          name: 'Kitchen Cabinets',
          products: [
            ProductItem(
                name: 'White Cabinet',
                imageUrl: 'assets/images/interior_white_cabinet.png'),
            ProductItem(
                name: 'Dark Wood Cabinet',
                imageUrl: 'assets/images/interior_dark_wood_cabinet.png'),
          ],
        ),
      ],
    ),
    CategoryItem(
      name: 'Dining & Kitchen',
      imageUrl:
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTLfZotCAH8_UBqDjy5ZT9EY3gjKIUdh3CmTA&s',
      description:
          'Stylish and functional spaces for dining and culinary experiences.',
      specifications: '''
      - Modular dining table with seating for 4-6
      - Stylish cabinets and open shelving
      - Wall-mounted microwave and oven
      - Granite countertop with backsplash
      - Pendant lighting over the dining area
      ''',
      subcategories: [
        SubCategoryItem(
          name: 'Dining Tables',
          products: [
            ProductItem(
                name: 'Wooden Table',
                imageUrl: 'assets/images/interior_wooden_table.png'),
            ProductItem(
                name: 'Glass Table',
                imageUrl: 'assets/images/interior_glass_table.png'),
          ],
        ),
        SubCategoryItem(
          name: 'Kitchen Cabinets',
          products: [
            ProductItem(
                name: 'White Cabinet',
                imageUrl: 'assets/images/interior_white_cabinet.png'),
            ProductItem(
                name: 'Dark Wood Cabinet',
                imageUrl: 'assets/images/interior_dark_wood_cabinet.png'),
          ],
        ),
      ],
    ),
    CategoryItem(
      name: 'Dining & Kitchen',
      imageUrl:
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTLfZotCAH8_UBqDjy5ZT9EY3gjKIUdh3CmTA&s',
      description:
          'Stylish and functional spaces for dining and culinary experiences.',
      specifications: '''
      - Modular dining table with seating for 4-6
      - Stylish cabinets and open shelving
      - Wall-mounted microwave and oven
      - Granite countertop with backsplash
      - Pendant lighting over the dining area
      ''',
      subcategories: [
        SubCategoryItem(
          name: 'Dining Tables',
          products: [
            ProductItem(
                name: 'Wooden Table',
                imageUrl: 'assets/images/interior_wooden_table.png'),
            ProductItem(
                name: 'Glass Table',
                imageUrl: 'assets/images/interior_glass_table.png'),
          ],
        ),
        SubCategoryItem(
          name: 'Kitchen Cabinets',
          products: [
            ProductItem(
                name: 'White Cabinet',
                imageUrl: 'assets/images/interior_white_cabinet.png'),
            ProductItem(
                name: 'Dark Wood Cabinet',
                imageUrl: 'assets/images/interior_dark_wood_cabinet.png'),
          ],
        ),
      ],
    ),
    CategoryItem(
      name: 'Outdoor',
      imageUrl:
          'https://media.koelnmesse.io/imm2021/redaktionell/imm/img/online_magazin/wohtrend_innen_aussen_/indoor_outdoor_adobestock_slavun_m24_full_m36_1025.jpg',
      description: 'A refreshing space to relax and enjoy nature.',
      specifications: '''
- Weather-resistant lounge chairs
- Outdoor dining set for family gatherings
- Potted plants and garden decor
- Umbrella or pergola for shade
- BBQ grill station
      ''',
      subcategories: [
        SubCategoryItem(
          name: 'Dining Tables',
          products: [
            ProductItem(
                name: 'Wooden Table',
                imageUrl: 'assets/images/interior_wooden_table.png'),
            ProductItem(
                name: 'Glass Table',
                imageUrl: 'assets/images/interior_glass_table.png'),
          ],
        ),
        SubCategoryItem(
          name: 'Kitchen Cabinets',
          products: [
            ProductItem(
                name: 'White Cabinet',
                imageUrl: 'assets/images/interior_white_cabinet.png'),
            ProductItem(
                name: 'Dark Wood Cabinet',
                imageUrl: 'assets/images/interior_dark_wood_cabinet.png'),
          ],
        ),
      ],
    ),
    CategoryItem(
      name: 'Entryway/Foyer',
      imageUrl:
          'assets/images/interior_room.png',
      description: 'An inviting space to welcome guests and store essentials.',
      specifications: '''
- Console table or shoe cabinet
- Wall hooks for coats and bags
- Mirror and decorative wall art
- Umbrella stand and doormat
- Small bench or seating area
      ''',
      subcategories: [
        SubCategoryItem(
          name: 'Dining Tables',
          products: [
            ProductItem(
                name: 'Wooden Table',
                imageUrl: 'assets/images/interior_wooden_table.png'),
            ProductItem(
                name: 'Glass Table',
                imageUrl: 'assets/images/interior_glass_table.png'),
          ],
        ),
        SubCategoryItem(
          name: 'Kitchen Cabinets',
          products: [
            ProductItem(
                name: 'White Cabinet',
                imageUrl: 'assets/images/interior_white_cabinet.png'),
            ProductItem(
                name: 'Dark Wood Cabinet',
                imageUrl: 'assets/images/interior_dark_wood_cabinet.png'),
          ],
        ),
      ],
    ),
    CategoryItem(
      name: 'Kids\' Room/Nursery',
      imageUrl:
          'https://media.architecturaldigest.com/photos/57588ab25dbcbad573b19d73/master/pass/Simonpietri-nursery-geometric_01.jpg',
      description:
          'A playful and safe environment for kids to grow and explore.',
      specifications: '''
- Bed with protective rails
- Toy storage and shelves
- Study table and chair
- Bright and cheerful decor
- Soft rugs and wall decals
      ''',
      subcategories: [
        SubCategoryItem(
          name: 'Dining Tables',
          products: [
            ProductItem(
                name: 'Wooden Table',
                imageUrl: 'assets/images/interior_wooden_table.png'),
            ProductItem(
                name: 'Glass Table',
                imageUrl: 'assets/images/interior_glass_table.png'),
          ],
        ),
        SubCategoryItem(
          name: 'Kitchen Cabinets',
          products: [
            ProductItem(
                name: 'White Cabinet',
                imageUrl: 'assets/images/interior_white_cabinet.png'),
            ProductItem(
                name: 'Dark Wood Cabinet',
                imageUrl: 'assets/images/interior_dark_wood_cabinet.png'),
          ],
        ),
      ],
    ),
    CategoryItem(
      name: 'Bathroom',
      imageUrl:
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSjafYlAVvxMAbfK5WFxu7_Dbvl6o_D8gGrIA&s',
      description: 'A private space for personal care and relaxation.',
      specifications: '''
- Shower and bathtub
- Vanity with sink and mirror
- Towel racks and storage shelves
- Wall-mounted cabinet for toiletries
- Stylish lighting and ventilation fan
      ''',
      subcategories: [
        SubCategoryItem(
          name: 'Dining Tables',
          products: [
            ProductItem(
                name: 'Wooden Table',
                imageUrl: 'assets/images/interior_wooden_table.png'),
            ProductItem(
                name: 'Glass Table',
                imageUrl: 'assets/images/interior_glass_table.png'),
          ],
        ),
        SubCategoryItem(
          name: 'Kitchen Cabinets',
          products: [
            ProductItem(
                name: 'White Cabinet',
                imageUrl: 'assets/images/interior_white_cabinet.png'),
            ProductItem(
                name: 'Dark Wood Cabinet',
                imageUrl: 'assets/images/interior_dark_wood_cabinet.png'),
          ],
        ),
      ],
    ),
    CategoryItem(
      name: 'Home Gym',
      imageUrl:
          'https://www.jlambertcustomhomes.com/wp-content/uploads/2024/03/work-out.jpeg',
      description: 'A dedicated space for fitness and wellness at home.',
      specifications: '''
- Exercise mat and free weights
- Treadmill or stationary bike
- Resistance bands and dumbbells
- Wall mirrors and storage racks
- Ventilation and fan for airflow
      ''',
      subcategories: [
        SubCategoryItem(
          name: 'Dining Tables',
          products: [
            ProductItem(
                name: 'Wooden Table',
                imageUrl: 'assets/images/interior_wooden_table.png'),
            ProductItem(
                name: 'Glass Table',
                imageUrl: 'assets/images/interior_glass_table.png'),
          ],
        ),
        SubCategoryItem(
          name: 'Kitchen Cabinets',
          products: [
            ProductItem(
                name: 'White Cabinet',
                imageUrl: 'assets/images/interior_white_cabinet.png'),
            ProductItem(
                name: 'Dark Wood Cabinet',
                imageUrl: 'assets/images/interior_dark_wood_cabinet.png'),
          ],
        ),
      ],
    ),
  ];

  List<CategoryItem> _fromServer(List<Map<String, dynamic>> rooms) => [
        for (final r in rooms)
          CategoryItem(
            name: r['name'],
            imageUrl: r['image'],
            description: r['description'],
            specifications: r['specifications'],
            subcategories: [
              for (final s in r['sections'])
                SubCategoryItem(name: s['name'], products: [
                  for (final p in s['items']) ProductItem(name: p['name'], imageUrl: p['image']),
                ]),
            ],
          ),
      ];

  @override
  Widget build(BuildContext context) => Obx(() {
        final rooms = InteriorApi.list('rooms');
        return _page(context, rooms != null ? _fromServer(rooms) : builtIn);
      });

  Widget _page(BuildContext context, List<CategoryItem> categories) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Categories',
          style: TextStyle(fontSize: 24, color: PaintColor.textColor),
        ),
        backgroundColor: PaintColor.appBarColor,
        elevation: 0,
      ),
      body: ListView.builder(
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      CategoryDetailScreen(category: category),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CutCard(
                painter: RectangleCard(),
                child: Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    alignment: Alignment.bottomLeft,
                    children: [
                      InteriorPicture(
                        category.imageUrl,
                        width: double.infinity,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
                      Container(
                        color: Colors.black54,
                        padding: EdgeInsets.all(8),
                        child: Text(
                          category.name,
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class CategoryDetailScreen extends StatelessWidget {
  final CategoryItem category;

  CategoryDetailScreen({required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        title: Text(
          category.name,
          style: TextStyle(color: PaintColor.textColor),
        ),
        backgroundColor: PaintColor.appBarColor,
      ),
      body: ListView.builder(
        itemCount: category.subcategories.length,
        itemBuilder: (context, index) {
          final subCategory = category.subcategories[index];
          return ExpansionTile(
            title: Text(
              subCategory.name,
              style: TextStyle(color: PaintColor.textColor),
            ),
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.8,
                ),
                itemCount: subCategory.products.length,
                itemBuilder: (context, productIndex) {
                  final product = subCategory.products[productIndex];
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CutCard(
                      painter: SquareCard(),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Card(
                          color: PaintColor.tranColor,
                          elevation: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: InteriorPicture(
                                  product.imageUrl,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  product.name,
                                  style: TextStyle(fontSize: 14),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
