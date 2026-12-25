// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_mobx/flutter_mobx.dart';
// import 'package:fuodz/fitness/extensions/loader_widget.dart';
// import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
// import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
// import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
// import 'package:fuodz/fitness/extensions/app_button.dart';
// import 'package:fuodz/fitness/extensions/app_text_field.dart';
// import 'package:fuodz/fitness/extensions/common.dart';
// import 'package:fuodz/fitness/extensions/constants.dart';
// import 'package:fuodz/fitness/extensions/decorations.dart';
// import 'package:fuodz/fitness/extensions/system_utils.dart';
// import 'package:fuodz/fitness/extensions/text_styles.dart';
// import 'package:fuodz/fitness/extensions/widgets.dart';
// import 'package:fuodz/fitness/main.dart';
// import 'package:fuodz/fitness/network/rest_api.dart';
// import 'package:fuodz/fitness/utils/app_colors.dart';
// import 'package:fuodz/fitness/utils/app_common.dart';
// import 'package:fuodz/fitness/utils/app_images.dart';
//
// class ForgotPwdScreen extends StatefulWidget {
//   @override
//   _ForgotPwdScreenState createState() => _ForgotPwdScreenState();
// }
//
// class _ForgotPwdScreenState extends State<ForgotPwdScreen> {
//   GlobalKey<FormState> mFormKey = GlobalKey<FormState>();
//
//   TextEditingController mEmailCont = TextEditingController();
//
//   Future<void> resetPassword() async {
//     hideKeyboard(context);
//     if (mFormKey.currentState!.validate()) {
//       mFormKey.currentState!.save();
//       // appStore.setLoading(true);
//       Map req = {'email': mEmailCont.text.trim()};
//       await forgotPwdApi(req).then((value) {
//         // appStore.setLoading(false);
//         toast(value.message);
//         finish(context);
//       }).catchError((error) {
//         toast(error.toString());
//         // appStore.setLoading(false);
//       });
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: appBarWidget("", context: context),
//       body: Observer(builder: (context) {
//         return Stack(
//           children: [
//             SingleChildScrollView(
//               child: Form(
//                 key: mFormKey,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(languages.lblForgotPassword, style: boldTextStyle(size: 22)),
//                     12.height,
//                     Text(languages.lblForgotPwdMsg, style: secondaryTextStyle()),
//                     24.height,
//                     Text(languages.lblEmail, style: secondaryTextStyle(color: textPrimaryColorGlobal)),
//                     4.height,
//                     AppTextField(
//                       controller: mEmailCont,
//                       textFieldType: TextFieldType.EMAIL,
//                       isValidationRequired: true,
//                       suffix: mSuffixTextFieldIconWidget(ic_mail),
//                       onFieldSubmitted: (c) {
//                         resetPassword();
//                       },
//                       decoration: defaultInputDecoration(context, label: languages.lblEnterEmail),
//                     ),
//                     30.height,
//                     AppButton(
//                       text: languages.lblContinue,
//                       width: context.width(),
//                       color: primaryColor,
//                       onTap: () {
//                         resetPassword();
//                       },
//                     ),
//                   ],
//                 ).paddingSymmetric(horizontal: 16),
//               ),
//             ),
//             Loader().visible(appStore.isLoading)
//           ],
//         );
//       }),
//     );
//   }
// }
