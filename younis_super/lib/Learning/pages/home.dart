import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/Learning/controller/my_home_controller.dart';
import 'package:fuodz/Learning/new/PartLearn.dart';
import 'package:fuodz/Learning/pages/fruits.dart';
import 'package:fuodz/Learning/pages/modules/animals.dart';
import 'package:fuodz/Learning/pages/modules/atoz.dart';
import 'package:fuodz/Learning/pages/modules/birds.dart';
import 'package:fuodz/Learning/pages/modules/colours.dart';
import 'package:fuodz/Learning/pages/modules/flowers.dart';
import 'package:fuodz/Learning/pages/modules/numbers.dart';
import 'package:fuodz/constants/ui_data/custom_long_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/Learning/utils/assets_path.dart';
import 'package:fuodz/Learning/utils/const_dimensions.dart';
import 'package:fuodz/Learning/utils/route/route_constant.dart';
import '../widgets/drawer.dart';

class MyHomePage extends StatelessWidget {
  MyHomePage({Key? key}) : super(key: key);

  // Initialize the controller
  final MyHomeController _controller = Get.put(MyHomeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: PaintColor.appBarColor,
        title: const Text(
          'Home',
          style: TextStyle(
              fontWeight: FontWeight.bold, color: PaintColor.textColor),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(38.0),
          child: Column(
            children: [
              categoryCard(
                title: "ALPHABETS",
                image: AssetsPath.getAlphabetImage(Alphabets.alphabets),
                shortDescription:
                    "Learn A to Z with pronunciation and an example",
                onTap: () {
                  Get.to(() => AtoZ());
                },
                index: 0,
              ),
              const SizedBox(height: ConstantDimensions.heightMedium),
              categoryCard(
                title: "NUMBERS",
                image: 'assets/numbers/numbers.jpg',
                shortDescription: "Learn numbers and their pronunciations.",
                 onTap: () {
                  Get.to(() => NumbersPage());
                },
                index: 7,
              ),
              const SizedBox(height: ConstantDimensions.heightMedium),
              categoryCard(
                title: "ANIMALS",
                image: AssetsPath.getAnimalImage(Animals.animals),
                shortDescription: "Learn about animals and their voices",
                // route: AllRoutesConstant.animalRoute,
                 onTap: () {
                  Get.to(() => AnimalsPage());
                },
                index: 1,
              ),
              // const SizedBox(height: ConstantDimensions.heightMedium),
              // categoryCard(
              //   title: "BODY PARTS",
              //   image: AssetsPath.getBodyImage(Body.body),
              //   shortDescription:
              //       "Know about body parts and their pronunciation.",
              //   // route: AllRoutesConstant.partsRoute,
              //    onTap: () {
              //     Get.to(() => PartpageNew());
              //   },
              //   index: 2,
              // ),
              const SizedBox(height: ConstantDimensions.heightMedium),
              categoryCard(
                title: "BIRDS",
                image: AssetsPath.getBirdImage(Birds.birds),
                shortDescription: "Look out for Birds with their sounds.",
                // route: AllRoutesConstant.birdsRoute,
                 onTap: () {
                  Get.to(() => BirdsPage());
                },
                index: 3, 
              ),
              const SizedBox(height: ConstantDimensions.heightMedium),
              categoryCard(
                title: "COLOURS",
                image: AssetsPath.getColoursImage(ColorImages.colorsCover),
                shortDescription: "Explore and learn about the colours!",
                // route: AllRoutesConstant.colourRoute,
                 onTap: () {
                  Get.to(() => ColoursPage());
                },
                index: 4,
              ),
              const SizedBox(height: ConstantDimensions.heightMedium),
              categoryCard(
                title: "FLOWERS",
                image: AssetsPath.getFlowerImage(Flowers.flowerBanner),
                shortDescription: "Explore beauty of nature flowers.",
                // route: AllRoutesConstant.flowerRoute,
                 onTap: () {
                  Get.to(() => FlowerPage());
                },
                index: 5,
              ),
              const SizedBox(height: ConstantDimensions.heightMedium),
              categoryCard(
                title: "FRUITS & VEGETABLES",
                image: 'assets/fruitsVeges/cover.jpg',
                shortDescription:
                    "Explore and learn about Fruits and Vegetables!",
                // route: AllRoutesConstant.fruitRoute,
                 onTap: () {
                  Get.to(() => FruitsPage());
                },
                index: 6,
              ),
            ],
          ),
        ),
      ),
      // drawer: const MyDrawer(),
    );
  }

  Widget categoryCard({
    required String title,
    required String image,
    required String shortDescription,
    required VoidCallback
        onTap, // Use VoidCallback for the custom onTap function
    required int index,
  }) {
    return CutCard(
      painter: CustomLongCard(),
      child: Padding(
        padding: const EdgeInsets.only(top: 16,bottom: 16,left: 8,right: 8),
        child: Column(
          children: [
            GestureDetector(
              onTap: () {
                _controller.toggleImageClick(index);
                onTap(); // Call the custom onTap function
              },
              child: Obx(() => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    height: _controller.isImageClicked[index]
                        ? ConstantDimensions.heightSmallImage
                        : ConstantDimensions.heightBigImage,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.zero,
                      border: Border.all(color: Colors.black, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      image: DecorationImage(
                        image: AssetImage(image),
                        fit: BoxFit.cover,
                      ),
                    ),
                  )),
            ),
            const SizedBox(height: ConstantDimensions.heightMedium),
            Text(
              title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(shortDescription),
          ],
        ),
      ),
    );
  }
}
