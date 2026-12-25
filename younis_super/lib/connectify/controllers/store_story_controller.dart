 
import 'dart:io'; 
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/fundraising/backend/utils/api_method.dart';
import 'package:fuodz/fundraising/backend/utils/custom_snackbar.dart';
import 'package:fuodz/social/helper/imports/common_import.dart';
import 'package:image_picker/image_picker.dart';

class StoreStoryController extends GetxController {
    TextEditingController titleController = TextEditingController();
      final ImagePicker _picker = ImagePicker();
      
  Rx<File?> _image = Rx<File?>(null);
  File? get image => _image.value;

    // get image //
  Future<void> getImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      _image.value = File(pickedFile.path);
    } else {
      print('No image selected.');
    }
  }
Future storeStoryData(title, image) async {
  // Assume 'image' is of type File?
  var user = await AuthServices.getCurrentUser();
  Map<String, String> body = {
    "user_id": user.id.toString(),
    "title": title,
  };

  print("User Data :$body");
 
  String? imagePath;
  if (image != null) {
    imagePath = image.path;   
  }

  ApiMethod()
      .multipart('${Api.baseUrl}/stories_posts/store', body, imagePath!, 'image')
      .then((value) {
    print("Response: ${value}");
    CustomSnackBar.success('Post updated');
  });
}



}
