import 'package:equatable/equatable.dart';
import 'package:fuodz/E-School/data/models/holiday.dart';
import 'package:fuodz/E-School/data/repositories/systemInfoRepository.dart';
import 'package:get/get.dart';

class HolidaysState extends Equatable {
  final List<Holiday>? holidays;
  final String? errorMessage;
  final bool isLoading;

  HolidaysState({
    this.holidays,
    this.errorMessage,
    this.isLoading = false,
  });

  @override
  List<Object?> get props => [holidays, errorMessage, isLoading];
}

class HolidaysController extends GetxController {
  final SystemRepository _systemRepository;

  var state = HolidaysState().obs; // Observable state

  HolidaysController(this._systemRepository);

  Future<void> fetchHolidays() async {
    state.value = HolidaysState(isLoading: true); // Set loading state
    try {
      final fetchedHolidays = await _systemRepository.fetchHolidays();
      state.value = HolidaysState(holidays: fetchedHolidays); // Update state with holidays
    } catch (e) {
      state.value = HolidaysState(errorMessage: e.toString()); // Set error state
    }
  }

  List<Holiday> get holidays => state.value.holidays ?? []; // Getter for holidays
}
