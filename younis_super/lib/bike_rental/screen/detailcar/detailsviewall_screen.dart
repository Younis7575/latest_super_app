 import 'package:fuodz/bike_rental/utils/Colors.dart';
import 'package:fuodz/bike_rental/utils/fontfameli_model.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';



 

class ColorController extends GetxController {
  var isDark = false.obs;
  Color get getbgcolor => isDark.value ? Colors.black : Colors.white;
  Color get getwhiteblackcolor => isDark.value ? Colors.white : Colors.black;

  void toggleDarkMode() {
    isDark.value = !isDark.value;
    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool("setIsDark", isDark.value);
    });
  }

  void loadDarkModePreference() async {
    final prefs = await SharedPreferences.getInstance();
    bool? previousState = prefs.getBool("setIsDark");
    isDark.value = previousState ?? false;
  }
}

class DetailsViewAll extends StatefulWidget {
  const DetailsViewAll({super.key});

  @override
  State<DetailsViewAll> createState() => _DetailsViewAllState();
}

class _DetailsViewAllState extends State<DetailsViewAll> with TickerProviderStateMixin {
  late TabController _tabController;
  final ColorController colorController = Get.put(ColorController());

  @override
  void initState() {
    _tabController = TabController(length: 4, vsync: this);
    colorController.loadDarkModePreference();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorController.getbgcolor,
      appBar: AppBar(
        backgroundColor: colorController.getbgcolor,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Get.back();
          },
          child: Container(
            height: 40,
            width: 40,
            padding: EdgeInsets.all(12),
            child: Image.asset(
              "assets/back.png",
              color: colorController.getwhiteblackcolor,
            ),
          ),
        ),
        title: Text(
          "Back to car details",
          style: TextStyle(
            fontFamily: FontFamily.europaBold,
            fontSize: 15,
            color: colorController.getwhiteblackcolor,
          ),
        ),
      ),
      body: SizedBox(
        height: Get.size.height,
        width: Get.size.width,
        child: Column(
          children: [
            Container(
              color: colorController.getbgcolor,
              height: 50,
              child: TabBar(
                indicatorColor: onbordingBlue,
                controller: _tabController,
                unselectedLabelColor: colorController.getwhiteblackcolor,
                indicatorSize: TabBarIndicatorSize.label,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontFamily: FontFamily.europaBold,
                  fontSize: 15,
                ),
                indicator: MD2Indicator(
                  indicatorSize: MD2IndicatorSize.full,
                  indicatorHeight: 5,
                  indicatorColor: onbordingBlue,
                ),
                labelColor: onbordingBlue,
                tabs: [
                  Tab(
                    child: Text(
                      "Exterior".tr,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: FontFamily.europaWoff,
                        fontSize: 14,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  Tab(
                    child: Text(
                      "Interior".tr,
                      style: TextStyle(
                        fontFamily: FontFamily.europaWoff,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Tab(
                    child: Text(
                      "Engine".tr,
                      style: TextStyle(
                        fontFamily: FontFamily.europaWoff,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Tab(
                    child: Text(
                      "Tyres".tr,
                      style: TextStyle(
                        fontFamily: FontFamily.europaWoff,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 5,
            ),
            Expanded(
              flex: 1,
              child: TabBarView(
                controller: _tabController,
                physics: NeverScrollableScrollPhysics(),
                children: [
                  exteriorWidget(),
                  exteriorWidget(),
                  exteriorWidget(),
                  exteriorWidget(),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  exteriorWidget() {
    return ListView.builder(
      itemCount: 5,
      shrinkWrap: true,
      itemBuilder: (context, index) {
        return Container(
          height: Get.size.height * 0.25,
          width: Get.size.width,
          margin: EdgeInsets.all(10),
          child: Image.asset(
            "assets/Image.png",
            fit: BoxFit.fill,
          ),
        );
      },
    );
  }
}

class MD2Indicator extends Decoration {
  final double indicatorHeight;
  final Color indicatorColor;
  final MD2IndicatorSize indicatorSize;

  const MD2Indicator({
    required this.indicatorHeight,
    required this.indicatorColor,
    required this.indicatorSize,
  });

  @override
  _MD2Painter createBoxPainter([VoidCallback? onChanged]) {
    return _MD2Painter(this, onChanged!);
  }
}

enum MD2IndicatorSize {
  tiny,
  normal,
  full,
}

class _MD2Painter extends BoxPainter {
  final MD2Indicator decoration;

  _MD2Painter(this.decoration, VoidCallback onChanged)
      : super(onChanged);

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    assert(configuration.size != null);

    Rect? rect;
    if (decoration.indicatorSize == MD2IndicatorSize.full) {
      rect = Offset(offset.dx,
              (configuration.size!.height - decoration.indicatorHeight)) &
          Size(configuration.size!.width, decoration.indicatorHeight);
    } else if (decoration.indicatorSize == MD2IndicatorSize.normal) {
      rect = Offset(offset.dx + 6,
              (configuration.size!.height - decoration.indicatorHeight)) &
          Size(configuration.size!.width - 12, decoration.indicatorHeight);
    } else if (decoration.indicatorSize == MD2IndicatorSize.tiny) {
      rect = Offset(offset.dx + configuration.size!.width / 2 - 8,
              (configuration.size!.height - decoration.indicatorHeight)) &
          Size(16, decoration.indicatorHeight);
    }

    final Paint paint = Paint();
    paint.color = decoration.indicatorColor;
    paint.style = PaintingStyle.fill;
    canvas.drawRRect(
        RRect.fromRectAndCorners(rect!,
            topRight: Radius.circular(8), topLeft: Radius.circular(8)),
        paint);
  }
}
