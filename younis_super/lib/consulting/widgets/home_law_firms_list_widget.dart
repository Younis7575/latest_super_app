import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart'; 
import 'package:fuodz/constants/ui_data/language_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/consulting/user/controllers/law_firm_reviews_controller.dart';
import 'package:fuodz/consulting/user/screens/law_firm_profile_screen.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';
import 'package:fuodz/consulting/user/controllers/all_law_firms_controller.dart';

import 'package:fuodz/consulting/api_services/urls.dart'; 
import '../user/controllers/general_controller.dart';

class HomeLawFirmsListWidget extends StatefulWidget {
  const HomeLawFirmsListWidget({
    Key? key,
  }) : super(key: key);

  @override
  _HomeLawFirmsListWidgetState createState() => _HomeLawFirmsListWidgetState();
}

class _HomeLawFirmsListWidgetState extends State<HomeLawFirmsListWidget> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return GetBuilder<AllLawFirmsController>(
          builder: (allLawFirmsController) {
        return !allLawFirmsController.allLawFirmsLoader
            ? Loader()
            : allLawFirmsController.getAllLawFirmsModel.data!.data!.isNotEmpty
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 3 / 1.2,
                        child: SizedBox.expand(
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            shrinkWrap: true,
                            itemCount: allLawFirmsController
                                .getAllLawFirmsModel.data!.data!.length,
                            padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                            itemBuilder: (context, index) {
                              return CutCard(
                                painter: SquareCard(), 
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: GestureDetector(
                                    onTap: () {
                                      generalController
                                          .updateSelectedLawFirmForView(
                                              allLawFirmsController
                                                  .getAllLawFirmsModel
                                                  .data!
                                                  .data![index]);
                                      Get.put(() => LawFirmReviewsController());
                                      Get.to(() => LawFirmProfileScreen());
                                    },
                                    child: allLawFirmsController
                                                .getAllLawFirmsModel
                                                .data!
                                                .data![index]
                                                .image
                                                .toString !=
                                            'null'
                                        ? Image(
                                            image: NetworkImage(
                                                "$mediaUrl/assets/uploads/Law_firm/image/${allLawFirmsController.getAllLawFirmsModel.data!.data![index].image}"),
                                            height: 100,
                                            width: 100,
                                          )
                                        : Icon(Icons.event),
                                  ),
                                ),
                              );
                            },
                            separatorBuilder: (context, position) {
                              return SizedBox(width: 18);
                            },
                          ),
                        ),
                      ),
                    ],
                  )
                : SizedBox(
                    child: Center(
                      child: Text(
                        "No Data Found",
                        style:TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                      ),
                    ),
                  );
      });
    });
  }
}
