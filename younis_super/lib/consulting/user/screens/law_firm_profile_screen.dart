import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/consulting/user/controllers/lawyer_appointment_types_controller.dart';
import 'package:fuodz/consulting/user/screens/lawyer_profile_screen.dart';
import 'package:get/get.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../api_services/urls.dart';
import '../../config/app_colors.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../controllers/law_firm_reviews_controller.dart';
import '../../widgets/appbar_widget.dart';

import '../../widgets/law_firm_reviews_list_widget.dart';

class LawFirmProfileScreen extends StatefulWidget {
  LawFirmProfileScreen();

  @override
  State<LawFirmProfileScreen> createState() => _LawFirmProfileScreenState();
}

class _LawFirmProfileScreenState extends State<LawFirmProfileScreen> {
  final logic = Get.put(LawFirmReviewsController());
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return Scaffold(
        backgroundColor: PaintColor.bgColor,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: AppBarWidget(
            richTextSpan: TextSpan(
              text: 'Law Firm Profile',
              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color, fontSize: 14),
              children: <TextSpan>[],
            ),
            leadingIcon: Icons.arrow_left,
            leadingOnTap: () {
              Get.back();
            },
          ),
        ),
        body: 
            SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CutCard(
                      painter: CustomLawyerCard(), 
                      child: Padding(
                        padding: const EdgeInsets.all(60),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                generalController.selectedLawFirmForView.image !=
                                        null
                                    ? Image(
                                        image: NetworkImage(
                                          "$mediaUrl/assets/uploads/Law_firm/image/${generalController.selectedLawFirmForView.image}",
                                        ),
                                        height: 150.h,
                                      )
                                    : Image(
                                        image: const AssetImage(
                                            'assets/images/lawyer-image.png'),
                                        height: 150.h,
                                      ),
                                const SizedBox(
                                  width: 12,
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        // "Jhon Doe",
                                        generalController
                                            .selectedLawFirmForView.name
                                            .toString(),
                                        textAlign: TextAlign.start,
                                        style:TextStyle(color: PaintColor.textColor),
                                      ),
                                      const SizedBox(
                                        height: 4,
                                      ),
                                      SizedBox(
                                        height: 20,
                                        child: ListView(
                                          shrinkWrap: true,
                                          scrollDirection: Axis.horizontal,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          children: List.generate(
                                              generalController
                                                  .selectedLawFirmForView
                                                  .lawFirmCategories!
                                                  .length, (index1) {
                                            return Text(
                                              "${generalController.selectedLawFirmForView.lawFirmCategories![index1].name} | ",
                                              // "Category",
                                              textAlign: TextAlign.start,
                                             style:TextStyle(color:PaintColor.textColor),
                                            );
                                          }),
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 8,
                                      ),
                                      // const Text(
                                      //   'LLB | Master of Dispute Resolution | Master of Legal Studies | Master of Laws',
                                      //   textAlign: TextAlign.start,
                                      //   style: AppTextStyles.bodyTextStyle6,
                                      // ),
                                      const SizedBox(
                                        height: 8,
                                      ),
                                      Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          RatingBar.builder(
                                            // initialRating: generalController
                                            //     .selectedLawFirmsForView.rating!
                                            //     .toDouble(),
                                            initialRating: (generalController
                                                        .selectedLawFirmForView
                                                        .rating ??
                                                    0)
                                                .toDouble(),
                                            minRating: 1,
                                            itemSize: 15.h,
                                            direction: Axis.horizontal,
                                            allowHalfRating: true,
                                            itemCount: 5,
                                            ignoreGestures: true,
                                            itemPadding: const EdgeInsets.symmetric(
                                                horizontal: 0.0),
                                            itemBuilder: (context, _) => const Icon(
                                              Icons.star,
                                              color: Colors.amber,
                                            ),
                                            onRatingUpdate: (double value) {},
                                          ),
                                          SizedBox(width: 5.0),
                                          Text(
                                            // '4.5',
                                            "(${generalController.selectedLawFirmForView.rating!})",
                                            textAlign: TextAlign.start,
                                            style:TextStyle(color:PaintColor.textColor),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 8,
                                      ),
                                      Text(
                                        // 'User Name',
                                        "${generalController.selectedLawFirmForView.userName}",
                                        textAlign: TextAlign.start,
                                        style:TextStyle(color:PaintColor.textColor),
                                      ),
                                      const SizedBox(
                                        height: 8,
                                      ),
                                      Row(
                                        children: [
                                          GestureDetector(
                                              onTap: () async {
                                                await launchUrl(Uri.parse(
                                                    "https://flutter.dev"));
                                              },
                                              child: Icon(Icons.facebook)),
                                          const SizedBox(
                                            width: 10,
                                          ),
                                          Image.asset(
                                              "assets/icons/🦆 icon _Instagram_.png"),
                                          const SizedBox(
                                            width: 10,
                                          ),
                                          Image.asset(
                                              "assets/icons/🦆 icon _Twitter_.png"),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          "Associated Lawyers",
                         style:TextStyle(color: Theme.of(context).textTheme.bodySmall!.color),
                        ),
                      ],
                    ),
                  ),
                  generalController
                          .selectedLawFirmForView.lawFirmLawyers!.isNotEmpty
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AspectRatio(
                              aspectRatio: 3 / 1.69,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                shrinkWrap: true,
                                itemCount: generalController
                                    .selectedLawFirmForView
                                    .lawFirmLawyers!
                                    .length,
                                padding:
                                    const EdgeInsets.fromLTRB(18, 0, 18, 0),
                                itemBuilder: (context, index) {
                                  return GestureDetector(
                                    onTap: () {
                                      generalController
                                          .updateSelectedLawyerForView(
                                              generalController
                                                  .selectedLawFirmForView
                                                  .lawFirmLawyers![index]);

                                      // Get.toNamed(PageRoutes.lawyerProfileScreen);
                                      // Get.put(()=>GeneralController());
                                      // Get.to(() =>  LawyerProfileScreen());

                                      Get.put(() =>
                                          LawyerAppointmentTypesController());
                                      Get.to(() => LawyerUserProfileScreen());
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        generalController
                                                    .selectedLawFirmForView
                                                    .lawFirmLawyers![index]
                                                    .image !=
                                                null
                                            ? Image(
                                                image: NetworkImage(
                                                    "$mediaUrl${generalController.selectedLawFirmForView.lawFirmLawyers![index].image}"),
                                                height: 150.h,
                                              )
                                            : Icon(Icons.event),
                                        const SizedBox(height: 12),
                                        Text(
                                          generalController
                                              .selectedLawFirmForView
                                              .lawFirmLawyers![index]
                                              .name!,
                                         style:TextStyle(color: Theme.of(context).textTheme.bodySmall!.color),
                                        ),
                                        const SizedBox(height: 6),
                                        SizedBox(
                                          height: 20,
                                          child: ListView(
                                            shrinkWrap: true,
                                            scrollDirection: Axis.horizontal,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            children: List.generate(
                                                generalController
                                                    .selectedLawFirmForView
                                                    .lawFirmLawyers![index]
                                                    .lawyerCategories!
                                                    .length, (index1) {
                                              return Text(
                                                generalController
                                                        .selectedLawFirmForView
                                                        .lawFirmLawyers![index]
                                                        .lawyerCategories!
                                                        .isNotEmpty
                                                    ? "${generalController.selectedLawFirmForView.lawFirmLawyers![index].lawyerCategories![index1].name} | "
                                                    : "",
                                                // "Category",
                                                textAlign: TextAlign.start,
                                               style:TextStyle(color: Theme.of(context).textTheme.bodySmall!.color),
                                              );
                                            }),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                separatorBuilder: (context, position) {
                                  return SizedBox(width: 18.0);
                                },
                              ),
                            ),
                          ],
                        )
                      : Text(
                          "No Data Found",
                          style: AppTextStyle.head1TextStyle(context),
                        ),
                  DefaultTabController(
                      length: 2, // length of tabs
                      initialIndex: 0,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Theme(
                              data: ThemeData().copyWith(
                                  dividerColor: AppColors.primaryColor),
                              child: TabBar(
                                labelColor: AppColor.shimmerBaseColor,
                                unselectedLabelColor: Colors.white60,
                                // dividerColor: AppColors.primaryColor,
                                padding: const EdgeInsets.fromLTRB(0, 6, 0, 6),
                                indicatorPadding:
                                    const EdgeInsets.fromLTRB(7, 4, 7, 4),
                                labelStyle:
                                    TextStyle(color: AppColor.shimmerBaseColor),
                                unselectedLabelStyle:
                                    AppTextStyle.head7TextStyle(context),
                                indicator: BoxDecoration(
                                  color: AppColor.primaryColor,
                                  borderRadius: BorderRadius.zero,
                                ),
                                indicatorSize: TabBarIndicatorSize.tab,
                                tabs: const [
                                  Tab(text: 'About'),
                                  Tab(text: 'Reviews'),
                                ],
                              ),
                            ),
                            Container(
                                height: 400,
                                decoration: const BoxDecoration(),
                                child: TabBarView(children: <Widget>[
                                  // About
                                  Container(
                                    padding: const EdgeInsets.fromLTRB(
                                        18, 12, 18, 18),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'About ${generalController.selectedLawFirmForView.name}',
                                          style: AppTextStyle.head5TextStyle(
                                              context),
                                        ),
                                        const SizedBox(height: 14),
                                        Text(
                                          '${generalController.selectedLawFirmForView.description}',
                                          style: AppTextStyle.head3TextStyle(
                                              context),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Reviews
                                  LawFirmReviewsListWidget(
                                    lawFirmReviewsSlug:
                                        '${generalController.selectedLawFirmForView.userName}',
                                  ),
                                ]))
                          ])),
                ],
              ),
            ),
         
      );
    });
  }
}
