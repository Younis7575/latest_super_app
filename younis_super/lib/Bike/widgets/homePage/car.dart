import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Bike/model/available_bike_rent_model.dart';
import 'package:fuodz/Bike/pages/bike_detail_view.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:unicons/unicons.dart';

Padding buildCar(
    BikeAvailableToRentModel bike, Size size, ThemeData themeData) {
  return Padding(
    padding: EdgeInsets.all(8),
    child: SizedBox(
      height: size.width * 0.55,
      width: size.width * 0.5,
      child: CutCard(
        painter: SquareCard(),
        child: Padding(
          padding: EdgeInsets.only(
            left: size.width * 0.02,
          ),
          child: InkWell(
            onTap: () {
              Get.to(() => BikeDetailView(bikeId: bike.id!));
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: size.height * 0.01,
                  ),
                  child: Align(
                      alignment: Alignment.topCenter,
                      child: Image.network(
                        bike.carPic ?? " ",
                        height: size.width * 0.25,
                        width: size.width * 0.5,
                        fit: BoxFit.contain,
                      )),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: size.height * 0.01,
                  ),
                  child: Text(
                    bike.carType ?? '',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: themeData.secondaryHeaderColor,
                      fontSize: size.width * 0.05,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  bike.carName ?? '',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: themeData.secondaryHeaderColor,
                    fontSize: size.width * 0.03,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      '${bike.rentPrice}\$',
                      style: GoogleFonts.poppins(
                        color: themeData.secondaryHeaderColor,
                        fontSize: size.width * 0.06,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '/per day',
                      style: GoogleFonts.poppins(
                        color: themeData.primaryColor.withOpacity(0.8),
                        fontSize: size.width * 0.03,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Padding(
                      padding: EdgeInsets.only(
                        right: size.width * 0.025,
                      ),
                      child: SizedBox(
                        height: size.width * 0.1,
                        width: size.width * 0.1,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Color(0xff3b22a1),
                            borderRadius: BorderRadius.all(
                              Radius.circular(10),
                            ),
                          ),
                          child: const Icon(
                            UniconsLine.credit_card,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
