import 'package:fuodz/astrology/controllers/astrology_controller.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/astrology/views/details_page.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:get/get.dart';
import '../models/sunSign.dart';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';

class AstrologyHomePage extends StatefulWidget {
  const AstrologyHomePage({Key? key}) : super(key: key);

  @override
  State<AstrologyHomePage> createState() => _AstrologyHomePageState();
}

class _AstrologyHomePageState extends State<AstrologyHomePage> {
  List<SunSign> search = [];
  bool isCollapsed = true;
  @override
  void initState() {
    super.initState();
    search = sunSignList;
  }

  final AstrologyController astrologyController =
      Get.put(AstrologyController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        centerTitle: true,
        title: Text(
          "What is your Sun sign ?",
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: CustomPaint(
              painter: CustomSuperForm(),
              child: TextField(
                decoration: InputDecoration(
                  isCollapsed: isCollapsed,
              
                  prefixIcon: Container(
                    width: 24,  
                    height: 24,
                    padding: EdgeInsets.all(4),
                    child:Image.asset(gifpath.search1,
                      fit: BoxFit.contain,
                    ),
                  ),
              
                  counter: (search.length != sunSignList.length)
                      ? Text("${search.length}/${sunSignList.length}")
                      : null,
                  label: Text(
                    "Search",
                    style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color),
                  ),
                  hintText: "Search your sun sign",
                  hintStyle: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color),
                  border: InputBorder.none
                ),
                onTap: () {
                  isCollapsed = false;
                  setState(() {});
                },
                onSubmitted: (_) {
                  isCollapsed = true;
                  setState(() {});
                },
                onChanged: (val) {
                  search = [];
                  if (val.isEmpty) {
                    search = sunSignList;
                  } else {
                    search = sunSignList
                        .where((element) => element.name
                            .toLowerCase()
                            .contains(val.toLowerCase()))
                        .toList();
                  }
                  setState(() {});
                },
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: search.length,
              itemBuilder: (context, i) {
                return Container(
                  margin:
                      const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.zero,
                    onTap: () async {
                      astrologyController.addSunShine(
                          sunSign: search[i].name, image: search[i].image);
                      astrologyController.getAstrology(search[i].name, "today");
                      Get.to(() => SunSignDetailsPage());
                    },
                    child: CustomOutline( 
                      child: Container(
                        padding: const EdgeInsets.only(
                            left: 40, top: 20, bottom: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.zero, 
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              search[i].image,
                              height: 50,
                            ),
                            const SizedBox(width: 15),
                            Text(
                              search[i].name,
                              style:
                                  TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
