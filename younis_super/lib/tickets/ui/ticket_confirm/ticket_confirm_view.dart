import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/custom_laywer_card.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../constants/app_text_styles.dart';
import '../../models/Movies.dart';
import '../ticket_success.dart';
import 'ticket_confirm_controller.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

class TicketDetail extends StatefulWidget {
  final String day;
  final String price;
  final String history;
  final Movies film;

  final String each_Date;
  final String selectedSession;
  final String image;
  final String duration;
  final String seatNo;
  final bool isSelected;
  final List<String> selectedSeats;

  TicketDetail({
    required this.selectedSeats,
    required this.day,
    required this.price,
    required this.history,
    required this.film,
    required this.each_Date,
    required this.selectedSession,
    required this.image,
    required this.duration,
    required this.seatNo,
    this.isSelected = false,
    // required this.uid,
  });
  @override
  State<TicketDetail> createState() => _TicketDetailState();
}

class _TicketDetailState extends State<TicketDetail> {
  // TicketDetail({
  getHistory() {
    final now = DateTime.now();
    return DateFormat.MMMM('tr_TR').format(now);
  }

  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    return Scaffold(
        backgroundColor: PaintColor.bgColor,
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(40.0),
          child: AppBar(
            backgroundColor: PaintColor.appBarColor,
            elevation: 3.0,
            centerTitle: true,
            title: Text(
              "Preview",
              style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium!.color),
            ),
          ),
        ),
        body: GetBuilder<TicketConfirmController>(
          init: TicketConfirmController(),
          builder: (logic) {
            return Padding(
              padding: EdgeInsets.all(15),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    CutCard(
                      painter: CustomLawyerCard(),
                      child: Container(
                        height: Get.height * .3,
                        width: Get.width,
                        child: Image.network(
                          widget.film.image,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(10),
                      child: Container(
                        height: height * 0.08,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              widget.film.name,
                              style: AppTextStyle.head5TextStyle(context),
                            ),
                            Text(
                              "Duration: ${widget.film.duration}",
                              style: TextStyle(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .color),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(10),
                      child: Column(children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "History",
                              style: TextStyle(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .color),
                            ),
                            Text(
                              widget.day + " " + widget.history,
                              style: TextStyle(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .color),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Room",
                              style: TextStyle(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .color),
                            ),
                            Text(
                              widget.film.room_name,
                              style: TextStyle(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .color),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 10,
                        ),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                "Session",
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .color),
                              ),
                              Text(
                                widget.selectedSession,
                                style: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .color),
                              )
                            ]),
                        SizedBox(
                          height: 10,
                        ),
                      ]),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        // Left side
                        Text(
                          "Seat",
                          style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .color),
                        ),
                        // Spacer(),
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Expanded(
                            child: Row(
                              children: <Widget>[
                                Row(
                                  children: List.generate(
                                    widget.selectedSeats.length,
                                    (index) => Text(
                                      widget.selectedSeats[index],
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .color),
                                      textAlign: TextAlign.end,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 50),
                    SuperButton(
                      title: 'Continue',
                      onPressed: () async {


                        setState(() {
                          isLoading = true;
                        });


                        try { 
                          final logic = Get.find<TicketConfirmController>(); 
                          // String session = widget.selectedSession;
                          List<String> chairs = widget.selectedSeats;
                          int movieId = int.parse(widget.film.id); 
                          int room = int.parse(widget.film.room);
                          String? history = widget.history;
                          final response = await logic.addTicket(
                            session: widget.selectedSession,
                            chairs: chairs,
                            movieId: movieId,
                            room: room,
                            history: history,
                          );
                          print('the chairs   movieID ${movieId}  room ${room} history ${history}'  );

                          if (response.allGood) { 
                            Navigator.pushReplacement(context, MaterialPageRoute(
                                  builder: (context) => TicketSuccess()),
                            );
                          } else { 
                            Get.snackbar(
                              "Error",
                              response.message ?? "Failed to book ticket",
                              backgroundColor: Colors.red,
                              colorText: Colors.white,
                            );
                          }
                        } catch (e) {
                          print("Error occurred: $e");
                          Get.snackbar(
                            "Error",
                            "Failed to book ticket",
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                        } finally {
                          setState(() {
                            isLoading = false;
                          });
                        }
                      },
                    ),

                    // SuperButton(
                    //   title: 'Continue',
                    //   onPressed: () {
                    //     setState(() {
                    //       isLoading = true;
                    //     });
                    //     Future.delayed(Duration(seconds: 2), () {
                    //       setState(() {
                    //         isLoading = false;
                    //         Navigator.pushReplacement(
                    //             context,
                    //             MaterialPageRoute(
                    //                 builder: (context) => TicketSuccess()));
                    //       });
                    //     });
                    //   },
                    //   ),
                  ],
                ),
              ),
            );
          },
        ));
  }
}
