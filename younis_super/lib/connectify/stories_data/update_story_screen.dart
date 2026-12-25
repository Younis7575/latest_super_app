import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/ui_data/custom_elevated_button.dart';
import '../../constants/ui_data/custom_outline.dart';
import '../../constants/ui_data/ui_color.dart';
import '../controllers/story_update_controller.dart';

class UpdateStoryView extends StatefulWidget {
  final int storyId;
  final String? currentTitle;
  final String? currentImageUrl;

  UpdateStoryView({
    required this.storyId,
    required this.currentTitle,
    required this.currentImageUrl,
  });

  @override
  _UpdateStoryViewState createState() => _UpdateStoryViewState();
}

class _UpdateStoryViewState extends State<UpdateStoryView> {
  final UpdateStoryController controller = Get.put(UpdateStoryController());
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
          'Update Story',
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

                          await controller.updateStory(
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
