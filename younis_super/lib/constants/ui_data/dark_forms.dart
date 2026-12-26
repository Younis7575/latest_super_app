import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

/// The store and driver pages are always black. Labels, hints, ticks and icons that take their
/// colour from the theme would be black on black there, so inside these pages they are light.
class DarkForms extends StatelessWidget {
  const DarkForms({required this.child, Key? key}) : super(key: key);
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Theme(
        data: theme.copyWith(
          hintColor: Colors.grey.shade400,
          iconTheme: theme.iconTheme.copyWith(color: Colors.white),
          colorScheme: theme.colorScheme.copyWith(
            onSurface: Colors.white,
            onSurfaceVariant: Colors.grey.shade300,
          ),
          inputDecorationTheme: theme.inputDecorationTheme.copyWith(
            labelStyle: TextStyle(color: Colors.grey.shade300),
            floatingLabelStyle: TextStyle(color: Colors.grey.shade300),
            hintStyle: TextStyle(color: Colors.grey.shade500),
          ),
          chipTheme: theme.chipTheme.copyWith(
            backgroundColor: PaintColor.appBarColor,
            labelStyle: const TextStyle(color: Colors.white),
          ),
        ),
        child: child,
      ),
    );
  }
}

/// The list of countries on black: with the theme's own colours the names were white on white.
CountryListThemeData darkCountryList() => CountryListThemeData(
      backgroundColor: PaintColor.bgColor,
      textStyle: const TextStyle(color: Colors.white, fontSize: 16),
      searchTextStyle: const TextStyle(color: Colors.white, fontSize: 16),
      inputDecoration: InputDecoration(
        hintText: 'Search',
        hintStyle: TextStyle(color: Colors.grey.shade400),
        prefixIcon: const Icon(Icons.search, color: Colors.white),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.shade700),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
        ),
      ),
    );
