
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/zocdoc/controllers/chat_list_screen_controller.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatListController _controller = ChatListController();

  @override
  void initState() {
    super.initState();
    _controller.init();
    _controller.addListener(() {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body:  
          _controller.loginCheckuser
              ? Column(
                  children: [
                    header(),
                    SizedBox(
                      height: 10,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                        child: _controller.st
                            ? _controller.chatListDetails.isEmpty
                                ? Icon(Icons.video_call_rounded)
                                : Text("Add chat here")
                            : Center(child: CircularProgressIndicator()),
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    header(),
                    Container(
                      height: MediaQuery.of(context).size.height * 0.6,
                      margin: EdgeInsets.all(55),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.chat),
                          SizedBox(
                            height: 20,
                          ),
                          Container(
                            alignment: Alignment.center,
                            child: Text("No recent chats",
                                style: GoogleFonts.poppins(
                                  fontSize: 22,
                                )),
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          Container(
                            alignment: Alignment.center,
                            child: Text(
                                """"To initiate chat with doctor you need to book appointment first”""",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                )),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
    
    );
  }

  Widget header() {
    return SafeArea(
      child: Stack(
        children: [
          Container(
            height: 60,
            color: PaintColor.appBarColor,
            child: Row(
              children: [
                SizedBox(
                  width: 5,
                ),
                IconButton(
                  onPressed: () {
                    Get.back();
                  },
                  icon: Icon(Icons.arrow_back, color: Colors.white),
                ),
                SizedBox(
                  width: 10,
                ),
                Text(
                  'Recent chats',
                  style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,fontSize: 22),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
