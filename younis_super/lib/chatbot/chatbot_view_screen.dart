import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/chatbot/chatbot_controller.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/client/models/vendor_type.dart';

 

class ChatBotChatScreen extends StatefulWidget {
      const ChatBotChatScreen(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;
  @override
  State<ChatBotChatScreen> createState() => _ChatBotChatScreenState();
}

class _ChatBotChatScreenState extends State<ChatBotChatScreen> {
  final TextEditingController _controller = TextEditingController();

  final ChatBotChatController chatController = Get.put(ChatBotChatController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor, 
      appBar: AppBar(
        title: Text('Super Chat',style: TextStyle(color: PaintColor.textColor),),
        backgroundColor: PaintColor.appBarColor, // Adjusted color
      ),
      body: Container(
        color: PaintColor.bgColor, 
        child: Column(
          children: [
            Expanded(
              child: Obx(() {
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                  itemCount: chatController.chatMessages.length,
                  itemBuilder: (context, index) {
                    final isUserMessage = chatController.chatMessages[index].startsWith("You:");
                    return Align(
                      alignment: isUserMessage ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                        decoration: ShapeDecoration(color: isUserMessage ? SuperLook.raised : SuperLook.raised, shape: CutBorder(cut: 16)),
                        child: Text(
                          chatController.chatMessages[index],
                          style: TextStyle(
                            color: Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: CustomPaint(
                      painter: CustomSuperForm(),
                      child: TextField(
                        controller: _controller,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: PaintColor.tranColor,
                          hintText: 'Type your message here...',
                          hintStyle:  TextStyle(color: PaintColor.textColor),
                          border: InputBorder.none
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: PaintColor.appBarColor,
                    child: IconButton(
                      icon: Icon(Icons.send, color: Colors.white),
                      onPressed: () {
                        if (_controller.text.isNotEmpty) {
                          chatController.sendMessage(_controller.text);
                          _controller.clear();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

