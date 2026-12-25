import 'package:flutter/material.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/consulting/lawyer/controllers/appoinment_schedules_controller.dart';
import 'package:fuodz/consulting/lawyer/controllers/generate_schedule_slots_controller.dart';
import 'package:fuodz/consulting/lawyer/screens/audio_call_appointment_slots_widget.dart';
import 'package:fuodz/consulting/lawyer/screens/chat_appointment_slots_widget.dart';
import 'package:fuodz/consulting/widgets/appbar_widget.dart';
import 'package:fuodz/consulting/widgets/video_call_appointment_slots_widget.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';

class ScheduleAppSlotsScreen extends StatefulWidget {
  const ScheduleAppSlotsScreen({super.key});

  @override
  State<ScheduleAppSlotsScreen> createState() => _ScheduleAppSlotsScreenState();
}

class _ScheduleAppSlotsScreenState extends State<ScheduleAppSlotsScreen> {
  final logic = Get.put(GenerateScheduleSlotsController());
  final appointmentSchedulelogic = Get.put(GetAppoinmentSchedulesController());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GenerateScheduleSlotsController>(
        builder: (generateScheduleSlotsController) {
      return GetBuilder<GetAppoinmentSchedulesController>(
          builder: (getAppoinmentSchedulesController) {
        return DefaultTabController(
          length: 3, // length of tabs
          initialIndex: 0,
          child: Scaffold( 
            backgroundColor: PaintColor.bgColor,
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: AppBarWidget(
                richTextSpan:   TextSpan(
                  text: 'Appointment Slots',
                  style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,fontSize: 14),
                  children: <TextSpan>[],
                ),
                leadingIcon: Icons.arrow_left,
                leadingOnTap: () {
                  Get.back();
                },
              ),
            ),
            body:  
                Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      TabBar(
                        labelColor: AppColor.shimmerBaseColor,
                        unselectedLabelColor: AppColor.shimmerBaseColor,
                        // dividerColor: AppColors.primaryColor,
                        padding: const EdgeInsets.fromLTRB(3, 6, 3, 6),
                        indicatorPadding: const EdgeInsets.fromLTRB(3, 4, 3, 4),
                        labelPadding: EdgeInsets.zero,
                        labelStyle: AppTextStyles.buttonTextStyle2,
                        unselectedLabelStyle: AppTextStyles.buttonTextStyle7,
                        indicator: BoxDecoration(
                            color: AppColor.primaryColor,
                            borderRadius: BorderRadius.zero
                            ),
                        tabs: [
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                  Icon(Icons.video_call),
                                SizedBox(width: 3.w),
                                const Text("Video Call"),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                  Icon(Icons.volume_down_alt),
                                SizedBox(width: 3.w),
                                const Text("Audio Call"),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                                                Icon(Icons.comment),
                
                                SizedBox(width: 3.w),
                                const Text("Online Chat"),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: Container(
                          decoration: const BoxDecoration(
                              border: Border(
                                  top: BorderSide(
                                      color: AppColors.primaryColor, width: 1))),
                          // ignore: prefer_const_constructors
                          child: TabBarView(children: const <Widget>[
                            // Video Call Appointment Slots
                            VideoCallAppointmentSlotsWidget(),
                            // Audio Call Appointment Slots
                            AudioCallAppointmentSlotsWidget(),
                            // Online Chat
                            ChatAppointmentSlotsWidget(),
                          ]),
                        ),
                      )
                    ]),
             
          ),
        );
      });
    });
  }
}
