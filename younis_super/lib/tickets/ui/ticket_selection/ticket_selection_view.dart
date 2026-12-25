import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/tickets/models/Movies.dart';
import 'package:fuodz/tickets/ui/cienma_seat.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/tickets/ui/ticket_selection/ticket_selection_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../constants/app_text_styles.dart';
import '../ticket_confirm/ticket_confirm_binding.dart';
import '../ticket_confirm/ticket_confirm_view.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

class TicketSelectionScreen extends StatefulWidget {
  final Movies movie;
  TicketSelectionScreen({required this.movie});

  @override
  _TicketSelectionScreenState createState() => _TicketSelectionScreenState();
}

getCurrentDate(int i) {
  var now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day + i);
  return DateFormat('dd').format(today);
}

class _TicketSelectionScreenState extends State<TicketSelectionScreen> {
  final BoxDecoration kRoundedFadedBorder = BoxDecoration(
      border: Border.all(color: Colors.white54, width: .5),
      borderRadius: BorderRadius.circular(15.0));

  List<String> selectedSeats = [];
  List<String> savedWords = [];
  List<String> koltukIds = [];
  int fiyat = 0;
  int selectedIndex = 0;
  int selectedIndex2 = 0;
  List<String> sessions = ["11:00", "14.30", "18:00", "21:00", "23:30"];
  String selectedSession = '';
  bool isSelected = false;
  bool isReserved = false;

  // final TicketSelectionController logic = Get.put(TicketSelectionController());

  @override
  void initState() {
    getChairs();
    super.initState();
  }

  getChairs() async {
    await Get.put(TicketSelectionController()).getChairs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar( 
        automaticallyImplyLeading: true,
        backgroundColor: PaintColor.appBarColor,
        title: Text(
          "Ticket Selection",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.bodyMedium!.color,
          ),
        ),
        centerTitle: true,
      ),
      body: GetBuilder<TicketSelectionController>(
          init: TicketSelectionController(),
          builder: (logic) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  SizedBox(height: 10),
                  Center(
                      child: Text(
                    "Date Selection",
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyMedium!.color,
                    ),
                  )),
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 10.0),
                    width: MediaQuery.of(context).size.width * 0.9,
                    decoration: BoxDecoration(
                        border:
                            Border.all(width: 1, color: PaintColor.NeonOutline)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10.0, horizontal: 10.0),
                      child: Container(
                          height: MediaQuery.of(context).size.height * 0.09,
                          child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: 7,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 15.0),
                                  child: InkWell(
                                    highlightColor: Colors.transparent,
                                    splashColor: Colors.transparent,
                                    onTap: () {
                                      setState(() {
                                        selectedIndex = index;
                                      });
                                    },
                                    child: CutCard(
                                      painter: SquareCard(),
                                      child: Container(
                                        width: 50.0,
                                        height: 65.0,
                                        decoration: BoxDecoration(
                                          color: selectedIndex == index
                                              ? Colors.transparent
                                              : null,
                                          border: Border.all(
                                            color: selectedIndex == index 
                                                ? PaintColor.NeonSelect  // Outline color when selected
                                                : PaintColor.tranColor , // Transparent outline color when not selected
                                            width: 2.0, // Width of the outline
                                          ),
                                          // borderRadius: BorderRadius.circular(15.0)
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: <Widget>[
                                            Text(getCurrentDate(index).toString(),
                                                style: TextStyle(
                                                  color: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium!
                                                      .color,
                                                )),
                                            Text(getTarih(index).toUpperCase(),
                                                style: TextStyle(
                                                  color: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium!
                                                      .color,
                                                )),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              })),
                    ),
                  ),
                  Center(child: Text("Sessions Selection")),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10.0, horizontal: 10.0),
                    child: Container(
                        height: MediaQuery.of(context).size.height * 0.095,
                        child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: 5,
                            itemBuilder: (context, index) {
                              return InkWell(
                                highlightColor: Colors.transparent,
                                splashColor: Colors.transparent,
                                onTap: () {
                                  setState(() {
                                    selectedIndex2 = index;
                                    selectedSession= sessions[index];
                                  });
                                },
                                child:Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: CutCard(
                                        painter: SquareCard(),
                                    child: Container(
                                      // margin: EdgeInsets.all(10.0),
                                      padding: EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: selectedIndex2 == index
                                                ? PaintColor.NeonSelect
                                                : PaintColor.tranColor),
                                        // borderRadius: BorderRadius.circular(15.0)
                                      ),
                                      child: Column(
                                        children: <Widget>[
                                          Row(
                                            children: [
                                              Text(sessions[index].toString(),
                                                  style: TextStyle(
                                                    color: Theme.of(context)
                                                        .textTheme
                                                        .bodyMedium!
                                                        .color,
                                                  )),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            })),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: [
                            Icon(
                              Icons.tv,
                              color: Colors.redAccent,
                              size: 25.0,
                            ),
                            SizedBox(width: 10.0),
                            Text(widget.movie.name,
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .color,
                                )),
                          ],
                        ),
                        Row(
                          children: <Widget>[
                            SizedBox(width: 10.0),
                            Expanded(
                              child: Text(
                                widget.movie.detail,
                                style: AppTextStyle.head2TextStyle(context),
                              ),
                            ),
                          ],
                        ),
                        Container(
                            alignment: Alignment.topRight,
                            child: Text("Duration: $selectedIndex2" +
                                "hours" +
                                ":" +
                                widget.movie.room +
                                "min")),
                      ],
                    ),
                  ),
                  if (selectedIndex != 0 && selectedIndex2 != 0)
                    Center(
                      child: GetBuilder<TicketSelectionController>(
                          init: TicketSelectionController(),
                          builder: (logic) {
                            return GridView.builder(
                              shrinkWrap: true,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 6,
                              ),
                              itemCount: logic.chairs?.length,
                              itemBuilder: (context, index) {
                                return InkWell(
                                  splashColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  onTap: () {
                                    setState(() {
                                      logic.chairs![index].isSelected =
                                          !logic.chairs![index].isSelected;
                                      if (logic.chairs![index].isSelected) {
                                        selectedSeats
                                            .add(logic.chairs![index].seatNo);
                                      } else {
                                        selectedSeats.remove(
                                            logic.chairs![index].seatNo);
                                      }
                                    });
                                  },
                                  child: Container(
                                    alignment: Alignment.center,
                                    margin: EdgeInsets.symmetric(
                                        horizontal: 5.0, vertical: 5.0),
                                    width:
                                        MediaQuery.of(context).size.width / 15,
                                    height:
                                        MediaQuery.of(context).size.width / 15,
                                    decoration: BoxDecoration(
                                      color: logic.chairs![index].isSelected
                                          ? Colors.red
                                          : logic.chairs![index].isReserved
                                              ? Colors.black
                                              : null,
                                      border: !logic
                                                  .chairs![index].isSelected &&
                                              !logic.chairs![index].isReserved
                                          ? Border.all(
                                              width: 1.0,
                                              color:
                                                  AdaptiveThemeMode.dark.isDark
                                                      ? Colors.white
                                                      : Colors.black,
                                            )
                                          : null,
                                    ),
                                    child: Text(
                                      logic.chairs![index].seatNo,
                                      style: TextStyle(
                                        fontSize: 12,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                );
                              },
                            );
                          }),
                    ),
                  if (selectedIndex != 0 && selectedIndex2 != 0)
                    Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text("selected:"),
                          Container(
                            margin: EdgeInsets.symmetric(
                                horizontal: 5.0, vertical: 5.0),
                            width: MediaQuery.of(context).size.width / 15,
                            height: MediaQuery.of(context).size.width / 15,
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                            ),
                          ),
                          Text("Full:"),
                          CienmaSeat(
                            isReserved: true,
                            number: "0",
                          ),
                          Text("Empty:"),
                          Container(
                            margin: EdgeInsets.symmetric(
                                horizontal: 5.0, vertical: 5.0),
                            width: MediaQuery.of(context).size.width / 15,
                            height: MediaQuery.of(context).size.width / 15,
                            decoration: BoxDecoration(
                              border:
                                  Border.all(color: Colors.black, width: 1.0),
                            ),
                          )
                        ]),
                  Divider(),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        if (fiyat > 0)
                          Padding(
                            padding: const EdgeInsets.only(left: 25.0),
                            child: Text(
                              fiyat.toString() + "\$",
                              style: TextStyle(
                                fontSize: 24.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        if (fiyat > 0)
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 30.0, vertical: 8.0),
                            decoration: BoxDecoration(
                              color: Color(0xff434852),
                              // borderRadius: BorderRadius.circular(20.0)
                            ),
                            child: InkWell(
                                onTap: () {
                                  if (savedWords.length != 0) {}
                                },
                                child: Text('Buy',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 22.0,
                                        fontWeight: FontWeight.bold))),
                          ),
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Container(
                              width: 300,
                              height: 45,
                              child: SuperButton(
                                                title: 'Next', 
                                                 onPressed: () {
                          print('selectedSession $selectedSession');
                                  Get.to(
                                      () => TicketDetail(
                                            day: 'day',
                                            price: 'price',
                                            history: 'history',
                                            film: widget.movie,
                                            each_Date: 'each_Date',
                                            selectedSession: selectedSession,
                                            image: 'image',
                                            duration: 'duration',
                                            seatNo: 'seatNo',
                                            isSelected: isSelected,
                                            selectedSeats: selectedSeats,
                                          ),
                                      binding: TicketConfirmBinding());
                                },
                                                ), 
                                              
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
    );
  }

  getTarih(date) {
    final now = DateTime.now();
    return DateFormat.E('en').format(DateTime(now.year, now.month, date));
  }
}

String replaceWhitespacesUsingRegex(String s, String replace) {
  final pattern = RegExp('\\s+');
  return s.replaceAll(pattern, replace);
}
