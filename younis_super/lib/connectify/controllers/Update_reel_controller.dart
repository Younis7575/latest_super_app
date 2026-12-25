import 'package:flutter/material.dart' show Colors;
import 'package:fuodz/fundraising/backend/utils/api_method.dart';
import 'package:fuodz/constants/api.dart';


import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';

class UpdateReelController extends GetxController {
  var isLoading = false.obs;

  // Function to update the story
  Future<void> updateReel(int storyId, String title, File? image) async {
    isLoading.value = true;

    try {
      // Set up the API endpoint
      String updateUrl = '${Api.host}/api/stories_posts/update/$storyId';

      // Create a multipart request
      var request = http.MultipartRequest('POST', Uri.parse(updateUrl));
      request.headers.addAll(await ownServerAuth(updateUrl));

      // Add the title field
      request.fields['title'] = title;

      // Add the image file if it's selected
      if (image != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'image',
            image.path,
            filename: basename(image.path), // Optional: basename of the file
          ),
        );
      }

      // Send the request
      var response = await request.send();

      if (response.statusCode == 200) {
        // Convert response to string and parse the JSON
        var responseData = await response.stream.bytesToString();
        var jsonResponse = jsonDecode(responseData);

        Get.snackbar('Success', 'Reel updated successfully', colorText: Colors.white, backgroundColor: Colors.black87);
      } else {
        Get.snackbar('Error', 'Failed to update story', colorText: Colors.white, backgroundColor: Colors.black87);
      }
    } catch (e) {
      print(e);
      Get.snackbar('Error', 'An error occurred while updating the story', colorText: Colors.white, backgroundColor: Colors.black87);
    } finally {
      isLoading.value = false;
    }
  }
}
