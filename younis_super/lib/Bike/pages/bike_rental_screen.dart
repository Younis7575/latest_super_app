import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Bike/controller/bike_rented_controller.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_super_textfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart'; 

class BikeRentalScreen extends StatelessWidget {
  /// Set when opened from a bike's page: its number is then already filled in.
  final int? bikeId;

  BikeRentalScreen({this.bikeId});

  final BikeRentalController controller = Get.put(BikeRentalController());

  late final TextEditingController bikeIdController = TextEditingController(text: bikeId?.toString());
  final TextEditingController rentalStartDateController = TextEditingController();
  final TextEditingController rentalEndDateController = TextEditingController();
  final TextEditingController userIdController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold( 
        backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        automaticallyImplyLeading: bikeId != null,
        foregroundColor: PaintColor.textColor,
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          'Rent a Bike',
          style: TextStyle(color: PaintColor.textColor),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SuperTextFormField(
              controller: bikeIdController,
               labelText: 'Bike ID',
            ),
            SizedBox(height: 20,),
            SuperTextFormField(
              controller: rentalStartDateController,
               labelText: 'Rental(only Days)',
            ), 
            SizedBox(height: 20),
            // Obx(() => 
            SuperButton(
                  onPressed: 
                  // controller.isLoading.value
                  //     ? null
                  //     : 
                      () {
                          // Prepare rental data
                          final rentalData = {
                            "bike_id": bikeIdController.text,
                            "rental_start_date": rentalStartDateController.text,
                            // "rental_end_date": rentalEndDateController.text,
                            // "user_id": userIdController.text,
                          };

                          // Call rentBike method in controller
                          controller.rentBike(rentalData);
                        },
                  title: 'Submit',
                  // controller.isLoading.value
                  //     ? CircularProgressIndicator(color: Colors.white)
                  //     : Text('Submit'),
                )
                // ),
          ],
        ),
      ),
    );
  }
}
