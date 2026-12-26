import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/carlink/utils/light_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/client/models/vendor_type.dart';
import 'package:table_calendar/table_calendar.dart';

/// Month / week calendar. Works on the device only, no server is needed.
class CalendardashboardScreen extends StatefulWidget {
  const CalendardashboardScreen(this.vendorType, {Key? key}) : super(key: key);

  final VendorType vendorType;

  @override
  State<CalendardashboardScreen> createState() =>
      _CalendardashboardScreenState();
}

class _CalendardashboardScreenState extends State<CalendardashboardScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _format = CalendarFormat.month;

  @override
  Widget build(BuildContext context) {
    final date =
        MaterialLocalizations.of(context).formatFullDate(_selectedDay);
    return LightScaffold(
      appBar: AppBar(title: Text(widget.vendorType.name)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              TableCalendar<void>(
                firstDay: DateTime.utc(2000, 1, 1),
                lastDay: DateTime.utc(2100, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _format,
                headerStyle: const HeaderStyle(
                  leftChevronIcon: Icon(Icons.chevron_left, color: SuperLook.text),
                  rightChevronIcon: Icon(Icons.chevron_right, color: SuperLook.text),
                  formatButtonTextStyle: TextStyle(color: SuperLook.text),
                  formatButtonDecoration: BoxDecoration(
                      border: Border.fromBorderSide(BorderSide(color: SuperLook.line)), borderRadius: BorderRadius.all(Radius.circular(4))),
                ),
                calendarStyle: const CalendarStyle(
                  weekendTextStyle: TextStyle(color: SuperLook.faint),
                  outsideTextStyle: TextStyle(color: SuperLook.line),
                  selectedDecoration: BoxDecoration(color: SuperLook.green, shape: BoxShape.circle),
                  selectedTextStyle: TextStyle(color: Colors.black),
                  todayDecoration: BoxDecoration(color: SuperLook.raised, shape: BoxShape.circle),
                  todayTextStyle: TextStyle(color: SuperLook.text),
                ),
                selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
                onDaySelected: (selected, focused) => setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                }),
                onFormatChanged: (format) => setState(() => _format = format),
                onPageChanged: (focused) => _focusedDay = focused,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child:
                    Text(date, style: Theme.of(context).textTheme.titleMedium),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
