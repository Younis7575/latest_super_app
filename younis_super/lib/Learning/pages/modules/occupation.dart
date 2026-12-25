import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_long_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:just_audio/just_audio.dart';
import 'package:fuodz/Learning/models/occupation_model.dart';
import 'package:fuodz/Learning/utils/constants.dart';
import 'package:fuodz/Learning/utils/functions.dart';

import '../../utils/const_dimensions.dart';
import 'occupations_test.dart';

class OccupationPage extends StatelessWidget {
  final FlutterTts flutterTts = FlutterTts();
  final AudioPlayer audioPlayer = AudioPlayer();
  OccupationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: PaintColor.appBarColor,
        title: const Text(
          AppConstants.occupation,
          style: TextStyle(fontWeight: FontWeight.bold,color: PaintColor.textColor),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.assessment),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const OccupationsTestPage()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: OccupationWidget(
            occupations: AppConstants.occupations,
            flutterTts: flutterTts,
            audioPlayer: audioPlayer,
          ),
        ),
      ),
    );
  }
}

class OccupationWidget extends StatefulWidget {
  final List<Occupation> occupations;
  final FlutterTts flutterTts;
  final AudioPlayer audioPlayer;
  const OccupationWidget({ 
    super.key,
    required this.occupations,
    required this.flutterTts,
    required this.audioPlayer,
  });

  @override
  State<OccupationWidget> createState() => _OccupationWidgetState();
}

class _OccupationWidgetState extends State<OccupationWidget> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    Occupation occupation = widget.occupations[currentIndex];
    return Column(
      children: [
        const SizedBox(height: ConstantDimensions.heightSmall),
        Padding(
          padding: const EdgeInsets.all(5),
          child: CutCard(
            painter: CustomLongCard(),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Container(
                width: ConstantDimensions.widthExtraLarge * 7,
                height: MediaQuery.of(context).size.height / 2,
                // decoration: BoxDecoration(
                //   border: Border.all(color: Colors.black),
                //   borderRadius: BorderRadius.circular(8.0),
                //   color: occupation.backgroundColor,
                // ),
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 500),
                  child: SvgPicture.asset(
                    occupation.svgAsset,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: ConstantDimensions.heightMedium),
        Text(
          occupation.name,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: ConstantDimensions.heightSmall),
        Padding(
          padding: const EdgeInsets.only(
            right: 8.0,
            left: 8.0,
          ),
          child: Text(
            occupation.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22.0,
            ),
          ),
        ),
        const SizedBox(height: ConstantDimensions.heightLarge),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: _previousOccupation,
              icon: const Icon(Icons.arrow_back),
            ),
            const SizedBox(width: ConstantDimensions.widthMedium),
            Container(
              width: 200,
              height: 35,
              child: SuperButton(
                 onPressed: () {
                  AppFunctions().readName(occupation.name);
                },
                title: "Play Sound",
              ),
            ) ,
            const SizedBox(width: ConstantDimensions.widthMedium),
            IconButton(
              onPressed: _nextOccupation,
              icon: const Icon(Icons.arrow_forward),
            ),
          ],
        ),
      ],
    );
  }

  _nextOccupation() {
    setState(() {
      currentIndex = (currentIndex + 1) % widget.occupations.length;
    });
  }

  _previousOccupation() {
    setState(() {
      currentIndex = (currentIndex - 1 + widget.occupations.length) %
          widget.occupations.length;
    });
  }
}
