import 'package:fuodz/constants/ui_data/dark_forms.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/utils/ui_spacer.dart';
import 'package:localize_and_translate/localize_and_translate.dart';

import 'package:velocity_x/velocity_x.dart';

class BasePage extends StatefulWidget {
  final bool showAppBar;
  final bool showLeadingAction;
  final IconData? leadingIconData;
  final Widget? leading;
  final bool showCart;
  final bool extendBodyBehindAppBar;
  final Function? onBackPressed;
  final String title;
  final Widget body;
  final Widget? bottomSheet;
  final Widget? bottomNavigationBar;
  final Widget? fab;
  final bool isLoading;
  final List<Widget>? actions;

  final Color? appBarItemColor;
  final Color? backgroundColor;
  final Color? appBarColor;
  final Color? appBarTextColor;
  final double? elevation;

  BasePage({
    this.showAppBar = false,
    this.showLeadingAction = false,
    this.leadingIconData,
    this.leading,
    this.extendBodyBehindAppBar = false,
    this.showCart = false,
    this.onBackPressed,
    this.title = "",
    required this.body,
    this.bottomSheet,
    this.bottomNavigationBar,
    this.fab,
    this.isLoading = false,
    this.actions,
    this.elevation,
    this.appBarItemColor,
    this.backgroundColor,
    this.appBarColor,
    this.appBarTextColor,
    Key? key,
  }) : super(key: key);

  @override
  _BasePageState createState() => _BasePageState();
}

class _BasePageState extends State<BasePage> {
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: translator.activeLocale.languageCode == "ar"
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: DarkForms(child: Scaffold(
        extendBodyBehindAppBar: widget.extendBodyBehindAppBar,
        resizeToAvoidBottomInset: false,
        backgroundColor:PaintColor.bgColor,
        appBar: widget.showAppBar
            ? AppBar(
          automaticallyImplyLeading: widget.showLeadingAction,
          elevation: widget.elevation,
          leading: widget.showLeadingAction
              ? widget.leading == null
              ? IconButton(
            icon: Icon(
              widget.leadingIconData ?? Icons.arrow_back,
              color: Colors.white,
            ),
            onPressed: widget.onBackPressed != null
                ? () => widget.onBackPressed!()
                : () => Navigator.pop(context),
          )
              : widget.leading
              : null,
          title: Text(
            widget.title,
            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),  
          ),
          actions: widget.actions ?? [],
          backgroundColor: PaintColor.appBarColor ,  
        )
            : null,

        body:  
            VStack(
              [
                //
                widget.isLoading
                    ? LinearProgressIndicator()
                    : UiSpacer.emptySpace(),
            
                //
                widget.body.expand(),
              ],
            ),
          
        bottomSheet: widget.bottomSheet,
        bottomNavigationBar: widget.bottomNavigationBar,
        floatingActionButton: widget.fab,
      )),
    );
  }
}
