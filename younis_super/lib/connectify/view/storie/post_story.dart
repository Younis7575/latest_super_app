import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fuodz/connectify/controllers/store_story_controller.dart'; 
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart'; 


class StoreStoryView extends StatelessWidget {
  final StoreStoryController controller = Get.put(StoreStoryController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text('Create Story Post',style: TextStyle(color: PaintColor.textColor,),),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Text field for title input
            CustomPaint(
              painter: CustomSuperForm(),
              child: TextField(
                controller: controller.titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  labelStyle: TextStyle(color: PaintColor.textColor),
                  border: InputBorder.none,
                ),
              ),
            ),
            SizedBox(height: 16),

            // Display the selected image or show a placeholder
            Obx(() {
              return GestureDetector(
                onTap: () {
                  controller.getImage();
                },
                child: CutCard(
                  painter: RectangleCard(),
                  child: Container(
                    height: 200,
                    // decoration: BoxDecoration(
                    //   border: Border.all(color: Colors.grey),
                    // ),
                    child: controller.image == null
                        ? Center(
                            child: Text(
                              'Select Image',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ) 
                        : Image.file(
                            File(controller.image!.path),
                            
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
              );
            }),
            SizedBox(height: 16),

            // Submit button
            SuperButton(
                      title: 'Upload', 
                       onPressed: () {
                if (controller.titleController.text.isNotEmpty &&
                    controller.image != null) {
                  controller.storeStoryData(
                    controller.titleController.text,
                    controller.image,
                  );
                } else {
                  Get.snackbar(
                    'Error',
                    'Please provide both title and image.',
                    snackPosition: SnackPosition.BOTTOM, colorText: Colors.white, backgroundColor: Colors.black87);
                }
              },
                      ),
          
       
          ],
        ),
      ),
    );
  }
}
