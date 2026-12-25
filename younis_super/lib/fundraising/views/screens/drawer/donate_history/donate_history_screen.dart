import 'package:fuodz/constants/api.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/fundraising/backend/utils/custom_loading_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fuodz/fundraising/controller/donation/donation_history_controller.dart';
import 'package:fuodz/fundraising/utils/strings.dart';
import 'package:fuodz/fundraising/widgets/others/custom_appbar.dart';
import 'package:fuodz/fundraising/utils/dimensions.dart';
import 'package:fuodz/fundraising/utils/size.dart';
import 'package:intl/intl.dart';


class DonateHistoryScreen extends StatefulWidget {
  DonateHistoryScreen({Key? key}) : super(key: key);

  @override
  State<DonateHistoryScreen> createState() => _DonateHistoryScreenState();
}

class _DonateHistoryScreenState extends State<DonateHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: CustomAppBar(Strings.donateHistory),
      body: GetBuilder<DonationHistoryController>(
        init: DonationHistoryController(),
        builder: (controller) {
          return controller.isLoading
              ? CustomLoadingAPI()
              : RefreshIndicator(
            color: Colors.white,
            strokeWidth: 2.5,
            onRefresh: () async {
              await controller.donateHistoryGet();
            },
            child: _bodyWidget(context, controller),
          );
        },
      ),
    );
  }

  _bodyWidget(BuildContext context, DonationHistoryController controller) {
    // Handling the null or empty case safely
    if (controller.donationHistoryModel == null || controller.donationHistoryModel!.data.donationHistories.isEmpty) {
      return Center(
        child: Container(
          alignment: Alignment.center,
          child: Text(Strings.noHistoryYet.tr),
        ),
      );
    }

    var data = controller.donationHistoryModel!.data.donationHistories;
    var imgPath = controller.donationHistoryModel!.data.imagePath;

    return ListView.builder(
      physics: BouncingScrollPhysics(),
      itemCount: data.length,
      itemBuilder: (BuildContext context, int index) {
        return _donateHistoryWidget(
          subTitle: data[index].desc,
          img: "${Api.baseUrl}/$imgPath/${data[index].image}",
          title: data[index].title,
          date: DateFormat("d MMM y").format(data[index].createdAt).toString(),
          amount: "${data[index].amount} ${data[index].currency}",
        );
      },
    );
  }

  _donateHistoryWidget({
    required String img,
    required String title,
    required String subTitle,
    required String date,
    required String amount,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: CustomOutline(
        child: Container(
          height: 95,
          width: 340,
          margin: EdgeInsets.symmetric(
            vertical: Dimensions.defaultPaddingSize * 0.2,
            horizontal: Dimensions.defaultPaddingSize * 0.5,
          ),
          padding: EdgeInsets.all(4),
          child: Row(
            crossAxisAlignment: crossStart,
            mainAxisAlignment: mainSpaceBet,
            children: [
              Expanded(
                flex: 2,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Dimensions.radius),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Dimensions.radius),
                      image: DecorationImage(
                        image: NetworkImage(img),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
              addHorizontalSpace(Dimensions.widthSize),
              Expanded(
                flex: 6,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: Dimensions.defaultPaddingSize * 0.1),
                  child: Column(
                    crossAxisAlignment: crossStart,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.start,
                        style: GoogleFonts.inter(
                          fontSize: Dimensions.extraSmallTextSize,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).textTheme.bodyLarge!.color,
                        ),
                      ),
                      addVerticalSpace(Dimensions.heightSize),
                      Text(
                        subTitle,
                        maxLines: 3,
                        textAlign: TextAlign.start,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: Dimensions.smallestTextSize,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: Dimensions.defaultPaddingSize * 0.2),
                  child: Column(
                    mainAxisAlignment: mainSpaceBet,
                    children: [
                      Text(date,
                          textAlign: TextAlign.end,
                          style: GoogleFonts.inter(
                            color: Theme.of(context).textTheme.bodySmall!.color,
                            fontSize: Dimensions.extraSmallestTextSize * 0.9,
                            fontWeight: FontWeight.w600,
                          )),
                      Text(
                        amount,
                        textAlign: TextAlign.start,
                        style: GoogleFonts.inter(
                          color: AppColor.primaryColor,
                          fontSize: Dimensions.smallTextSize,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

