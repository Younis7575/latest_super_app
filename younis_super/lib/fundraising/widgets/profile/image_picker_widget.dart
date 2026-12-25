// import 'dart:io';

// import 'package:fuodz/fundraising/backend/services/api_endpoint.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';

// import '../../backend/utils/custom_snackbar.dart';
// import '../../utils/assets.dart';
// import '../../utils/custom_color.dart';
// import '../../utils/dimensions.dart';

// File? imageFile;

// class ImagePickerWidget extends StatelessWidget {
//   ImagePickerWidget({
//     Key? key,
//   }) : super(key: key);

//   // image picker function
//   Future pickImage(imageSource) async {
//     try {
//       final image = await ImagePicker().pickImage(
//         source: imageSource,
//         imageQuality: 40, // define image quality
//         maxHeight: 600, // image height
//         maxWidth: 600, // image width
//       );
//       if (image == null) return;

//       imageFile = File(image.path);
//       controller.setImagePath(imageFile!.path);
//     } on PlatformException catch (e) {
//       CustomSnackBar.error('Error: $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Obx(() {
//       return Center(
//         child: controller.isImagePathSet.value == true
//             ? Container(
//                 margin: EdgeInsets.only(
//                   top: Dimensions.marginSize,
//                   bottom: Dimensions.marginSize,
//                 ),
//                 child: Stack(
//                   children: [
//                     CircleAvatar(
//                       radius: Dimensions.radius * 7,
//                       backgroundColor: CustomColor.primaryColor,
//                       child: CircleAvatar(
//                         radius: Dimensions.radius * 6.7,
//                         backgroundColor: CustomColor.whiteColor,
//                         child: CircleAvatar(
//                             backgroundColor: CustomColor.whiteColor,
//                             radius: Dimensions.radius * 6.4,
//                             child: Container(
//                               decoration: BoxDecoration(
//                                 border: Border.all(
//                                     color: CustomColor.primaryColor, width: 3),
//                                 shape: BoxShape.circle,
//                                 image: DecorationImage(
//                                   fit: BoxFit.cover,
//                                   image: FileImage(
//                                     File(
//                                       controller.imagePath.value,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             )),
//                       ),
//                     ),
//                     _editImageWidget(context)
//                   ],
//                 ),
//               )
//             : _userImageWidget(context),
//       );
//     });
//   }

//   // _imagePickerBottomSheetWidget(BuildContext context) {
//   //   return Container(
//   //     width: double.infinity,
//   //     height: MediaQuery.of(context).size.height * 0.15,
//   //     margin: EdgeInsets.all(Dimensions.marginSize * 0.5),
//   //     child: Row(
//   //       mainAxisAlignment: MainAxisAlignment.center,
//   //       children: [
//   //         Padding(
//   //           padding: EdgeInsets.all(Dimensions.defaultPaddingSize),
//   //           child: IconButton(
//   //               onPressed: () {
//   //                 Get.back();
//   //                 pickImage(ImageSource.gallery);
//   //               },
//   //               icon: Icon(
//   //                 Icons.image,
//   //                 color: Theme.of(context).primaryColor,
//   //                 size: 50,
//   //               )),
//   //         ),
//   //         Padding(
//   //           padding: EdgeInsets.all(Dimensions.defaultPaddingSize),
//   //           child: IconButton(
//   //               onPressed: () {
//   //                 Get.back();
//   //                 pickImage(ImageSource.camera);
//   //               },
//   //               icon: Icon(
//   //                 Icons.camera,
//   //                 color: Theme.of(context).primaryColor,
//   //                 size: 50,
//   //               )),
//   //         ),
//   //       ],
//   //     ),
//   //   );
//   // }

//   _userImageWidget(BuildContext context) {
//     var data = imgController.profileModel.data;
//     var image =
//         "${ApiEndpoint.mainDomain}/${data.imagePath}/${data.user.image}";
//     final defaultImage = "${ApiEndpoint.mainDomain}/${data.defaultImage}";
//     return Container(
//       margin: EdgeInsets.only(
//         top: Dimensions.marginSize * 2,
//         bottom: Dimensions.marginSize,
//       ),
//       child: Stack(
//         children: [
//           CircleAvatar(
//             radius: Dimensions.radius * 7,
//             backgroundColor: CustomColor.primaryColor,
//             child: CircleAvatar(
//               radius: Dimensions.radius * 6.7,
//               backgroundColor: CustomColor.whiteColor,
//               child: CircleAvatar(
//                 backgroundColor: CustomColor.whiteColor,
//                 radius: Dimensions.radius * 6.4,
//                 child: ClipOval(
//                   child: FadeInImage(
//                     height: double.infinity,
//                     width: double.infinity,
//                     fit: BoxFit.cover,
//                     image: NetworkImage(
//                         data.imagePath.isNotEmpty ? image : defaultImage),
//                     placeholder: AssetImage(Assets.profilePng),
//                     imageErrorBuilder: (context, error, stackTrace) {
//                       return Image.asset(Assets.profilePng,
//                           height: double.infinity,
//                           width: double.infinity,
//                           fit: BoxFit.cover);
//                     },
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           _editImageWidget(context)
//         ],
//       ),
//     );
//   }

//   _editImageWidget(BuildContext context) {
//     return Positioned(
//         right: 0,
//         bottom: 0,
//         child: InkWell(
//           onTap: () {
//             _openImageSourceOptions(context, controller);
//           },
//           child: Container(
//             padding: EdgeInsets.all(Dimensions.defaultPaddingSize * 0.4),
//             decoration: BoxDecoration(
//                 color: CustomColor.whiteColor, shape: BoxShape.circle),
//             child: Icon(
//               Icons.edit,
//               color: CustomColor.primaryColor,
//             ),
//           ),
//         ));
//   }

//   _openImageSourceOptions(BuildContext context, controller) {
//     return showGeneralDialog(
//       context: context,
//       pageBuilder: (ctx, a1, a2) {
//         return const Icon(
//           Icons.close,
//           color: Colors.red,
//         );
//       },
//       transitionBuilder: (ctx, a1, a2, child) {
//         var curve = Curves.easeInOut.transform(a1.value);
//         return Transform.scale(
//           scale: curve,
//           child: AlertDialog(
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(Dimensions.radius * 2),
//             ),
//             content: SizedBox(
//               width: 270,
//               height: MediaQuery.of(context).size.height * 0.15,
//               child: Stack(
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Padding(
//                         padding: EdgeInsets.all(Dimensions.defaultPaddingSize),
//                         child: IconButton(
//                             onPressed: () {
//                               pickImage(ImageSource.gallery);
//                               Get.back();
//                             },
//                             icon: const Icon(
//                               Icons.image,
//                               color: CustomColor.primaryColor,
//                               size: 50,
//                             )),
//                       ),
//                       Padding(
//                         padding: EdgeInsets.all(Dimensions.defaultPaddingSize),
//                         child: IconButton(
//                             onPressed: () {
//                               pickImage(ImageSource.camera);
//                               Get.back();
//                             },
//                             icon: const Icon(
//                               Icons.camera,
//                               color: CustomColor.primaryColor,
//                               size: 50,
//                             )),
//                       ),
//                     ],
//                   ),
//                   Positioned(
//                     top: 0,
//                     right: 0,
//                     child: IconButton(
//                       onPressed: () {
//                         Get.back();
//                       },
//                       icon: const Icon(
//                         Icons.close,
//                         color: Colors.red,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//       transitionDuration: const Duration(milliseconds: 400),
//     );
//   }
// }
