import 'package:fuodz/E-School/data/models/sliderDetails.dart';
import 'package:fuodz/E-School/data/repositories/systemInfoRepository.dart';
import 'package:get/get.dart';

abstract class SlidersState {}

class SlidersInitial extends SlidersState {}

class SlidersFetchInProgress extends SlidersState {}

class SlidersFetchSuccess extends SlidersState {
  final List<SliderDetails> sliders;

  SlidersFetchSuccess({required this.sliders});
}

class SlidersFetchFailure extends SlidersState {
  final String errorMessage;

  SlidersFetchFailure(this.errorMessage);
}

class SlidersController extends GetxController {
  final SystemRepository _systemRepository;

  final state = Rx<SlidersState>(SlidersInitial());

  SlidersController(this._systemRepository);

  Future<void> fetchSliders() async {
    state.value = SlidersFetchInProgress();
    try {
      final sliders = await _systemRepository.fetchSliders();
      state.value = SlidersFetchSuccess(sliders: sliders);
    } catch (e) {
      state.value = SlidersFetchFailure(e.toString());
    }
  }
}
