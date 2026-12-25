import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/language_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart'; 
import 'package:fuodz/consulting/api_services/get_service.dart';
import 'package:fuodz/consulting/api_services/urls.dart';
import 'package:fuodz/consulting/user/screens/category_screen.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';

import '../user/controllers/general_controller.dart';
import '../user/controllers/lawyer_main_categories_controller.dart';
import '../user/repositories/lawyer_main_categories_repo.dart';

class HomeCategoriesListWidget extends StatefulWidget {
  const HomeCategoriesListWidget({
    Key? key,
  }) : super(key: key);

  @override
  State<HomeCategoriesListWidget> createState() =>
      _HomeCategoriesListWidgetState();
}

class _HomeCategoriesListWidgetState extends State<HomeCategoriesListWidget> {
  @override
  void initState() {
    super.initState();
    getMethod(context, getLawyerMainCategoriesURL, null, false,
        getLawyerMainCategoriesRepo);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return GetBuilder<LawyerMainCategoriesController>(
          builder: (lawyerMainCategoriesController) {
        return !lawyerMainCategoriesController.lawyerMainCategoriesLoader
            ? Loader()
            : Column(
                children: [
                  AspectRatio(
                    aspectRatio: 4 / 1.3,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                      itemCount: 4,
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                      itemBuilder: (context, position) {
                        return GestureDetector(
                          onTap: (){
                            Get.to(()=>CategoryScreen());
                          },
                          child: CutCard(
                            painter: LanguageCard(), 
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                               
                                  Image.network(
                                    mediaUrl +'/assets/uploads/lawyers/main_categories/image/'+
                                        lawyerMainCategoriesController
                                            .getLawyerMainCategoriesModel
                                            .data![position]
                                            .icon,
                                    height: 30,
                                    color: PaintColor.textColor,
                                  ),
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width * 0.25,
                                    child: Center(
                                      child: Text(
                                        lawyerMainCategoriesController
                                            .getLawyerMainCategoriesModel
                                            .data![position]
                                            .name
                                            .toString(),
                                        textAlign: TextAlign.center,
                                        softWrap: true,
                                        maxLines: 2,
                                        style:TextStyle(color: PaintColor.textColor),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (context, position) {
                        return const SizedBox(width: 12);
                      },
                    ),
                  ),
                ],
              );
      });
    });
  }
}
