import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Interior_Design/components/big_home_card.dart';
import 'package:fuodz/Interior_Design/components/category_tabs.dart';
import 'package:fuodz/Interior_Design/components/recommendation_card.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

  

class InteriorHomeScreen extends StatefulWidget {
  const InteriorHomeScreen(this.vendorType, {Key? key}) : super(key: key);
  final VendorType vendorType;

  @override
  State<InteriorHomeScreen> createState() => _InteriorHomeScreenState();
}

class _InteriorHomeScreenState extends State<InteriorHomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        title: Text("Inetrior Design",style: TextStyle(color: PaintColor.textColor),),
        backgroundColor: PaintColor.appBarColor,
        elevation: 0,
        // actions: [
        //   IconButton(
        //     icon: Icon(Icons.shopping_basket),
        //     onPressed: (){},
        //   ), 
        //   IconButton(
        //     icon: Icon(Icons.menu),
        //     onPressed: (){},
        //   )
        // ],
      ),
      body: mainBody(context),
    );
  }
}

Widget mainBody(BuildContext context){
  List<String> _categories = ["Featured", "New", "Collections"];

  return SafeArea(
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 10),
          CategoryTabs(categories: _categories,),
          SizedBox(height: 36),
          BigHomeCard(imageDirName: 'interior/hand-picks-1.jpg'),
          SizedBox(height: 44),
          carouselHeader("Best sellers"),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                RecommendationCard(imageDirName: 'interior/best-seller-1.jpg'),
                RecommendationCard(imageDirName: 'interior/amos-chair.jpg'),
                RecommendationCard(imageDirName: 'interior/kew-chair.jpg'),
              ],
            ),
          ),
          carouselHeader("Hand-picks"),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                RecommendationCard(imageDirName: 'interior/hand-picks-1.jpg'),
                RecommendationCard(imageDirName: 'interior/hand-picks-2.jpg'),
                RecommendationCard(imageDirName: 'interior/stool.jpg'),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget carouselHeader(String title) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 21.0),
    child: Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 21,
          ),
        ),
        Spacer(),
        Text(
          "View all",
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFFE2CA90),
          ),
        ),
      ],
    ),
  );
}