import 'package:flutter/material.dart';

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

/// The same for sheets and dialogs, which do not sit inside a page's scaffold.
Widget lightText(BuildContext context, Widget child) {
  const color = Color(0xFF1B2537);
  final theme = Theme.of(context);
  return Theme(
    data: theme.copyWith(
      textTheme: theme.textTheme.apply(bodyColor: color, displayColor: color),
      iconTheme: const IconThemeData(color: color),
      appBarTheme: theme.appBarTheme.copyWith(iconTheme: const IconThemeData(color: color), foregroundColor: color),
    ),
    child: DefaultTextStyle.merge(style: const TextStyle(color: color), child: child),
  );
}

WidgetBuilder lightBuilder(WidgetBuilder builder) =>
    (context) => lightText(context, Builder(builder: builder));
