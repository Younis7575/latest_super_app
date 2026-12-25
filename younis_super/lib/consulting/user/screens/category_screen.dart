import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/consulting/user/screens/lawyers_by_category_screen.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';

import '../../api_services/get_service.dart';
import '../../api_services/urls.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../controllers/lawyer_main_categories_controller.dart';
import '../repositories/lawyer_main_categories_repo.dart';
import '../../widgets/category_expansion_tile_widget.dart';

class CategoryScreen extends StatefulWidget {
  CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final logic = Get.put(LawyerMainCategoriesController());
  TextEditingController searchTextController = TextEditingController();

  @override
  void initState() {
    super.initState();
    getMethod(context, getLawyerMainCategoriesURL, null, false,
        getLawyerMainCategoriesRepo);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(
      builder: (generalController) {
        return  
            GetBuilder<LawyerMainCategoriesController>(
              builder: (lawyerMainCategoriesController) {
                return Scaffold(
                   backgroundColor: PaintColor.bgColor,
                  body:  
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 18, 0, 0),
                        child: Column(
                          children: [ 
                            !lawyerMainCategoriesController.lawyerMainCategoriesLoader
                                ? Loader()
                                : Expanded(
                                    child: ListView.builder(
                                      scrollDirection: Axis.vertical,
                                      shrinkWrap: true,
                                      itemCount: lawyerMainCategoriesController
                                          .getLawyerMainCategoriesModel.data!.length,
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      itemBuilder: (context, index) {
                                        return CategoryExpansionTileWidget(
                                          categoryTitle: lawyerMainCategoriesController
                                              .getLawyerMainCategoriesModel
                                              .data![index]
                                              .name
                                              .toString(),
                                          categoryIcon: 
                                              lawyerMainCategoriesController
                                                  .getLawyerMainCategoriesModel
                                                  .data![index]
                                                  .icon,
                                          subCategoryTile: ListView(
                                            shrinkWrap: true,
                                            scrollDirection: Axis.vertical,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            children: List.generate(
                                              lawyerMainCategoriesController
                                                  .getLawyerMainCategoriesModel
                                                  .data![index]
                                                  .categories!
                                                  .length,
                                              (index1) {
                                                return Container(
                                                  color: Colors.transparent,
                                                  child: ListTile(
                                                    onTap: () {
                                                      // Check if data is available before accessing it
                                                      if (lawyerMainCategoriesController
                                                                  .getLawyerMainCategoriesModel
                                                                  .data !=
                                                              null &&
                                                          index <
                                                              lawyerMainCategoriesController
                                                                  .getLawyerMainCategoriesModel
                                                                  .data!
                                                                  .length &&
                                                          index1 <
                                                              lawyerMainCategoriesController
                                                                  .getLawyerMainCategoriesModel
                                                                  .data![index]
                                                                  .categories!
                                                                  .length) {
                                                        // Extract category data
                                                        var category =
                                                            lawyerMainCategoriesController
                                                                .getLawyerMainCategoriesModel
                                                                .data![index]
                                                                .categories![index1];
                                  
                                                        // Navigate to LawyersByCategoryScreen with parameters
                                                        Get.to(() =>
                                                            LawyersByCategoryScreen(
                                                              categorySlug:
                                                                  category.slug!,
                                                              categoryName:
                                                                  category.name!,
                                                            ));
                                                      } else {
                                                        // Handle error condition, such as data not available or index out of range
                                                        print(
                                                            "Error: Unable to navigate. Invalid index or missing data.");
                                                      }
                                                    },
                                  
                                                    // onTap: () {
                                                    //   Get.to(
                                                    //       LawyersByCategoryScreen,
                                                    //       parameters: {
                                                    //         "categorySlug":
                                                    //             "${lawyerMainCategoriesController.getLawyerMainCategoriesModel.data![index].categories![index1].slug}",
                                                    //         "categoryName":
                                                    //             "${lawyerMainCategoriesController.getLawyerMainCategoriesModel.data![index].categories![index1].name}"
                                                    //       }
                                                    //       );
                                                    //   // Get.to(
                                                    //   //   () => LawyersByCategoryScreen(
                                                    //   //       categorySlug:
                                                    //   //           "${lawyerMainCategoriesController.getLawyerMainCategoriesModel.data![index].categories![index1].slug}",
                                                    //   //       categoryName:
                                                    //   //           "${lawyerMainCategoriesController.getLawyerMainCategoriesModel.data![index].categories![index1].name}"),
                                                    //   // );
                                                    // },
                                                    leading: Container(
                                                      margin: const EdgeInsets.fromLTRB(
                                                          8, 0, 28, 0),
                                                      height: 8,
                                                      width: 8,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        color: AppColor.shimmerBaseColor,
                                                      ),
                                                    ),
                                                    title: Text(
                                                      "${lawyerMainCategoriesController.getLawyerMainCategoriesModel.data![index].categories![index1].name}",
                                                      style:TextStyle(color:PaintColor.textColor,)
                                                    ),
                                                    dense: true,
                                                    horizontalTitleGap: 0,
                                                    contentPadding:
                                                        const EdgeInsetsDirectional
                                                            .fromSTEB(20, 8, 20, 8),
                                                    minLeadingWidth: 0,
                                                    minVerticalPadding: 0,
                                                    visualDensity: const VisualDensity(
                                                        horizontal: -4, vertical: -4),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                          ],
                        ),
                      ),
                   
                );
              },
            );
          
      },
    );
  }
}
