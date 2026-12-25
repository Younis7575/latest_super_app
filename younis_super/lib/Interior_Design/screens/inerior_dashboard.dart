import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/Interior_Design/data/interior_api.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Interior_Design/components/interior_picture.dart';
import 'package:fuodz/Interior_Design/model/shop_model.dart';
import 'package:fuodz/Interior_Design/screens/shop_detail.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';

class InteriorDashboardScreen extends StatefulWidget {
  @override
  State<InteriorDashboardScreen> createState() =>
      _InteriorDashboardScreenState();
}

class _InteriorDashboardScreenState extends State<InteriorDashboardScreen> {
  @override
  Widget build(BuildContext context) => Obx(() => _page(context, InteriorApi.list('shops'), InteriorApi.list('products')));

  Widget _page(BuildContext context, List<Map<String, dynamic>>? serverShops, List<Map<String, dynamic>>? products) {
    return Scaffold(
      appBar: AppBar(
         automaticallyImplyLeading: false,
        backgroundColor: PaintColor.appBarColor,
        title: Text("Dashboard",style: TextStyle(color: PaintColor.textColor),),
      ),
      backgroundColor: PaintColor.bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [  
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Shops",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: Text("View All",
                          style: TextStyle(color: Colors.yellow)),
                    ),
                  ],
                ),
                _buildBannerSection(serverShops),
                SizedBox(height: 20),
                _buildSection("Best Seller", products != null ? [
                  for (final p in products) _buildProductCard(p['name'], p['image'], p['price'], p['description']),
                ] : [
                  _buildProductCard(
                      "Vegan Leather Chair",
                      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSNApLrx3-RQPQj1smEFbVLKDnVd3_Q8u_5kQ&s",
                      "\$79.99",
                      "This vegan leather chair is crafted with eco-friendly materials for a comfortable and stylish seating experience."),
                  _buildProductCard(
                      "Borrego Small Round Table",
                      "assets/images/interior_round_table.png",
                      "\$59.99",
                      "A small and versatile round table that’s perfect for any room, made with sustainable wood."),
                  _buildProductCard(
                      "Velvet Sofa",
                      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRZIkB7MIzvdgs-qi96pmZiuaRIC9F9WlR3Og&s",
                      "\$399.99",
                      "Luxurious velvet sofa in a chic design, perfect for elevating any living room."),
                  _buildProductCard(
                      "Modern Desk Lamp",
                      "https://m.media-amazon.com/images/I/71Jh2BN+QPL.jpg",
                      "\$29.99",
                      "A sleek and modern desk lamp with adjustable brightness, ideal for any workspace."),
                  _buildProductCard(
                      "Glass Coffee Table",
                      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRmJ6qwLd7p4blcb5uFwYAM8KXL_ZMbr2byEQ&s",
                      "\$149.99",
                      "Elegant glass coffee table with a minimalist frame, perfect for a modern living room."),
                  _buildProductCard(
                      "Scandinavian Shelf",
                      "https://i.etsystatic.com/15145452/r/il/aa48c8/1458065277/il_570xN.1458065277_rhov.jpg",
                      "\$89.99",
                      "Stylish wooden shelf inspired by Scandinavian design, perfect for displaying decor items."),
                  _buildProductCard(
                      "Rattan Armchair",
                      "https://mojoboutique.com/cdn/shop/articles/are_rattan_chairs_comfortable_8bc20f8d-ebee-4423-8541-2cd78ea69dcc_600x.jpg?v=1708322246",
                      "\$109.99",
                      "A comfortable armchair made from natural rattan, adding a boho vibe to your space."),
                  _buildProductCard(
                      "Marble Side Table",
                      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSBfJBenTWYzqNC6zydoziNsxFw2R_KrYMNaQ&s",
                      "\$119.99",
                      "A sleek marble side table that combines elegance with practicality."),
                ]),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

 

 

  Widget _buildBannerSection(List<Map<String, dynamic>>? serverShops) {
    List<Shop> shops = serverShops != null ? [
      for (final s in serverShops) Shop(name: s['name'], description: s['description'], imageUrl: s['image']),
    ] : [
      Shop(
        name: "Elegant Interiors",
        description: "Discover furniture that matches your lifestyle.",
        imageUrl:
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSDM-C2UKA-4VzMGlEsE_38NJnZ6olN1FjajA&s",
      ),
      Shop(
        name: "Dream Creations",
        description: "Bringing your imagination to life with custom designs.",
        imageUrl:
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTsgtaX0S7M-8gqqlTVGLP3ptVlFrrnFlE6Ig&s",
      ),
      Shop(
        name: "Modern Living",
        description: "Explore our exclusive modern furniture collection.",
        imageUrl:
            "assets/images/interior_room.png",
      ),
      Shop(
        name: "Outdoor Oasis",
        description: "Perfect furniture for your outdoor spaces.",
        imageUrl:
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQqquzt4E1BwSa4_yk9JFlfrGQFkNzTGAmFPvs-umAZ14KAhyUrWWUXGUxh_sdxdfaBQlc&usqp=CAU",
      ),
      Shop(
        name: "Artisan Finds",
        description: "Handcrafted furniture for unique tastes.",
        imageUrl:
            "https://static.wixstatic.com/media/3d7255_c13c6ee5b5da4d50b4bff9825bda6f5a~mv2.png/v1/fill/w_360,h_360,al_c,q_85,usm_0.66_1.00_0.01,enc_auto/3d7255_c13c6ee5b5da4d50b4bff9825bda6f5a~mv2.png",
      ),
      Shop(
        name: "Urban Spaces",
        description: "Furniture designed for city life.",
        imageUrl:
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRAuC_J8yyRPgMm-v4uvb4Hop-t5NrnM2IVKw&s",
      ),
      Shop(
        name: "Eco Home",
        description: "Sustainable furniture solutions.",
        imageUrl:
            "https://ecohomes.store/cdn/shop/files/eco-social_1200x1200.jpg?v=1640292911",
      ),
      Shop(
        name: "Luxury Living",
        description: "Exclusive luxury furniture.",
        imageUrl:
            "https://luxurylivinggroup.com/cdn/shop/files/luxury-living-store-paris-facciata_36709de5-3b4d-46cf-8763-f0e82e9ad253.jpg?v=1709204926&width=1500",
      ),
      Shop(
        name: "Cozy Corners",
        description: "Furniture that brings comfort to every room.",
        imageUrl:
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSISPmXxru1lfNWRni2SFWw5yM2F1ayVgMY6qHebuX6cxPsbtzDF9Jvfn7vPstZICHe-Tw&usqp=CAU",
      ),
      Shop(
        name: "Vintage Vibes",
        description: "Classic and vintage-inspired furniture.",
        imageUrl:
            "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR7WR48SwCWGco8NZNQUJeOqo3sjwxrGQ1NXQ&s",
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: shops.map((shop) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ShopDetailScreen(shop: shop),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: _buildBannerCard(shop),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBannerCard(Shop shop) {
    return CutCard(
      painter: HomeCard(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: 200,
          child: Stack(
            children: [
              Container(
                height: 150,
                width: 200,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black87],
                      stops: [0.4, 0.85]),
                ),
                child: InteriorPicture(shop.imageUrl, fit: BoxFit.cover),
              ),
              Positioned(
                bottom: 10,
                left: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.name,
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 5),
                    Container(
                      width: 70,
                      height: 25,
                      child: SuperButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ShopDetailScreen(shop: shop),
                            ),
                          );
                        },
                        title: "Check",
                      ),
                    ), 
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget _buildBannerSection() {
  //   return Row(
  //     children: [
  //       _buildBannerCard("The furniture that defines you",
  //           "https://images.unsplash.com/photo-1513201099705-a9746e1e201f?q=80&w=1974&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D"),
  //       SizedBox(width: 10),
  //       _buildBannerCard("Your imagination, our creation",
  //           "https://images.unsplash.com/photo-1513201099705-a9746e1e201f?q=80&w=1974&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D"),
  //     ],
  //   );
  // }

  // Widget _buildBannerCard(String title, String imageUrl) {
  //   return Expanded(
  //     child: Stack(
  //       children: [
  //         Container(
  //           height: 150,
  //           decoration: BoxDecoration(
  //             borderRadius: BorderRadius.circular(10),
  //             image: DecorationImage(
  //               image: NetworkImage(imageUrl),
  //               fit: BoxFit.cover,
  //             ),
  //           ),
  //         ),
  //         Positioned(
  //           bottom: 10,
  //           left: 10,
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 title,
  //                 style: TextStyle(
  //                     color: Colors.white, fontWeight: FontWeight.bold),
  //               ),
  //               SizedBox(height: 5),
  //               ElevatedButton(
  //                 onPressed: () {},
  //                 child: Text("Check it Out"),
  //                 style: ElevatedButton.styleFrom(
  //                   primary: Colors.yellow[700],
  //                   shape: RoundedRectangleBorder(
  //                     borderRadius: BorderRadius.circular(8),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {},
              child: Text("View All", style: TextStyle(color: Colors.yellow)),
            ),
          ],
        ),
        SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: items,
        ),
      ],
    );
  }

  Widget _buildProductCard(
      String title, String imageUrl, String price, String description) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(
              title: title,
              imageUrl: imageUrl,
              price: price,
              description: description,
            ),
          ),
        );
      },
      child: CutCard(
        painter: SquareCard(),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.zero,
                    child: InteriorPicture(
                      imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 65,
                    ),
                  ),
                  Positioned(
                    top: 5,
                    right: 5,
                    child: Icon(Icons.favorite_border, color: Colors.white),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: Colors.white)),
                    // Text(price, style: TextStyle(color: Colors.yellow)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// New screen for product details
class ProductDetailScreen extends StatelessWidget {
  final String title;
  final String imageUrl;
  final String price;
  final String description;

  const ProductDetailScreen({
    Key? key,
    required this.title,
    required this.imageUrl,
    required this.price,
    required this.description,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: InteriorPicture(imageUrl, height: 200),
            ),
            SizedBox(height: 20),
            Text(title, style: TextStyle(color: Colors.white, fontSize: 24)),
            SizedBox(height: 10),
            Text(price, style: TextStyle(color: Colors.yellow, fontSize: 20)),
            SizedBox(height: 10),
            Text(description,
                style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
