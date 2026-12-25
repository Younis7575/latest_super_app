import 'package:fuodz/E-School/data/models/sessionYear.dart';
import 'package:get/get.dart';
import 'package:fuodz/E-School/Controller/appConfigurationCubit.dart';
import 'package:fuodz/E-School/Controller/authCubit.dart';
import 'package:fuodz/E-School/Controller/holidaysCubit.dart';
import 'package:fuodz/E-School/data/models/holiday.dart';
import 'package:fuodz/E-School/ui/widgets/changeCalendarMonthButton.dart';
import 'package:fuodz/E-School/ui/widgets/customBackButton.dart';
import 'package:fuodz/E-School/ui/widgets/customShimmerContainer.dart';
import 'package:fuodz/E-School/ui/widgets/errorContainer.dart';
import 'package:fuodz/E-School/ui/widgets/screenTopBackgroundContainer.dart';
import 'package:fuodz/E-School/ui/widgets/shimmerLoadingContainer.dart';
import 'package:fuodz/E-School/utils/animationConfiguration.dart';
import 'package:fuodz/E-School/utils/constants.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:table_calendar/table_calendar.dart';

class HolidaysContainer extends StatefulWidget {
  const HolidaysContainer({Key? key}) : super(key: key);

  @override
  State<HolidaysContainer> createState() => _HolidaysContainerState();
}

class _HolidaysContainerState extends State<HolidaysContainer> {
  //last and first day of calendar
  SessionYear get _sessionYear =>
      Get.find<AppConfigurationController>().getAppConfiguration().sessionYear;

  // The school year, always with the shown month inside.
  DateTime get firstDay => _sessionYear.startDate.isBefore(focusedDay)
      ? _sessionYear.startDate
      : focusedDay;

  DateTime get lastDay => _sessionYear.endDate.isAfter(focusedDay)
      ? _sessionYear.endDate
      : focusedDay;

  //current day
  late DateTime focusedDay = DateTime.now();
  late List<Holiday> holidays = [];
  PageController? calendarPageController;

  @override
  void initState() {
    Future.delayed(Duration.zero, () {
      _fetchHolidays();
    });
    super.initState();
  }

  // calendarPageController belongs to TableCalendar, which disposes it.

  Future<void> _fetchHolidays() async {
    await Get.find<HolidaysController>().fetchHolidays();
    if (mounted) updateMonthViceHolidays();
  }

  void updateMonthViceHolidays() {
    holidays.clear();
    for (final holiday in Get.find<HolidaysController>().holidays) {
      if (holiday.date.month == focusedDay.month &&
          holiday.date.year == focusedDay.year) {
        holidays.add(holiday);
      }
    }

    holidays.sort((first, second) => first.date.compareTo(second.date));
    setState(() {});
  }

  Widget _buildHolidayDetailsList() {
    return Column(
      children: List.generate(
        holidays.length,
        (index) => Animate(
          key: isApplicationItemAnimationOn ? UniqueKey() : null,
          effects: listItemAppearanceEffects(
              itemIndex: index, totalLoadedItems: holidays.length),
          child: Container(
            margin: const EdgeInsets.only(bottom: 15),
            padding:
                const EdgeInsets.symmetric(horizontal: 15.0, vertical: 7.5),
            width: MediaQuery.of(context).size.width * (0.85),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.background,
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: LayoutBuilder(
              builder: (context, boxConstraints) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            holidays[index].title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.secondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14.0,
                            ),
                          ),
                        ),
                        Text(
                          UiUtils.formatDate(holidays[index].date),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onBackground,
                            fontSize: 12.0,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: holidays[index].description.isEmpty ? 0 : 2.5,
                    ),
                    holidays[index].description.isEmpty
                        ? const SizedBox()
                        : Text(
                            holidays[index].description,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onBackground,
                              fontSize: 11.5,
                            ),
                          )
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarContainer() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.secondary.withOpacity(0.075),
            offset: const Offset(5.0, 5),
            blurRadius: 10,
          )
        ],
        borderRadius: BorderRadius.circular(15.0),
      ),
      margin: const EdgeInsets.only(top: 20),
      child: TableCalendar(
        headerVisible: false,
        daysOfWeekHeight: 40,
        onPageChanged: (DateTime dateTime) {
          setState(() {
            focusedDay = dateTime;
          });
          updateMonthViceHolidays();
          //
        },

        onCalendarCreated: (contoller) {
          calendarPageController = contoller;
        },

        holidayPredicate: (dateTime) {
          return holidays.indexWhere(
                (element) =>
                    UiUtils.formatDate(dateTime) ==
                    UiUtils.formatDate(element.date),
              ) !=
              -1;
        },

        availableGestures: AvailableGestures.none,
        calendarStyle: CalendarStyle(
          isTodayHighlighted: false,
          holidayTextStyle:
              TextStyle(color: Theme.of(context).scaffoldBackgroundColor),
          holidayDecoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekendStyle: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
          weekdayStyle: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        headerStyle:
            const HeaderStyle(titleCentered: true, formatButtonVisible: false),
        firstDay: firstDay, //start education year
        lastDay: lastDay, //end education year
        focusedDay: focusedDay,
      ),
    );
  }

  Widget _buildHolidaysCalendar() {
    return Align(
      alignment: Alignment.topCenter,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: MediaQuery.of(context).size.width *
              UiUtils.screenContentHorizontalPaddingInPercentage,
          right: MediaQuery.of(context).size.width *
              UiUtils.screenContentHorizontalPaddingInPercentage,
          bottom: UiUtils.getScrollViewBottomPadding(context),
          top: UiUtils.getScrollViewTopPadding(
            context: context,
            appBarHeightPercentage: UiUtils.appBarMediumtHeightPercentage,
          ),
        ),
        child: Obx(
          () {
            final state = Get.find<HolidaysController>().state.value;
            if (state.holidays != null) {
              return Column(
                children: [
                  _buildCalendarContainer(),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * (0.025),
                  ),
                  _buildHolidayDetailsList()
                ],
              );
            }

            if (state.errorMessage != null) {
              return Center(
                child: ErrorContainer(
                  errorMessageCode: state.errorMessage!,
                  errorMessage: state.errorMessage,
                  onTapRetry: _fetchHolidays,
                ),
              );
            }
            return Column(
              children: [
                const SizedBox(
                  height: 20,
                ),
                ShimmerLoadingContainer(
                  child: CustomShimmerContainer(
                    height: MediaQuery.of(context).size.height * (0.425),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return ScreenTopBackgroundContainer(
      heightPercentage: UiUtils.appBarMediumtHeightPercentage,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Get.find<AuthController>().isParent()
              ? const CustomBackButton()
              : const SizedBox(),
          Align(
            alignment: Alignment.topCenter,
            child: Text(
              UiUtils.getTranslatedLabel(context, holidaysKey),
              style: TextStyle(
                color: Theme.of(context).scaffoldBackgroundColor,
                fontSize: UiUtils.screenTitleFontSize,
              ),
            ),
          ),
          PositionedDirectional(
            bottom: -20,
            start: MediaQuery.of(context).size.width * (0.075),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context)
                        .colorScheme
                        .secondary
                        .withOpacity(0.075),
                    offset: const Offset(2.5, 2.5),
                    blurRadius: 5,
                  )
                ],
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
              width: MediaQuery.of(context).size.width * (0.85),
              child: Stack(
                children: [
                  Align(
                    child: Text(
                      "${UiUtils.getMonthName(focusedDay.month)} ${focusedDay.year}",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ChangeCalendarMonthButton(
                      onTap: () {
                        if (Get.find<HolidaysController>().state.value.isLoading) {
                          return;
                        }

                        calendarPageController?.previousPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      },
                      isDisable: false,
                      isNextButton: false,
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: ChangeCalendarMonthButton(
                      onTap: () {
                        if (Get.find<HolidaysController>().state.value.isLoading) {
                          return;
                        }

                        calendarPageController?.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      },
                      isDisable: false,
                      isNextButton: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _buildHolidaysCalendar(),
        _buildAppBar(),
      ],
    );
  }
}




