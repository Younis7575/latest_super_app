import 'package:fuodz/E-School/Controller/holidaysCubit.dart';
import 'package:fuodz/E-School/data/repositories/systemInfoRepository.dart';
import 'package:fuodz/E-School/ui/widgets/holidaysContainer.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HolidaysScreen extends StatelessWidget {
  const HolidaysScreen({Key? key}) : super(key: key);

  static Route route(RouteSettings routeSettings) {
    return CupertinoPageRoute(
  builder: (_) {
    Get.put(HolidaysController(SystemRepository()));
    return const HolidaysScreen();
  },
);

  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: HolidaysContainer(),
    );
  }
}
