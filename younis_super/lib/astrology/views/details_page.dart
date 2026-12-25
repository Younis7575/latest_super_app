import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart'; 
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/language_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:get/get.dart';
import '../controllers/astrology_controller.dart';

class SunSignDetailsPage extends StatefulWidget {
  const SunSignDetailsPage({super.key});

  @override
  State<SunSignDetailsPage> createState() => _SunSignDetailsPageState();
}

class _SunSignDetailsPageState extends State<SunSignDetailsPage> {
  final AstrologyController astrologyController = Get.find();
  String day = "today";
  TextStyle? textStyle;
  TextStyle? textStyle1;
  TextStyle? textStyle2;

  @override
  Widget build(BuildContext context) {
    textStyle = Theme.of(context).textTheme.bodyLarge?.merge(
          const TextStyle(),
        );
    textStyle1 = Theme.of(context).textTheme.titleMedium?.merge(
          TextStyle(
            color: Theme.of(context).primaryColor,
            fontWeight: FontWeight.w600,
          ),
        );
    textStyle2 = Theme.of(context).textTheme.titleLarge?.merge(
          TextStyle(
            color: Theme.of(context).primaryColor,
            fontWeight: FontWeight.w500,
          ),
        );
    return Scaffold(
       backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        centerTitle: true,
        title: Obx(
          () => Text(
            "${astrologyController.selectedSunSign}",
            style: Theme.of(context).textTheme.titleLarge?.merge(
                  TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            Obx(
              () => CutCard(
                painter: LanguageCard(),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Image.asset(
                    "${astrologyController.selectedImage}",
                    height: 120,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const SizedBox(height: 20),
            Expanded(
              child: Obx(
                () => astrologyController.astrology.value != null
                    ? SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              const SizedBox(height: 20),
                              row("Color",
                                  astrologyController.astrology.value!.color),
                              const SizedBox(height: 5),
                              row(
                                  "Number",
                                  astrologyController
                                      .astrology.value!.luckyNumber),
                              const SizedBox(height: 5),
                              Text("Prediction",),
                              // row(
                              //     "Prediction",
                              //     astrologyController
                              //         .astrology.value!.description),
                              row(
                                  "",
                                  astrologyController
                                      .astrology.value!.description),
                              const SizedBox(height: 20),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      )
                    : Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  row(title, val) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("$title : ",
              style: TextStyle(
                  color: PaintColor.textColor)),
          // Text(val,
          //     style:
          //         TextStyle(color: PaintColor.textColor)),
          Flexible(
  child: Text(
    val,
    style: TextStyle(color: PaintColor.textColor),
    softWrap: true,     // Makes sure the text wraps to the next line
    overflow: TextOverflow.visible,  // Ensures text is fully visible
  ),
)

        ],
      ),
    );
  }
}
