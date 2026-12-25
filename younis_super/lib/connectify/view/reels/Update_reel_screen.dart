import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fuodz/connectify/controllers/Update_reel_controller.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../constants/ui_data/custom_elevated_button.dart';
import '../../../constants/ui_data/custom_outline.dart';
import '../../../constants/ui_data/ui_color.dart';

class UpdateReelView extends StatefulWidget {
  final int storyId;
  final String? currentTitle;
  final String? currentImageUrl;

  UpdateReelView({
    required this.storyId,
    required this.currentTitle,
    required this.currentImageUrl,
  });

  @override
  _UpdateReelViewState createState() => _UpdateReelViewState();
}

class _UpdateReelViewState extends State<UpdateReelView> {
  final UpdateReelController controller = Get.put(UpdateReelController());
  final TextEditingController titleController = TextEditingController();
  File? _image;

  @override
  void initState() {
    super.initState();
    titleController.text = widget.currentTitle ?? '';
  }

  Future<void> _pickImage() async {
    final pickedFile =
    await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Update Reel',
          style: TextStyle(color: PaintColor.textColor),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Center(
              child: CustomOutline(
                child: TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            Center(
              child: _image == null
                  ? Image.network(widget.currentImageUrl ?? '', height: 200)
                  : Image.file(_image!, height: 200),
            ),
            SizedBox(height: 8),
            Center(
              child: SuperButton(
                title: 'Change Image',
                onPressed: _pickImage,
              ),
            ),
            SizedBox(height: 16),
            Center(
              child: Obx(
                    () => controller.isLoading.value
                    ? CircularProgressIndicator()
                    : SuperButton(
                    onPressed: () async {
                      String newTitle = titleController.text;
                      File? imageFile = _image;

                      await controller.updateReel(
                          widget.storyId, newTitle, imageFile);

                      // Return to the previous screen
                      if (!controller.isLoading.value) {
                        Get.back();
                      }
                    },
                    title: "Update Story"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
