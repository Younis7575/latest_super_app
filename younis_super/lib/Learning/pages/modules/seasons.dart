// ignore_for_file: library_private_types_in_public_api

import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fuodz/Learning/models/season_model.dart';
import 'package:fuodz/Learning/utils/constants.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_long_card.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import '../../utils/const_dimensions.dart';

class SeasonsPage extends StatelessWidget {
  const SeasonsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
          backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: PaintColor.appBarColor,
        title: const Text(
          'Seasons Serenade',
         style: TextStyle(fontWeight: FontWeight.bold,color: PaintColor.textColor),
        ),
      ),
      body: ListView.builder(
        itemCount: AppConstants.seasons.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: CustomPaint(
              painter: CustomSuperForm(),
              child: GestureDetector(
                onTap: () {
                  _showSeasonPopup(context, index);
                },
                child: Container(
                  margin: const EdgeInsets.all(5.0),
                  padding: const EdgeInsets.all(8.0),
                  // decoration: BoxDecoration(
                  //   border: Border.all(color: Colors.black, width: 1.0),
                  //   borderRadius: BorderRadius.circular(8.0),
                  //   color: AppConstants.seasons[index].backgroundColor,
                  // ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: ConstantDimensions.widthExtraLarge,
                        height: ConstantDimensions.heightExtraLarge,
                        child: SvgPicture.asset(
                          AppConstants.seasons[index].imageAsset,
                        ),
                      ),
                      const SizedBox(width: ConstantDimensions.widthMedium_Large),
                      Text(
                        AppConstants.seasons[index].name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 30.0,
                          fontFamily: 'Comic',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showSeasonPopup(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return SingleChildScrollView(
          child: SeasonPopup(
            currentIndex: index,
            seasons: AppConstants.seasons,
          ),
        );
      },
    );
  }
}

class SeasonPopup extends StatefulWidget {
  final int currentIndex;
  final List<Season> seasons;

  const SeasonPopup({
    Key? key,
    required this.currentIndex,
    required this.seasons,
  }) : super(key: key);

  @override
  _SeasonPopupState createState() => _SeasonPopupState();
}

class _SeasonPopupState extends State<SeasonPopup> {
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.currentIndex;
  }

  @override
  Widget build(BuildContext context) {
    Season currentSeason = widget.seasons[currentIndex];

    return CutCard(
      painter: CustomLongCard(),
      child: AlertDialog(
        backgroundColor: PaintColor.tranColor,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              currentSeason.name,
              style: const TextStyle(fontWeight: FontWeight.bold,color: PaintColor.textColor,),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: ConstantDimensions.widthExtraLarge * 4,
              height: ConstantDimensions.heightExtraLarge * 4,
              child: SvgPicture.asset(currentSeason.imageAsset),
            ),
            const SizedBox(height: ConstantDimensions.heightSmall_Medium),
            Text(
              currentSeason.description,
              style: const TextStyle(fontSize: 16.0,color: PaintColor.textColor,),
            ),
          ],
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: _navigateToPreviousSeason,
                icon: const Icon(Icons.arrow_back,color: PaintColor.textColor,),
              ),
              Container(
                width: 70,
                height: 35,
                child: SuperButton(title: "Close",   onPressed: () {
                    Navigator.of(context).pop();
                  },),
              ) ,
              IconButton(
                onPressed: _navigateToNextSeason,
                icon: const Icon(Icons.arrow_forward,color: PaintColor.textColor,),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _navigateToPreviousSeason() {
    setState(() {
      currentIndex =
          (currentIndex - 1 + widget.seasons.length) % widget.seasons.length;
    });
  }

  void _navigateToNextSeason() {
    setState(() {
      currentIndex = (currentIndex + 1) % widget.seasons.length;
    });
  }
}

void main() {
  runApp(const SeasonsApp());
}

class SeasonsApp extends StatelessWidget {
  const SeasonsApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Seasons App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const SeasonsPage(),
    );
  }
}
