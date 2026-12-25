import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';

import '../../widgets/appbar_widget.dart';
import '../../widgets/button_widget.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => WalletScreenState();
}

class WalletScreenState extends State<WalletScreen> {
  final items = List<String>.generate(20, (i) => 'Item ${i + 1}');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: AppBarWidget(
           leadingIcon: Icons.arrow_left,
          leadingOnTap: () {
            Get.back();
          },
          richTextSpan: const TextSpan(
            text: 'Wallet',
            style: AppTextStyles.appbarTextStyle2,
            children: <TextSpan>[],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: AppColors.gradientOne,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 18),
                  const Text(
                    "Available Amount",
                    style: AppTextStyles.bodyTextStyle5,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "\$250",
                    style: AppTextStyles.bodyTextStyle5,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(36, 12, 36, 18),
                    child: ButtonWidgetOne(
                      borderRadius: 10,
                      buttonColor: AppColors.offWhite,
                      buttonText: 'Add to Wallet',
                      buttonTextStyle: AppTextStyles.buttonTextStyle7,
                      onTap: () {},
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Transactions History",
                  style: AppTextStyles.headingTextStyle4,
                ),
                SuperButton(
                      title: 'Filter', 
                      onPressed: () {  },
                      ),
            
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: ListView.builder(
                scrollDirection: Axis.vertical,
                shrinkWrap: true,
                itemCount: 16,
                physics: const AlwaysScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Dismissible(
                    key: Key(item),

                    onDismissed: (direction) {
                      DismissDirection.startToEnd;
                      setState(() {
                        items.removeAt(index);
                      });

                      // Then show a snackbar.
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('$item dismissed')));
                    },
                    // Show a red background as the item is swiped away.
                    background: Container(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: AppColors.gradientOne,
                      ),
                      child: Icon(Icons.visibility),
                    ),

                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 17, 14, 17),
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: AppColors.offWhite,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            "01",
                            style: AppTextStyles.bodyTextStyle1,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "Wallet Cashback Wallet Cashback ",
                              style: AppTextStyles.bodyTextStyle1,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text(
                            "\$50",
                            style: AppTextStyles.bodyTextStyle1,
                          ),
                          SizedBox(width: 10),
                          Text(
                            "23rd March, 2023",
                            style: AppTextStyles.bodyTextStyle1,
                          )
                        ],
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
  }
}
