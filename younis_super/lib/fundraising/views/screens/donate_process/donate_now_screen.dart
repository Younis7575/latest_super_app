import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/fundraising/backend/utils/custom_loading_api.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../constants/app_text_styles.dart';
import '../../../controller/donation/donation_controller.dart';
import '../../../utils/custom_color.dart';
import '../../../utils/dimensions.dart';
import '../../../utils/size.dart';
import '../../../utils/strings.dart';
import '../../../widgets/buttons/primary_button_widget.dart';
import '../../../widgets/buttons/select_amount_button_widget.dart';
import '../../../widgets/inputs/input_field_widget.dart';
import '../../../widgets/others/custom_appbar.dart';

class DonateNowScreen extends StatelessWidget {
  DonateNowScreen({Key? key}) : super(key: key);
  final controller = Get.put(DonationController());

  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: CustomAppBar(centerTitle: true, Strings.donateNow),
      body: Obx(
        () => controller.isLoading ? CustomLoadingAPI() : _bodyWidget(context),
      ),
    );
  }

  _bodyWidget(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: ListView(
        physics: BouncingScrollPhysics(),
        children: [
          Container(
            margin: EdgeInsets.symmetric(
              horizontal: Dimensions.marginSize * 0.7,
              vertical: Dimensions.marginSize,
            ),
            padding: EdgeInsets.symmetric(
                horizontal: Dimensions.defaultPaddingSize * 0.6),
            decoration: BoxDecoration(borderRadius: BorderRadius.zero),
            child: Column(
              children: [
                _selectAmountWidget(context),
                _selectGateWayWidget(context),
                _donateNowButtonWidget(context),
              ],
            ),
          ),
        ],
      ),
    );
  }
 
 _selectAmountWidget(BuildContext context) {
  final amounts = [10, 20, 30, 40, 50, 60, 70, 80, 90];

  return Column(
    crossAxisAlignment: crossStart,
    children: [
      _textWidget(Strings.selectAmount),
      GridView.builder(
        shrinkWrap: true, // Ensures the GridView takes only necessary space
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, // Number of columns (3 for a 9-cell grid)
          crossAxisSpacing: Dimensions.widthSize, // Horizontal spacing
          mainAxisSpacing: Dimensions.heightSize, // Vertical spacing
          childAspectRatio: 2.5, // Adjust for button size
        ),
        itemCount: amounts.length,
        itemBuilder: (context, index) {
          final amount = amounts[index];
          return SelectAmountButtonWidget(
            title: '${amount}.00 USD',
            value: index + 1,
            groupValue: controller.selectAmount.value,
            onChanged: (int? value) {
              controller.selectAmount.value = value!;
              controller.isEnterAmount.value = false;
              controller.enterAmountController.text = '${amount}.00';
            },
          );
        },
      ),
      addVerticalSpace(Dimensions.heightSize),
      Text(
        Strings.enterAmount,
        style: TextStyle(
          color: Theme.of(context).textTheme.bodyMedium!.color,
        ),
      ),
      addVerticalSpace(Dimensions.heightSize * 0.2),
      Form(
        key: formKey,
        child: InputFieldWidget(
          keyboardTypeC: TextInputType.number,
          controller: controller.enterAmountController,
          hint: Strings.enterAmount,
        ),
      ),
      addVerticalSpace(Dimensions.heightSize * 1.5),
    ],
  );
}

  // _selectAmountWidget(BuildContext context) {
  //   return Column(
  //     crossAxisAlignment: crossStart,
  //     children: [
  //       _textWidget(Strings.selectAmount),
  //       Row(
  //         children: [
  //           Expanded(
  //             child: SelectAmountButtonWidget(
  //               title: '10.00 USD',
  //               value: 1,
  //               groupValue: controller.selectAmount.value,
  //               onChanged: (int? value) {
  //                 controller.selectAmount.value = value!;
  //                 controller.isEnterAmount.value = false;
  //                 controller.enterAmountController.text = '10.00';
  //               },
  //             ),
  //           ),
  //           addHorizontalSpace(Dimensions.widthSize * 2),
  //           Expanded(
  //             child: SelectAmountButtonWidget(
  //               title: '20.00 USD',
  //               value: 2,
  //               groupValue: controller.selectAmount.value,
  //               onChanged: (int? value) {
  //                 controller.selectAmount.value = value!;
  //                 controller.isEnterAmount.value = false;
  //                 controller.enterAmountController.text = '20.00';
  //               },
  //             ),
  //           ),
  //           Expanded(
  //             child: SelectAmountButtonWidget(
  //               title: '30.00 USD',
  //               value: 2,
  //               groupValue: controller.selectAmount.value,
  //               onChanged: (int? value) {
  //                 controller.selectAmount.value = value!;
  //                 controller.isEnterAmount.value = false;
  //                 controller.enterAmountController.text = '30.00';
  //               },
  //             ),
  //           ),
  //           Expanded(
  //             child: SelectAmountButtonWidget(
  //               title: '40.00 USD',
  //               value: 3,
  //               groupValue: controller.selectAmount.value,
  //               onChanged: (int? value) {
  //                 controller.selectAmount.value = value!;
  //                 controller.isEnterAmount.value = false;
  //                 controller.enterAmountController.text = '40.00';
  //               },
  //             ),
  //           ),
  //           Expanded(
  //             child: SelectAmountButtonWidget(
  //               title: '50.00 USD',
  //               value: 4,
  //               groupValue: controller.selectAmount.value,
  //               onChanged: (int? value) {
  //                 controller.selectAmount.value = value!;
  //                 controller.isEnterAmount.value = false;
  //                 controller.enterAmountController.text = '50.00';
  //               },
  //             ),
  //           ),
  //           Expanded(
  //             child: SelectAmountButtonWidget(
  //               title: '60.00 USD',
  //               value: 5,
  //               groupValue: controller.selectAmount.value,
  //               onChanged: (int? value) {
  //                 controller.selectAmount.value = value!;
  //                 controller.isEnterAmount.value = false;
  //                 controller.enterAmountController.text = '60.00';
  //               },
  //             ),
  //           ),
  //           Expanded(
  //             child: SelectAmountButtonWidget(
  //               title: '70.00 USD',
  //               value: 6,
  //               groupValue: controller.selectAmount.value,
  //               onChanged: (int? value) {
  //                 controller.selectAmount.value = value!;
  //                 controller.isEnterAmount.value = false;
  //                 controller.enterAmountController.text = '70.00';
  //               },
  //             ),
  //           ),
  //           Expanded(
  //             child: SelectAmountButtonWidget(
  //               title: '80.00 USD',
  //               value: 7,
  //               groupValue: controller.selectAmount.value,
  //               onChanged: (int? value) {
  //                 controller.selectAmount.value = value!;
  //                 controller.isEnterAmount.value = false;
  //                 controller.enterAmountController.text = '80.00';
  //               },
  //             ),
  //           ),
  //         ],
  //       ),
  //       addVerticalSpace(Dimensions.heightSize),
  //       Text(
  //         Strings.enterAmount,
  //         style:
  //             TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
  //       ),
  //       addVerticalSpace(Dimensions.heightSize * 0.2),
  //       Form(
  //         key: formKey,
  //         child: InputFieldWidget(
  //           keyboardTypeC: TextInputType.number,
  //           controller: controller.enterAmountController,
  //           hint: Strings.enterAmount,
  //         ),
  //       ),
  //       addVerticalSpace(Dimensions.heightSize * 1.5),
  //     ],
  //   );
  // }

  _textWidget(String text) {
    return Container(
      margin: EdgeInsets.only(
          top: Dimensions.marginSize, bottom: Dimensions.marginSize * 0.83),
      child: Text(text,
          style: GoogleFonts.nunito(
            // color: PaintColor.appBarColor,
            fontSize: Dimensions.defaultTextSize,
            fontWeight: FontWeight.w700,
          )),
    );
  }

  _selectGateWayWidget(BuildContext context) {
    return Column(
      crossAxisAlignment: crossStart,
      children: [
        Text(
          'Pay with Wallet',
          style: AppTextStyle.head1TextStyle(context),
        ),
        addVerticalSpace(Dimensions.heightSize * 0.5),
        addVerticalSpace(Dimensions.heightSize * 1.7),
      ],
    );
  }

  _donateNowButtonWidget(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: Dimensions.defaultPaddingSize),
      child: Obx(
        () => controller.isFormLoading
            ? CustomLoadingAPI(
                color: AppColor.primaryColor,
              )
            : PrimaryButtonWidget(
                text: Strings.donateNow,
                onPressed: () {
                  // print('donate');
                  if (formKey.currentState!.validate()) {
                    controller.donationProceed();
                  }
                },
              ),
      ),
    );
  }
}
