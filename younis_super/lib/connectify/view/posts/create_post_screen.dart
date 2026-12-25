import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fuodz/connectify/controllers/get_social_post_controller.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart'; 

class CreatePostScreen extends StatelessWidget {
  final GetSocialPostController controller = Get.put(GetSocialPostController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
      backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Create Post',
          style: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color),
        ),
      ),
      body:
          // Obx(
          //   () =>
                ModalProgressHUD(
              inAsyncCall: controller.isLoading,
              child: Center(
                child: Column(
                  // mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: CustomPaint(
                        painter: CustomSuperForm(),
                        child: TextField(
                          controller: controller.titleController,
                          decoration: InputDecoration(
                            hintStyle:   TextStyle(color:Theme.of(context).textTheme. bodySmall!.color),
                              hintText: 'Title',
                              border: InputBorder.none
                                  ),
                        ),
                      ),
                    ), 
                    Obx(() {
                      return GestureDetector(
                        onTap: () {
                          controller.getImage();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: CutCard(
                            painter: CustomLawyerCard(),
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
                        ),
                      );
                    }),
                    SizedBox(height: 20),
                     Container(
                      width: 300,
                       child: SuperButton(
                        title: 'Save',
                        
                        onPressed: () {
                              String title = controller.titleController.text;
                              File? image = controller.image;
                       
                              if (image != null) {
                                controller.storePost(title, image.path).then((_) {
                                  Get.back();
                                });
                              } else {
                                Get.snackbar('Error', 'Please select image', colorText: Colors.white, backgroundColor: Colors.black87);
                              }
                            },
                        ),
                     ),

                  ],
                ),
              ),
            ),
          // ),

    );
  }
}


