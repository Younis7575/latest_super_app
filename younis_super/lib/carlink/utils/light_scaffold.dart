import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/super_look.dart';

/// Carlink's pages are light, while the super app's theme writes in white.
/// Text without a colour of its own is dark inside this scaffold.
class LightScaffold extends StatelessWidget {
  const LightScaffold({
    super.key,
    this.appBar,
    this.body,
    this.backgroundColor,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.bottomNavigationBar,
    this.resizeToAvoidBottomInset,
  });

  final PreferredSizeWidget? appBar;
  final Widget? body;
  final Color? backgroundColor;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? bottomNavigationBar;
  final bool? resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) => lightText(
        context,
        Scaffold(
          appBar: appBar,
          body: body,
          backgroundColor: backgroundColor,
          floatingActionButton: floatingActionButton,
          floatingActionButtonLocation: floatingActionButtonLocation,
          bottomNavigationBar: bottomNavigationBar,
          resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        ),
      );
}

/// The common look, for pages that build their own text and fields on the theme.
Widget lightText(BuildContext context, Widget child) => Theme(
      data: SuperLook.theme(),
      child: DefaultTextStyle.merge(style: const TextStyle(color: SuperLook.text), child: child),
    );

WidgetBuilder lightBuilder(WidgetBuilder builder) =>
    (context) => lightText(context, Builder(builder: builder));
