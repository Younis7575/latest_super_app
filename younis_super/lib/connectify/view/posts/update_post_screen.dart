import 'package:flutter/material.dart';
import 'package:fuodz/connectify/controllers/get_social_post_controller.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class UpdatePostScreen extends StatelessWidget {
  final String title;
  final String? imageUrl;
  final String? id;

  UpdatePostScreen({required this.title, this.imageUrl, this.id});

  final GetSocialPostController controller = Get.put(GetSocialPostController());

  @override
  Widget build(BuildContext context) {
    controller.titleController.text = title;
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Update Post',
          style:
              TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
        ),
      ),
      body: Obx(
        () => ModalProgressHUD(
          inAsyncCall: controller.isLoading,
          child: Center(
              child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(15),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 30),
                    child: CustomOutline(
                      child: TextField(
                        onChanged: (text) {
                          controller.titleController.text = text;
                        },
                        decoration: InputDecoration(
                            hintText: 'Title',
                            hintStyle: TextStyle(
                                color: PaintColor.textColor
                            ),

                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                controller.image == null
                    ? (imageUrl != null
                        ? Image.network(imageUrl!, height: 200,width: 200,)
                        : Text(
                            'No image selected.',
                            style: TextStyle(
                                color: Theme.of(context)
                                    .textTheme
                                    .bodyMedium!
                                    .color),
                          ))
                    : Image.file(controller.image!, height: 200,width: 200,),
                SizedBox(height: 20),
                Container(
                  width: 300,
                  height: 50,
                  child: SuperButton(
                      title: 'Chose Image', 
                       onPressed: () => controller.getImage(),
                      ), 
                ),
                SizedBox(height: 20),
                Container(
                  width: 300,
                  height: 50,
                  child: SuperButton(
                      title: 'Update', 
                       onPressed: () async {
                      final title = controller.titleController.text;
                      final image = controller.image;
                      if (image != null) {
                        controller.updatePost(
                            int.parse(id!), title, image.path);
                      } else {
                        controller.updatePost(int.parse(id!), title, '');
                      } 
                      Get.back();
                    },
                      ), 
                ),
              ],
            ),
          )),
        ),
      ),
    );
  }
}
