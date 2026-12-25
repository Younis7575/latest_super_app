import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Interior_Design/components/interior_picture.dart';
import 'package:fuodz/Interior_Design/screens/widget/interior_category_items.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InteriorPicture(category.imageUrl),
            SizedBox(height: 16),
            Text(
              'Description',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(category.description),
            SizedBox(height: 16),
            Text(
              'Specifications',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(category.specifications),
          ],
        ),
      ),
    );
  }
}