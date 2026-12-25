import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Bike/controller/bike_list_controller.dart';
import 'package:get/get.dart'; 

class UserBikeListScreen extends StatelessWidget {
  final BikeListController bikeListController = Get.put(BikeListController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Bikes'),
        centerTitle: true,
      ),
      body: Obx(() {
        if (bikeListController.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(),
          );
        } else {
          if (bikeListController.userBikes.isEmpty) {
            return Center(
              child: Text('No bikes found for the current user.'),
            );
          }
          return ListView.builder(
            itemCount: bikeListController.userBikes.length,
            itemBuilder: (context, index) {
              final bike = bikeListController.userBikes[index];
              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: Image.network(
                    bike.carPic ?? '',
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.directions_bike);
                    },
                  ),
                  title: Text(bike.carName ?? 'No Name'),
                  subtitle: Text(
                      '${bike.carModel} - ${bike.carType} (${bike.carColor})'),
                  trailing: Text('\$${bike.rentPrice.toString()}'),
                ),
              );
            },
          );
        }
      }),
    );
  }
}
