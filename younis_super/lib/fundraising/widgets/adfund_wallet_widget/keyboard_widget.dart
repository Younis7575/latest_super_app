// import 'dart:io';
// import 'package:fuodz/fundraising/backend/model/add_money_model/add_money_info_model.dart';
// import 'package:fuodz/fundraising/controller/adfund_controller/adfund_controller.dart';
// import 'package:fuodz/fundraising/utils/assets.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:fuodz/fundraising/utils/custom_color.dart';
// import 'package:fuodz/fundraising/utils/dimensions.dart';
// import 'package:fuodz/fundraising/utils/strings.dart';

// class CustomAmountWidget extends StatelessWidget {
//   CustomAmountWidget({
//     Key? key,
//     required this.button,
//   }) : super(key: key);

//   final Widget button;
//   final controller = Get.put(AddFundController());

//   @override
//   Widget build(BuildContext context) {
//     return _bodyWidget(context);
//   }

//   _bodyWidget(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         _inputFieldWidget(context),
//         _walletDropDownWidget(context),
//         _customNumKeyBoardWidget(context),
//         _buttonWidget(context)
//       ],
//     );
//   }

//   _inputFieldWidget(BuildContext context) {
//     return Container(
//       margin: EdgeInsets.only(
//         right: Dimensions.marginSize * 0.5,
//         top: Dimensions.marginSize * 2,
//       ),
//       alignment: Alignment.topCenter,
//       height: Dimensions.buttonHeight,
//       width: double.infinity,
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           SizedBox(
//             width: MediaQuery.of(context).size.width * 0.45,
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 SizedBox(width: Dimensions.widthSize * 0.7),
//                 Expanded(
//                   child: TextFormField(
//                     style: GoogleFonts.nunito(
//                       color: CustomColor.primaryColor,
//                       fontSize: Dimensions.defaultTextSize * 2,
//                       fontWeight: FontWeight.w700,
//                     ),
//                     readOnly: true,
//                     controller: controller.amountTextController,
//                     keyboardType:
//                         const TextInputType.numberWithOptions(decimal: true),
//                     inputFormatters: <TextInputFormatter>[
//                       FilteringTextInputFormatter.allow(
//                           RegExp(r'(^-?\d*\.?\d*)')),
//                       LengthLimitingTextInputFormatter(
//                         6,
//                       ), //max length of 12 characters
//                     ],
//                     validator: (String? value) {
//                       if (value!.isEmpty) {
//                         return null;
//                       } else {
//                         return Strings.pleaseFillOutTheField;
//                       }
//                     },
//                     decoration: const InputDecoration(
//                       hintText: "0.0",
//                       hintStyle: TextStyle(color: CustomColor.primaryColor),
//                       enabledBorder: InputBorder.none,
//                       focusedBorder: InputBorder.none,
//                       errorBorder: InputBorder.none,
//                       focusedErrorBorder: InputBorder.none,
//                       contentPadding: EdgeInsets.zero,
//                     ),
//                   ),
//                 ),
//                 SizedBox(
//                   width: Dimensions.widthSize * 0.5,
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(width: Dimensions.widthSize * 0.7),
//           _currencyDropDownWidget(context),
//         ],
//       ),
//     );
//   }

//   _customNumKeyBoardWidget(BuildContext context) {
//     return GridView.count(
//       physics: const NeverScrollableScrollPhysics(),
//       crossAxisCount: 3,
//       crossAxisSpacing: 10.0,
//       mainAxisSpacing: 10.0,
//       childAspectRatio: 3 / 1.7,
//       shrinkWrap: true,
//       children: List.generate(
//         controller.keyboardItemList.length,
//         (index) {
//           return controller.inputItem(index);
//         },
//       ),
//     );
//   }

//   _buttonWidget(BuildContext context) {
//     return Container(
//       margin: EdgeInsets.only(
//         left: Dimensions.marginSize * 0.8,
//         right: Dimensions.marginSize * 0.8,
//         top: Platform.isAndroid ? Dimensions.marginSize * 1.8 : 0.0,
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: button,
//           ),
//         ],
//       ),
//     );
//   }

//   _walletDropDownWidget(BuildContext context) {
//     return Obx(() {
//       return Container(
//         width: MediaQuery.of(context).size.width * 0.45,
//         height: Dimensions.buttonHeight * 0.8,
//         alignment: Alignment.center,
//         margin: EdgeInsets.symmetric(
//           horizontal: Dimensions.marginSize * 0.1,
//           vertical: Dimensions.marginSize * 2,
//         ),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(Dimensions.radius * 3),
//           color: CustomColor.primaryColor,
//         ),
//         child: Row(
//           children: [
//             SizedBox(
//               width: Dimensions.widthSize,
//             ),
//             DropdownButton(
//               borderRadius: BorderRadius.circular(Dimensions.radius),
//               underline: Container(),
//               hint: Padding(
//                 padding:
//                     EdgeInsets.only(right: Dimensions.defaultPaddingSize * 0.6),
//                 child: Text(
//                   controller.selectedCurrencyName.value,
//                   style: GoogleFonts.nunito(
//                     fontSize: Dimensions.defaultTextSize,
//                     color: CustomColor.whiteColor,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//               icon: const Icon(
//                 Icons.arrow_drop_down_rounded,
//                 color: CustomColor.whiteColor,
//               ),
//               items: controller.currencyList
//                   .map<DropdownMenuItem<Currency>>((value) {
//                 return DropdownMenuItem<Currency>(
//                   value: value,
//                   child: Text(
//                     value.name,
//                     style: GoogleFonts.nunito(
//                       color: CustomColor.primaryColor,
//                       fontSize: Dimensions.smallTextSize,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 );
//               }).toList(),
//               onChanged: (Currency? value) {
//                 controller.selectedCurrencyName.value = value!.name;
//                 controller.selectedCurrencyAlias.value = value.alias;
//                 controller.limitMin.value = value.minLimit;
//                 controller.limitMax.value = value.maxLimit;
//                 controller.fee.value = value.fixedCharge;
//                 controller.rate.value = value.rate;
//                 controller.selectedCurrencyType.value = value.type;
//                 controller.percentCharge.value = value.percentCharge;
//                 controller.currencyCode.value = value.currencyCode;
//               },
//             ),
//           ],
//         ),
//       );
//     });
//   }

//   _currencyDropDownWidget(BuildContext context) {
//     return Container(
//       width: MediaQuery.of(context).size.width * 0.25,
//       height: Dimensions.buttonHeight * 0.65,
//       alignment: Alignment.center,
//       margin: EdgeInsets.symmetric(
//           horizontal: Dimensions.marginSize * 0.1,
//           vertical: Dimensions.marginSize * 0.2),
//       decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(Dimensions.radius * 3),
//           color: CustomColor.primaryColor),
//       child: Row(
//         children: [
//           SizedBox(
//             width: Dimensions.widthSize,
//           ),
//           ClipRRect(
//             borderRadius: BorderRadius.circular(Dimensions.radius * 1.2),
//             child: Image.asset(
//               Assets.currency,
//               height: Dimensions.heightSize * 2,
//               width: Dimensions.widthSize * 2,
//             ),
//           ),
//           SizedBox(
//             width: Dimensions.widthSize * 0.4,
//           ),
//           Text(
//             controller.addMoneyInfoModel.data.baseCurr.toString(),
//             style: GoogleFonts.nunito(
//               fontSize: Dimensions.defaultTextSize,
//               color: CustomColor.whiteColor,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
