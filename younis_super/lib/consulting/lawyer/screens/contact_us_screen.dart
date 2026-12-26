import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/services/http.service.dart';
import 'package:fuodz/services/toast.service.dart';

import 'package:get/get.dart' hide Response;

import '../../config/app_colors.dart';

import '../../widgets/appbar_widget.dart';
import '../../widgets/button_widget.dart';

class LawyerContactUsScreen extends StatefulWidget {
  const LawyerContactUsScreen({super.key});

  @override
  State<LawyerContactUsScreen> createState() => _LawyerContactUsScreenState();
}

class _LawyerContactUsScreenState extends State<LawyerContactUsScreen> {
  final _message = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    final text = _message.text.trim();
    if (text.length < 5) {
      ToastService.toastError("Please write your message first");
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);
    String? answer;
    bool sent = false;
    try {
      final response = await HttpService()
          .post('/contactus', {'message': text, 'source': 'lawyer'});
      sent = response.statusCode == 200;
      final data = response.data;
      if (data is Map) answer = data['message']?.toString();
    } catch (_) {
      // No connection: the text stays in the field.
    }
    if (!mounted) return;
    setState(() => _sending = false);
    if (sent) {
      _message.clear();
      ToastService.toastSuccessful(answer ?? "Your message has been sent");
    } else {
      ToastService.toastError(
          answer ?? "The message was not sent. Please try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).textTheme.bodyMedium!.color;
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: AppBarWidget(
          leadingIcon: Icons.arrow_left,
          leadingOnTap: () {
            Get.back();
          },
          richTextSpan: TextSpan(
            text: 'Contact Us',
            style: TextStyle(color: color, fontSize: 16),
            children: const <TextSpan>[],
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Image.asset("assets/images/contactus-banner.png"),
              ),
              const SizedBox(height: 18),
              Text(
                "Submit your Queries",
                style: TextStyle(color: color),
              ),
              const SizedBox(height: 32),
              CutCard(
                painter: RectangleCard(),
                child: TextField(
                  controller: _message,
                  style: TextStyle(color: color),
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: "Message Here",
                    hintStyle: TextStyle(color: color),
                    labelStyle: TextStyle(color: color),
                    contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    isDense: true,
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              ButtonWidgetOne(
                onTap: _send,
                buttonText: _sending ? "Sending..." : "Submit",
                buttonTextStyle: TextStyle(color: color),
                borderRadius: 10,
                buttonColor: AppColors.primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
