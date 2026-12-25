import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Interior_Design/components/interior_picture.dart';
import 'package:fuodz/Interior_Design/controller/interior_design_controller.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';

class InteriorDesignSample extends StatelessWidget {
  final controller = Get.put(InteriorDesignController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text('Interior Design Categories',style: TextStyle(color: PaintColor.textColor),),
      ),
      body: Obx(() {
        return ListView.builder(
          itemCount: controller.categories.length,
          itemBuilder: (context, index) {
            final category = controller.categories[index];
            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: CutCard(
                painter: RectangleCard(),
                child: Card(
                  color: PaintColor.tranColor,
                  elevation: 5, 
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          category.categoryName,
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ),
                      SizedBox(
                        height: 150,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: category.subCategories.length,
                          itemBuilder: (context, subIndex) {
                            final subCategory = category.subCategories[subIndex];
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: CutCard(
                                painter: SquareCard(),
                                child: Column(
                                  children: [
                                    InteriorPicture(
                                      subCategory.imageUrl,
                                      width: 100,
                                      height: 100,
                                      fit: BoxFit.cover,
                                    ),
                                    SizedBox(height: 5),
                                    Text(subCategory.name,style: TextStyle(color: PaintColor.textColor),),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
