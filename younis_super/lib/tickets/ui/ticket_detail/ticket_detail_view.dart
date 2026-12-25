import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fuodz/constants/app_images.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_buttons.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/driver/widgets/busy_indicator.dart';
import 'package:fuodz/tickets/models/Movies.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/tickets/ui/dashboard/ticket_dashboard_controller.dart';
import 'package:fuodz/tickets/ui/ticket_detail/ticket_detail_controller.dart';
import 'package:fuodz/tickets/ui/ticket_selection/ticket_selection_binding.dart';
import 'package:fuodz/tickets/ui/ticket_selection/ticket_selection_view.dart';
import 'package:fuodz/tickets/ui/tickte_widget/like_button.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../betting/app/components/my_widgets_animator.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_text_styles.dart';

class TicketDetailScreen extends StatefulWidget {
  final Movies movie;
  TicketDetailScreen({required this.movie});

  @override
  _TicketDetailScreenState createState() => _TicketDetailScreenState();
}

getCurrentDate(int i) {
  var now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day + i);
  return DateFormat('dd').format(today);
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final BoxDecoration kRoundedFadedBorder = BoxDecoration(
      border: Border.all(color: Colors.white54, width: .5),
      borderRadius: BorderRadius.circular(15.0));
  final LikeButtonController controller = Get.put(LikeButtonController());

  List<String> savedWords = [];
  List<String> koltukIds = [];
  int fiyat = 0;
  int selectedIndex = 0;
  int selectedIndex2 = 0;
  List<String> sessions = ["11:00", "14.30", "18:00", "21:00", "23:30"];
  String selectedSession = '';

  @override
  Widget build(BuildContext context) {
    // final Rx<Color> likeButtonColor = Colors.grey.obs;
    return Scaffold(
        backgroundColor: PaintColor.bgColor,
        body: GetBuilder<TicketDetailController>(
          init: TicketDetailController(),
          builder: (logic) {
            return MyWidgetsAnimator(
              apiCallStatus: logic.apiCallStatus,
              loadingWidget: () {
                return Scaffold(
                  backgroundColor: PaintColor.bgColor,
                  body: Center(child: Text('Loading Data')),
                );
              },
              errorWidget: () {
                return Scaffold(
                  backgroundColor: PaintColor.bgColor,
                  body: Center(child: Text('Loading Data')),
                );
              },
              successWidget: () {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          height: Get.height * .3,
                          width: Get.width,
                          decoration: BoxDecoration(),
                          child: Image.network(
                            widget.movie.image,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            widget.movie.name,
                            style: AppTextStyle.head1TextStyle(context),
                          ),
                        ),
                        SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            widget.movie.detail,
                            style: AppTextStyle.head5TextStyle(context),
                          ),
                        ),
                        SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              child: Text(
                                "Duration: ${widget.movie.duration}",
                                style: AppTextStyle.head2TextStyle(context),
                              ),
                            ),
                            SizedBox(height: 10),
                            Obx(() => Padding(
                              padding: const EdgeInsets.only(left: 100),
                              child: IconButton(
                                    icon: Icon(Icons.favorite),
                                    color: controller.likeButtonColor.value,
                                    onPressed: () {
                                      controller.likeButtonColor.value =
                                          controller.likeButtonColor.value ==
                                                  Colors.red
                                              ? Colors.grey
                                              : Colors.red;
                                    },
                                  ),
                            )),
                            // Padding(
                            //     padding: const EdgeInsets.only(left: 100),
                            //     child: IconButton(
                            //       icon: Icon(Icons.favorite),
                            //       color: likeButtonColor.value,
                            //       onPressed: () {
                            //         likeButtonColor.value =
                            //             likeButtonColor.value == Colors.red
                            //                 ? Colors.grey
                            //                 : Colors.red;
                            //       },
                            //     )),
                            SizedBox(height: 10),
                          ],
                        ),
                        Center(
                          child: SuperButton(
                            title: 'Book Now',
                            onPressed: () {
                              Get.to(
                                  () => TicketSelectionScreen(
                                      movie: widget.movie),
                                  binding: TicketSelectionBinding());
                            },
                          ),
                        ),
                        Text(
                          "Popular Movies",
                          style: AppTextStyle.head1TextStyle(context),
                        ),
                        SizedBox(height: 10),
                        GetBuilder<TicketDashboardController>(
                            init: TicketDashboardController(),
                            builder: (logic) {
                              return Container(
                                height: 300,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: logic.popularMovies!.length,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    return GestureDetector(
                                      onTap: () {},
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: CutCard(
                                          painter: SquareCard(),
                                          child: Padding(
                                            padding: const EdgeInsets.all(20),
                                            child: Column(
                                              children: [
                                                CachedNetworkImage(
                                                  imageUrl: logic
                                                      .popularMovies![index]
                                                      .image,
                                                  height: 150,
                                                  width: 100,
                                                  progressIndicatorBuilder:
                                                      (context, url, progress) {
                                                    return BusyIndicator();
                                                  },
                                                  errorWidget: (context, imageUrl,
                                                      progress) {
                                                    return Image.asset(
                                                      AppImages.user,
                                                    );
                                                  },
                                                  fit: BoxFit.cover,
                                                ),
                                                SizedBox(height: 20),
                                                Text(
                                                  logic
                                                      .popularMovies![index].name,
                                                  style:
                                                      AppTextStyle.head5TextStyle(
                                                          context),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            }),
                        SizedBox(
                          height: 30,
                        ),
                      ],
                    ),
                    Positioned(
                      top: 16, // Adjust the top position as needed
                      left: 16, // Adjust the left position as needed
                      child: IconButton(
                        icon: Icon(Icons.arrow_back,
                            color: AppColor.shimmerBaseColor),
                        onPressed: () {
                          Get.back();
                        },
                      ),
                    )
                  ],
                );
              },
            );
          },
        ));
  }
}
