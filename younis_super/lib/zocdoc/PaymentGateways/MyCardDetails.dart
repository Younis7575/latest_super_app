import 'package:flutter/material.dart';
import 'package:fuodz/zocdoc/en.dart';

class MyCardDetails extends StatefulWidget {
  final bool doPop;
  MyCardDetails(this.doPop);

  @override
  State<StatefulWidget> createState() {
    return MyCardDetailsState();
  }
}

class MyCardDetailsState extends State<MyCardDetails> {
  String cardNumber = '';
  String expiryDate = '';
  String cardHolderName = '';
  String cvvCode = '';
  bool isCvvFocused = false;

  bool letItFocus = false;
  Color THEME_COLOR = Colors.cyanAccent;
  Color GREY = Colors.grey.shade500;

  @override
  void initState() {
    if (widget.doPop) {
      justPop();
    } else {}
    super.initState();
  }

  justPop() async {
    await Future.delayed(Duration(milliseconds: 500));
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold();
  }

  showdialog(String e) {
    return showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            title: Text(
              ALERT[LANGUAGE_TYPE],
              style: TextStyle(
                fontFamily: 'Nunito_regular',
                color: BLACK,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  e.toString(),
                  style: TextStyle(
                    fontFamily: 'Nunito_regular',
                    color: BLACK,
                    fontSize: 15,
                  ),
                )
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(
                  'Retry',
                  style: TextStyle(
                    fontFamily: 'Nunito_regular',
                    color: THEME_COLOR,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          );
        });
  }

  makePayment() async {}

  errorDialog(String error) {
    return showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            title: Text(
              ALERT[LANGUAGE_TYPE],
              style: TextStyle(
                fontFamily: 'Nunito_regular',
                color: BLACK,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  error,
                  style: TextStyle(
                    fontFamily: 'Nunito_regular',
                    color: BLACK,
                    fontSize: 15,
                  ),
                )
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: TextButton.styleFrom(
                  backgroundColor: THEME_COLOR,
                ),
                child: Text(
                  YES[LANGUAGE_TYPE],
                  style: TextStyle(
                    fontFamily: 'Nunito_regular',
                    color: BLACK,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          );
        });
  }
}
