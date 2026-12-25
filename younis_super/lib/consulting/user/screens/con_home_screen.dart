import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/consulting/user/controllers/all_law_firms_controller.dart';
import 'package:fuodz/consulting/user/screens/law_firms_screen.dart';
import 'package:fuodz/consulting/widgets/home_all_lawyers_list_widget.dart';
import 'package:fuodz/consulting/widgets/home_featured_lawyers_list_widget.dart';
import 'package:fuodz/consulting/widgets/home_top_rated_lawyers_list_widget.dart';
import 'package:get/get.dart';
import 'package:fuodz/consulting/widgets/home_banner_slider_widget.dart';
import '../../config/app_text_styles.dart';
import '../../widgets/home_categories_list_widget.dart';
import '../../widgets/home_law_firms_list_widget.dart';



class ConsultingHomeScreen extends StatefulWidget {
  const ConsultingHomeScreen({super.key});

  @override
  State<ConsultingHomeScreen> createState() => _ConsultingHomeScreenState();
}

class _ConsultingHomeScreenState extends State<ConsultingHomeScreen> {
  int isLawyerListSelected = 0;
  TextEditingController searchTextController = TextEditingController();
  var isLoading = true;

  @override
  void initState() {
    super.initState();
    isLoading = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 12, 0, 30),
                    child: HomeBannerSliderWidget(),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          "Categories",
                          style: TextStyle(color: Theme.of(context).textTheme. bodyLarge!.color),
                        ),
                      ],
                    ),
                  ),
                  HomeCategoriesListWidget(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          "Qualified Lawyers",
                          // style: AppTextStyle.head5TextStyle(context),
                           style: TextStyle(
                                      color: Theme.of(context).textTheme. bodyLarge!.color,
                                      fontSize: 8),
                               
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  isLawyerListSelected = 0;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(6, 2, 6, 2),
                                decoration: BoxDecoration(
                                    color: isLawyerListSelected == 0
                                        ? Theme.of(context).primaryColor
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.zero),
                                child: Text(
                                  "All",
                                  style: TextStyle(
                                      color: PaintColor.textColor,
                                      fontSize: 8),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  isLawyerListSelected = 1;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(6, 2, 6, 2),
                                decoration: BoxDecoration(
                                    color: isLawyerListSelected == 1
                                        ? Theme.of(context).primaryColor
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.zero),
                                child: Text(
                                  "Top Rated",
                                  style: TextStyle(
                                      color: AppColor.shimmerBaseColor,
                                      fontSize: 8),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  isLawyerListSelected = 2;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(6, 2, 6, 2),
                                decoration: BoxDecoration(
                                    color: isLawyerListSelected == 2
                                        ? Theme.of(context).primaryColor
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.zero),
                                child: Text(
                                  "Featured",
                                  style: TextStyle(
                                      color: AppColor.shimmerBaseColor,
                                      fontSize: 8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (isLawyerListSelected == 0)
                    const HomeAllLawyersListWidget()
                  else if (isLawyerListSelected == 1)
                    const HomeTopRatedLawyersListWidget()
                  else if (isLawyerListSelected == 2)
                    const HomeFeaturedLawyersListWidget()
                  else
                    const SizedBox(
                      child: Center(
                        child: Text(
                          "No Data Found",
                          style: AppTextStyles.bodyTextStyle2,
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          "Law Firms",
                          style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color,)
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.put(() => AllLawFirmsController());
                            Get.to(() => LawFirmsScreen());
                          },
                          child: Text(
                            "All",
                            style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color,)
                          ),
                        ),
                      ],
                    ),
                  ),
                  const HomeLawFirmsListWidget(),
                  SizedBox(height: 20,)
                ],
              ),
            ),
    );
  }
}

