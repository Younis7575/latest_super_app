import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';

class RecommendationCard extends StatelessWidget {
  final String imageDirName;

  RecommendationCard({required this.imageDirName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CutCard(
        painter: HomeCard(),
        child: Container(
        
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            // color: Colors.white,
            // borderRadius: BorderRadius.circular(8),
            // boxShadow: [
            //   BoxShadow(
            //     color: Colors.black.withOpacity(0.05),
            //     blurRadius: 4.0,
            //     offset: Offset(0.0, 1.0),
            //   )
            // ],
            image: DecorationImage(
              image: AssetImage(imageDirName),
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}
