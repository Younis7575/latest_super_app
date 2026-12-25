// ignore_for_file: empty_catches, prefer_typing_uninitialized_variables
import 'package:fuodz/bike_rental/model/mybookhistory_modal.dart';
import 'package:fuodz/bike_rental/rental_controller/my_booking_controller.dart';
import 'package:fuodz/bike_rental/screen/addcar_screens/mybookingdetail_screen.dart';
import 'package:get/get.dart';
import 'package:fuodz/bike_rental/utils/config.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';



class MyBookScreen extends StatelessWidget {
  final String? uid;
  final String? dollarSign;

  MyBookScreen({Key? key, this.uid, this.dollarSign}) : super(key: key);

  final MyBookingController _bookingController = Get.put(MyBookingController());

  @override
  Widget build(BuildContext context) {
    _bookingController.getvalidate(uid ?? "0");

    return DefaultTabController(
      length: 2,
      initialIndex: 1,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white, // Replace with your desired color
          elevation: 0,
          leading: InkWell(
            onTap: () {
              Get.back();
            },
            child: Container(
              height: 40,
              width: 40,
              padding: const EdgeInsets.all(12),
              child: Icon(Icons.arrow_back, color: Colors.black), // Replace with your image asset
            ),
          ),
          centerTitle: true,
          title: Text(
            "My Booking",
            style: TextStyle(fontSize: 18, color: Colors.black),
          ),
        ),
        body: Obx(() {
          if (_bookingController.isLoading.value) {
            return Center(child: CircularProgressIndicator());
          } else {
            return Column(
              children: [
                TabBar(
                  indicatorColor: Colors.blue,
                  padding: const EdgeInsets.all(10),
                  indicator: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.grey,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                  tabs: [
                    Tab(text: 'Booked'),
                    Tab(text: 'History'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      // Booked Data
                      _bookingController.myBookingHistoryModal!.bookHistory.isEmpty
                          ? Center(child: Text("No Bookings"))
                          : ListView.builder(
                              itemCount: _bookingController.myBookingHistoryModal?.bookHistory.length,
                              itemBuilder: (context, index) {
                                var booking = _bookingController.myBookingHistoryModal!.bookHistory[index];
                                return BookingCard(
                                  booking: booking,
                                  uid: uid,
                                  dollarSign: dollarSign,
                                  currencies: _bookingController.currencies,
                                );
                              },
                            ),
                      // History Data
                      _bookingController.myBookingHistoryModal1!.bookHistory.isEmpty
                          ? Center(child: Text("No History"))
                          : ListView.builder(
                              itemCount: _bookingController.myBookingHistoryModal1?.bookHistory.length,
                              itemBuilder: (context, index) {
                                var booking = _bookingController.myBookingHistoryModal1!.bookHistory[index];
                                return BookingCard(
                                  booking: booking,
                                  uid: uid,
                                  dollarSign: dollarSign,
                                  currencies: _bookingController.currencies,
                                );
                              },
                            ),
                    ],
                  ),
                ),
              ],
            );
          }
        }),
      ),
    );
  }
}

class BookingCard extends StatelessWidget {
  final BookHistory booking;
  final String? uid;
  final String? dollarSign;
  final currencies;

  BookingCard({required this.booking, this.uid, this.dollarSign, this.currencies});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Get.to(() => MyBookingDetailScreen(bookId: booking.bookId, uid: uid, dollarSign: dollarSign));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.grey.shade200, // Replace with your desired color
        ),
        child: Column(
          children: [
            Stack(
              children: [
                Image.network('${Config.imgUrl}${booking.carImg}', fit: BoxFit.cover),
                Positioned(
                  bottom: 10,
                  left: 10,
                  child: Text(
                    booking.carTitle,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(booking.carNumber),
                      Text('${currencies['currency']}${booking.carPrice} / ${booking.totalDayOrHr} ${booking.priceType}'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.location_on, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(booking.cityTitle),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text("${booking.pickupDate} - ${booking.pickupTime} to ${booking.returnDate} - ${booking.returnTime}"),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
