// import 'dart:async';
// import 'package:chat_gpt_flutter/chat_gpt_flutter.dart';
// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
// import 'package:fuodz/constants/ui_data/ui_color.dart';
// import 'package:fuodz/fitness/extensions/extension_util/bool_extensions.dart';
// import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
// import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
// import 'package:fuodz/fitness/extensions/extension_util/list_extensions.dart';
// import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
// import 'package:fuodz/fitness/fitness_controller/ChatController.dart';
// import 'package:fuodz/fitness/utils/app_images.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:fuodz/fitness/components/chat_message_widget.dart';
// import 'package:fuodz/fitness/extensions/app_text_field.dart';
// import 'package:fuodz/fitness/extensions/common.dart';
// import 'package:fuodz/fitness/extensions/confirmation_dialog.dart';
// import 'package:fuodz/fitness/extensions/decorations.dart';
// import 'package:fuodz/fitness/extensions/system_utils.dart';
// import 'package:fuodz/fitness/extensions/widgets.dart';
// import 'package:fuodz/fitness/main.dart';
// import 'package:fuodz/fitness/models/question_answer_model.dart';
// import 'package:fuodz/fitness/utils/app_colors.dart';
// import 'chatbot_empty_screen.dart';


// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class ChattingScreen extends StatelessWidget {
//   static String tag = '/chatgpt';
//   final ChattingController controller = Get.put(ChattingController());

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: PaintColor.bgColor,
//       appBar: AppBar(
//         backgroundColor: PaintColor.appBarColor,
//         title: Text('ChatGPT',style: TextStyle(color: PaintColor.textColor),),
//         actions: [
//           // Obx(() => controller.questionAnswers.isNotEmpty
//           //     ? 
//               IconButton(
//             icon: Icon(Icons.restart_alt, ),
//             onPressed: controller.clearChat,
//             tooltip: 'Clear Conversation',
          
//           )
//               // : Container()),
//         ],
//       ),
//       body: Stack(
//         fit: StackFit.expand,
//         children: [
//           Obx(() => controller.questionAnswers.isEmpty
//               ? ChatBotEmptyScreen(
//             isScroll: controller.scrollController.hasClients,
//             onTap: (value) {
//               controller.msgController.text = value;
//             },
//           ).center()
//               : Container(
//             margin: EdgeInsets.only(bottom: 66 + (false ? 50 : 0)),
//             padding: EdgeInsets.only(left: 16, right: 16),
//             child: ListView.separated(
//               separatorBuilder: (_, i) => Divider(color: Colors.transparent),
//               reverse: true,
//               padding: EdgeInsets.only(bottom: 8, top: 16),
//               controller: controller.scrollController,
//               itemCount: controller.questionAnswers.length,
//               itemBuilder: (_, index) {
//                 var data = controller.questionAnswers[index];
//                 var answer = data.answer.toString().trim();
//                 return ChatMessageWidget(
//                     answer: answer, data: data, isLoading: false, );
//               },
//             ),
//           )),
//           Positioned(
//             bottom: 0,
//             left: 0,
//             right: 0,
//             child: Column(
//               children: [
//                 16.height,
//                 Row(
//                   children: [
//                     AppTextField(
//                       textFieldType: TextFieldType.OTHER,
//                       controller: controller.msgController,
//                       minLines: 1,
//                       maxLines: 1, 
//                       keyboardType: TextInputType.multiline,
//                       decoration: InputDecoration(
//                         hintText: 'Enter your message',
//                         // border: InputBorder.none,
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(14),
//                           borderSide: BorderSide(color: PaintColor.textColor)
//                         ),
//                         disabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(14),
//                           borderSide: BorderSide(color: PaintColor.textColor)
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(14),
//                           borderSide: BorderSide(color: PaintColor.textColor)
//                         ),
//                         errorBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(14),
//                           borderSide: BorderSide(color: PaintColor.textColor)
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(14),
//                           borderSide: BorderSide(color: PaintColor.textColor)
//                         ),
//                         focusedErrorBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(14),
//                           borderSide: BorderSide(color: PaintColor.textColor)
//                         ),
//                       ),
//                       onFieldSubmitted: (_) => controller.sendMessage(),
//                     ).expand(),
//                     10.width,
                  
                  
//                     Container(
//                       color: PaintColor.appBarColor,
                      

//                       // decoration: boxDecorationWithRoundedCorners(c
//                       //     backgroundColor:PaintColor.appBarColor),
//                       child: IconButton(
//                         icon: Icon(Icons.send, size: 16, color: PaintColor.bgColor,),
//                         onPressed: () {
//                           if (controller.msgController.text.isNotEmpty) {
//                             controller.sendMessage();
//                           }
//                         },
//                       ),
//                     ),
//                   ],
//                 ).paddingSymmetric(horizontal: 16),
//                 16.height,
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
