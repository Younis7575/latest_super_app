import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/home_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart'; 
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/tickets/models/Ticket.dart';
import 'package:fuodz/tickets/ui/dashboard/ticket_dashboard_controller.dart';
import 'package:get/get.dart';
import '../../constants/app_text_styles.dart';

class MyTicket extends StatefulWidget {
  @override
  State<MyTicket> createState() => _MyTicketState();
}

class _MyTicketState extends State<MyTicket> {
  final TicketDashboardController controller = Get.put(TicketDashboardController());

  @override
 void initState() {
    controller.getMyTicket();
    // TODO: implement initState
    super.initState();
  }

  Widget build(BuildContext context) {
    double genislik = MediaQuery.of(context).size.width;
    double yukseklik = MediaQuery.of(context).size.height;
    return GetBuilder<TicketDashboardController>(
        init: TicketDashboardController(),
        builder: (controller) {
          return Scaffold(
            backgroundColor: PaintColor.bgColor,
            appBar: PreferredSize(

              preferredSize: Size.fromHeight(40.0),
              child: AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: PaintColor.appBarColor,
                elevation: 3.0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                centerTitle: true,
                title: Text(
                  "My ticket",
                  style: TextStyle(color:  Theme.of(context).textTheme.bodyMedium!.color),
                ),
              ),
            ), body:
                controller.ticket!.isNotEmpty
                    ? ListView.builder(
                        itemCount: controller.ticket!.length,
                        itemBuilder: (context, index) {
                          Ticket tickets = controller.ticket![index];
                          return Column(
                            children: <Widget>[
                              Padding(
                                padding: const EdgeInsets.only(left: 10,right: 10,top: 6),
                                child: Card(
                                  color: PaintColor.tranColor,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: CutCard(
                                      painter:CustomLawyerCard(),
                                      child: ExpansionTile(
                                        title: Text(
                                          tickets.movieName,
                                          style:TextStyle(color:  Theme.of(context).textTheme.bodyMedium!.color),
                                        ),
                                        trailing: Icon(Icons.arrow_forward_ios,
                                             color:  AppColor.primaryColor,),
                                        leading: Icon(
                                          Icons.theaters,
                                          color:  AppColor.primaryColor,
                                          size: 36,
                                        ),
                                        subtitle: Text(
                                          tickets.history + " " + tickets.room,
                                          style:TextStyle(color:  Theme.of(context).textTheme.bodyMedium!.color),
                                        ),
                                        children: <Widget>[
                                          Divider(
                                            color: Colors.white,
                                            thickness: 1,
                                          ),
                                          SizedBox(height: 25),
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              children: <Widget>[
                                                CutCard(
                                                  painter: HomeCard(),
                                                  child: Container(
                                                    alignment: Alignment.center,
                                                    width: genislik * 0.20,
                                                    height: yukseklik * 0.07,
                                                    padding: EdgeInsets.all(10),
                                                    child: Text(
                                                      "History",
                                                       style:TextStyle(color:  Theme.of(context).textTheme.bodyMedium!.color),
                                                      textAlign: TextAlign.center,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      // border: ,
                                                      //   color: PaintColor.PaintBlue ,
                                                        borderRadius:
                                                            BorderRadius.zero),
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: 10,
                                                ),
                                                Text(
                                                  tickets.history +
                                                      " " +
                                                      tickets.room,
                                                  style:TextStyle(color:  Theme.of(context).textTheme.bodyMedium!.color),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: 10),
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              children: <Widget>[
                                                 CutCard(
                                                  painter: HomeCard(),
                                                  child: Container(
                                                    alignment: Alignment.center,
                                                    width: genislik * 0.18,
                                                    height: yukseklik * 0.07,
                                                    padding: EdgeInsets.all(10),
                                                    child: Text(
                                                      "Room",
                                                      style:TextStyle(color:  Theme.of(context).textTheme.bodyMedium!.color),
                                                      textAlign: TextAlign.center,
                                                    ),
                                                    decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.zero),
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: 10,
                                                ),
                                                Text(
                                                  tickets.roomName,
                                                  style:TextStyle(color:  Theme.of(context).textTheme.bodyMedium!.color),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: 25),
                                          Text(
                                            "Chair",
                                            style:TextStyle(color:  Theme.of(context).textTheme.bodyMedium!.color),
                                          ),
                                          Divider(
                                            color: Colors.white,
                                          ),
                                          Container(
                                              padding: EdgeInsets.all(7),
                                              height: yukseklik * 0.1,
                                              alignment: Alignment.center,
                                              child: ListView.builder(
                                                  //shrinkWrap: true,
                                                  scrollDirection:
                                                      Axis.horizontal,
                                                  itemCount:
                                                      tickets.chair.length,
                                                  itemBuilder: (context, ind) {
                                                    return Padding(
                                                      padding:
                                                          EdgeInsets.all(7),
                                                      child:   CutCard(
                                                painter: SquareCard(),
                                                        child: Container(
                                                          padding:
                                                              EdgeInsets.all(10),
                                                          decoration:
                                                              BoxDecoration(
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .zero),
                                                          child: Column(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .center,
                                                            children: <Widget>[
                                                              Text(
                                                                Safe.str(tickets
                                                                    .chair[ind]),
                                                                style:TextStyle(color:  Theme.of(context).textTheme.bodyMedium!.color),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  })),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Divider(
                                color: Colors.black,
                                thickness: 2,
                                indent: 45,
                                endIndent: 45,
                              ),
                            ],
                          );
                        })
                    : Container(
                        // color: Color.fromARGB(255, 43, 0, 255),
                        width: genislik * 1,
                        padding: EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              Icons.info,
                              color: PaintColor.iconColor2,
                              size: 80,
                            ),
                            SizedBox(height: 10),
                            Text(
                              "You Don't Have a Ticket",
                              textAlign: TextAlign.center,
                              style: AppTextStyle.head10TextStyle(context),
                            ),
                            SizedBox(height: 50),
                      //       SuperButton(
                      // title: 'Turn back',
                      //  onPressed: () {
                      //           Navigator.of(context).pop();
                      //         },
                      // ),
                          ],
                        ),
                      ),
          );
        });
  }
}
