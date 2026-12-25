import 'package:flutter/material.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../controllers/lawyer_appointment_history_controller.dart';


class LawyerSideHomeScreen extends StatefulWidget {
  final VoidCallback userWaitingOnTap;
  const LawyerSideHomeScreen({super.key, required this.userWaitingOnTap});

  @override
  State<LawyerSideHomeScreen> createState() => _LawyerSideHomeScreenState();
}

class _LawyerSideHomeScreenState extends State<LawyerSideHomeScreen> {
  int isLawyerListSelected = 0;

  BorderRadius _getBorderRadius() {
    if (isLawyerListSelected == 0) {
      return BorderRadius.zero;
    } else {
      return BorderRadius.circular(10.0); // Set a desired radius
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return Scaffold(
        backgroundColor: PaintColor.bgColor,
        body:  
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 9, 18, 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      height: 70,
                      child: CustomOutline( 
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column( 
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(left: 70,top: 20),
                                  child: Text(
                                    "Welcome to Law Advisor",
                                    style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,)
                                  ),
                                ),
                                SizedBox(height: 6.h),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                     CustomOutline( 
                      child: ListTile(
                        dense: true,
                        onTap: widget.userWaitingOnTap,
                        // tileColor: AppColors.offWhite,
            
                        shape: RoundedRectangleBorder(
                            borderRadius: _getBorderRadius()),
                        leading: Text(
                          "${Get.find<LawyerAppointmentHistoryController>().lawyerAllAppointmentHistoryListForPagination.where((i) => i.appointmentStatusName == "Accepted").toList().length}",
                         style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,)
                        ),
                        title: Padding(
                          padding: const EdgeInsets.only(left: 70,top: 10),
                          child: Text(
                            "User Waiting",
                           style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,)
                          ),
                        ),
                        trailing: Icon(Icons.arrow_right),
                      ),
                    ),
                    SizedBox(height: 24),
                    SizedBox(height: 18.h),
                    Row(                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child:  CustomOutline(
                      // size: const Size(150, 150),
                      // painter: PaintCard(context),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Align(
                                  alignment: Alignment.topRight,
                                  child: Icon(Icons.folder),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  "${Get.find<LawyerAppointmentHistoryController>().lawyerAllAppointmentHistoryListForPagination.where((i) => i.appointmentStatusName == "Pending").toList().length}",
                                  style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,)
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  "Pending Appointments",
                                  style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,)
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child:  CustomOutline(
                      // size: const Size(150, 150),
                      // painter: PaintCard(context),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Align(
                                  alignment: Alignment.topRight,
                                  child: Icon(Icons.folder),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  "${Get.find<LawyerAppointmentHistoryController>().lawyerAllAppointmentHistoryListForPagination.length}",
                                  style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,)
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  "Total Appointments",
                                  style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,)
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        
      );
    });
  }
}
