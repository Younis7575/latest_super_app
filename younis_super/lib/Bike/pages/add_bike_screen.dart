// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:fuodz/Bike/controller/AddBikeController.dart';
// import 'package:fuodz/constants/ui_data/custom_elevated_button.dart'; 
// import 'package:fuodz/constants/ui_data/custom_super_textfield.dart';
// import 'package:fuodz/constants/ui_data/ui_color.dart';
// import 'package:get/get.dart';

// class AddBikeView extends StatelessWidget {
//   final AddBikeController controller = Get.put(AddBikeController());

//   final TextEditingController carNameController = TextEditingController();
//   final TextEditingController carModelController = TextEditingController();
//   final TextEditingController carTypeController = TextEditingController();
//   final TextEditingController sitNumberController = TextEditingController();
//   final TextEditingController carColorController = TextEditingController();
//   final TextEditingController carBuyDateController = TextEditingController();
//   final TextEditingController carDetailsController = TextEditingController();
//   final TextEditingController carNumberController = TextEditingController();
//   final TextEditingController rentPriceController = TextEditingController();
//   final TextEditingController carOwnerNameController = TextEditingController();
//   final TextEditingController carOwneridController = TextEditingController();
//   final TextEditingController rentStatusController = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: PaintColor.bgColor,
//       appBar: AppBar(
//         backgroundColor: PaintColor.appBarColor,
//         title: Text("Add Bike",style: TextStyle(color: PaintColor.textColor),)),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: SingleChildScrollView(
//           child: Column(
//             children: [   
//                SuperTextFormField(
//                   controller: carNameController,
//                    labelText: "Bike Name"),                   
//               SizedBox(height: 20),
//               SuperTextFormField(
//                   controller: carModelController,
//                    labelText: "Bike Model"),
//                    SizedBox(height: 20),
//               SuperTextFormField(
//                   controller: carTypeController,
//                    labelText: "Bike Type"),
//                    SizedBox(height: 20),
//               SuperTextFormField(
//                   controller: sitNumberController,
//                    labelText: "Seat Number"),
//                    SizedBox(height: 20),
//               SuperTextFormField(
//                   controller: carColorController,
//                    labelText: "Bike Color"),
//                    SizedBox(height: 20),
//               SuperTextFormField(
//                   controller: carBuyDateController,
//                    labelText: "Bike Buy Date"),
//                    SizedBox(height: 20),
//               SuperTextFormField(
//                   controller: carDetailsController,
//                    labelText: "Bike Details"),
//                    SizedBox(height: 20),
//               SuperTextFormField(
//                   controller: carNumberController,
//                    labelText: "Bike Number"),
//                    SizedBox(height: 20),
//               SuperTextFormField(
//                   controller: rentPriceController,
//                    labelText: "Rent Price"),
//                    SizedBox(height: 20),
//               SuperTextFormField(
//                   controller: carOwnerNameController,
//                    labelText: "Bike Owner Name"),
//                    SizedBox(height: 20),
//               SuperTextFormField(
//                   controller: rentStatusController,
//                    labelText: "Rent Status"),
//                    SizedBox(height: 20),
//               SuperTextFormField(
//                   controller: carOwneridController,
//                    labelText: "Owner iD"),
//               SizedBox(height: 20),
//                  Obx(() {
//                 return Column(
//                   children: [
//                     controller.selectedImagePath.value.isEmpty
//                         ? Text("No image selected")
//                         : Image.file(File(controller.selectedImagePath.value)),
//                     SuperButton(
//                       onPressed: () {
//                         controller.pickImage();
//                       },
//                       title: "Pick Image",
//                     ),
//                   ],
//                 );
//               }),
//               SizedBox(height: 20,),
//               Obx(() {
//                 return controller.isLoading.value
//                     ? CircularProgressIndicator()
//                     : SuperButton(
//                         onPressed: () {
//                           final bikeData = {
//                             "car_name": carNameController.text,
//                             "car_model": carModelController.text,
//                             "car_type": carTypeController.text,
//                             "sit_number": sitNumberController.text,
//                             "car_color": carColorController.text,
//                             "car_buy_date": carBuyDateController.text,
//                             "car_details": carDetailsController.text,
//                             "car_number": carNumberController.text,
//                             "rent_price": rentPriceController.text,
//                             "car_owner_name": carOwnerNameController.text,
//                             "rent_status":
//                                 int.tryParse(rentStatusController.text) ?? 0,
//                             "image_path": controller.selectedImagePath.value,
//                           };
//                           controller.addBike(bikeData);
//                         },
//                        title: "Add Bike",
//                       );
//               }),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }



import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fuodz/Bike/controller/AddBikeController.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart'; 
import 'package:fuodz/constants/ui_data/custom_super_textfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';

class AddBikeView extends StatelessWidget {
  final AddBikeController controller = Get.put(AddBikeController());

  final TextEditingController carNameController = TextEditingController();
  final TextEditingController carModelController = TextEditingController();
  final TextEditingController sitNumberController = TextEditingController();
  final TextEditingController carColorController = TextEditingController();
  final TextEditingController carBuyDateController = TextEditingController();
  final TextEditingController carDetailsController = TextEditingController();
  final TextEditingController carNumberController = TextEditingController();
  final TextEditingController rentPriceController = TextEditingController();
  final TextEditingController carOwnerNameController = TextEditingController();
  final TextEditingController carOwneridController = TextEditingController();
  final TextEditingController rentStatusController = TextEditingController();

  final RxString selectedBikeType = ''.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
          backgroundColor: PaintColor.appBarColor,
          title: Text(
            "Add Bike",
            style: TextStyle(color: PaintColor.textColor),
          )),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SuperTextFormField(
                  controller: carNameController, labelText: "Bike Name"),
              SizedBox(height: 20),
              SuperTextFormField(
                  controller: carModelController, labelText: "Bike Model"),
              SizedBox(height: 20),
              Obx(() => CustomOutline(
                child: Padding(
        padding: const EdgeInsets.only(left: 12),
                  child: DropdownButtonFormField<String>(
                        
                    hint: Text("Type",style: TextStyle(color: PaintColor.textColor),),
                        dropdownColor: PaintColor.appBarColor,
                        value: selectedBikeType.value.isEmpty
                            ? null
                            : selectedBikeType.value,
                        items: [
                          DropdownMenuItem(
                            value: "Scooter",
                            child: Text("Scooter",style: TextStyle(color: PaintColor.textColor),),
                          ),
                          DropdownMenuItem(
                            value: "Bike",
                            child: Text("Bike",style: TextStyle(color: PaintColor.textColor),),
                          ),
                        ],
                        onChanged: (value) {
                          selectedBikeType.value = value ?? '';
                        },
                        decoration: InputDecoration(
                          labelText: "Bike Type",
                          border: InputBorder.none,
                        ),
                      ),
                ),
              )),
              SizedBox(height: 20),
              SuperTextFormField(
                  controller: sitNumberController, labelText: "Seat Number"),
              SizedBox(height: 20),
              SuperTextFormField(
                  controller: carColorController, labelText: "Bike Color"),
              SizedBox(height: 20),
              SuperTextFormField(
                  controller: carBuyDateController, labelText: "Bike Buy Date"),
              SizedBox(height: 20),
              SuperTextFormField(
                  controller: carDetailsController, labelText: "Bike Details"),
              SizedBox(height: 20),
              SuperTextFormField(
                  controller: carNumberController, labelText: "Bike Number"),
              SizedBox(height: 20),
              SuperTextFormField(
                  controller: rentPriceController, labelText: "Rent Price"),
              SizedBox(height: 20),
              SuperTextFormField(
                  controller: carOwnerNameController,
                  labelText: "Bike Owner Name"),
              SizedBox(height: 20),
              SuperTextFormField(
                  controller: rentStatusController, labelText: "Rent Status"),
              SizedBox(height: 20),
              SuperTextFormField(
                  controller: carOwneridController, labelText: "Owner iD"),
              SizedBox(height: 20),
              Obx(() {
                return Column(
                  children: [
                    controller.selectedImagePath.value.isEmpty
                        ? Text("No image selected")
                        : Image.file(File(controller.selectedImagePath.value)),
                    SuperButton(
                      onPressed: () {
                        controller.pickImage();
                      },
                      title: "Pick Image",
                    ),
                  ],
                );
              }),
              SizedBox(
                height: 20,
              ),
              Obx(() {
                return controller.isLoading.value
                    ? CircularProgressIndicator()
                    : SuperButton(
                        onPressed: () {
                          final bikeData = {
                            "car_name": carNameController.text,
                            "car_model": carModelController.text,
                            "car_type": selectedBikeType.value,
                            "sit_number": sitNumberController.text,
                            "car_color": carColorController.text,
                            "car_buy_date": carBuyDateController.text,
                            "car_details": carDetailsController.text,
                            "car_number": carNumberController.text,
                            "rent_price": rentPriceController.text,
                            "car_owner_name": carOwnerNameController.text,
                            "rent_status":
                                int.tryParse(rentStatusController.text) ?? 0,
                            "image_path": controller.selectedImagePath.value,
                          };
                          controller.addBike(bikeData);
                        },
                        title: "Add Bike",
                      );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
