import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';

class ProductCard extends StatelessWidget {
  final String imageDirName;
  final String title;
  final String description; 
  final int price;
  
  ProductCard({
    required this.imageDirName, 
    required this.title, 
    required this.description, 
    required this.price
  });

  @override
  Widget build(BuildContext context) {

    return CutCard(
      painter: SquareCard(),
      child: Column(
        children: [
          Container(
            // height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18.0), 
                topRight: Radius.circular(18.0)
              ),
              image: DecorationImage(
                image: AssetImage(imageDirName),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.all(19),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(18.0), 
                bottomRight: Radius.circular(18.0)
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget> [
                Text(
                  title, 
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold,),
                ),
                SizedBox(height: 11),
                Text(
                  description, 
                  style: TextStyle(fontSize: 12, color: Color(0xFF707070),),
                ),
                SizedBox(height: 15),
                Row(
                  children: <Widget> [
                    Text(
                      "\$$price", 
                      style: TextStyle(fontSize: 22,),
                    ),
                    Spacer(),
                    Icon(Icons.shopping_basket, color: Color(0xFF707070),),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}