// Chat Appointment Slots Widget

import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/consulting/widgets/button_widget.dart';
import 'package:fuodz/consulting/widgets/text_form_field_widget.dart';
import 'package:get/get.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

import '../../api_services/post_service.dart';
import '../../api_services/urls.dart';

import '../controllers/generate_schedule_slots_controller.dart';

import '../repositories/generate_appointment_schedule_slots_repo.dart';

class ChatAppointmentSlotsWidget extends StatefulWidget {
  const ChatAppointmentSlotsWidget({super.key});

  @override
  State<ChatAppointmentSlotsWidget> createState() =>
      _ChatAppointmentSlotsWidgetState();
}

class _ChatAppointmentSlotsWidgetState
    extends State<ChatAppointmentSlotsWidget> {
  final logic = Get.put(GenerateScheduleSlotsController());

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return  
        GetBuilder<GenerateScheduleSlotsController>(
            builder: (generateScheduleSlotsController) {
          return ModalProgressHUD(
            progressIndicator: CircularProgressIndicator(
              color: Theme.of(context).primaryColor,
            ),
            inAsyncCall:
                generateScheduleSlotsController.generateScheduleSlotsLoader,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CutCard( 
                      painter: RectangleCard(),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 40,right: 40,top: 60,bottom: 60),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.fromLTRB(0, 2, 0, 14),
                              child: Text(
                                "Consultation Fee",
                                style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                              ),
                            ),
                            TextFormFieldWidget(
                              hintText: 'Enter Your Fees in \$',
                              validator: (value) {
                                if ((value ?? "").isEmpty) {
                                  return 'Fee is Required';
                                }
                                return null;
                              },
                              controller: generateScheduleSlotsController
                                  .liveChatFeeController,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: SizedBox(
                            width: double.infinity,
                            child: ButtonWidgetOne(
                                onTap: () {
                                  generateScheduleSlotsController
                                      .updateGenerateScheduleSlotsLoader(true);
                                  postMethod(
                                      context,
                                      generateAppointmentScheduleSlotsUrl,
                                      {
                                        "appointment_type_id": 3,
                                        "is_schedule_required": 0,
                                        "appointment_type": "chat",
                                        "fee": generateScheduleSlotsController
                                            .liveChatFeeController.text,
                                      },
                                      true,
                                      generateAppointmentScheduleSlotsRepo);
                                },
                                buttonText: "Save",
                                buttonTextStyle:  TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                                borderRadius: 10,
                                buttonColor: AppColor.primaryColor),
                          ),
                        ),
                        SizedBox(width: 18.w),
                        Expanded(
                          child: SizedBox(
                            width: double.infinity,
                            child: ButtonWidgetOne(
                                onTap: () {},
                                buttonText: "Reset",
                                buttonTextStyle:  TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                                borderRadius: 10,
                                buttonColor: AppColor.primaryColor),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        });
     
  }
}
