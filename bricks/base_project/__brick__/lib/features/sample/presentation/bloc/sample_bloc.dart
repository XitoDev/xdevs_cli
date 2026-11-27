import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:{{project_name.snakeCase()}}/features/sample/presentation/viewmodels/viewmodels.dart';

abstract class SampleEvent {
  const SampleEvent();
}

class SampleStarted extends SampleEvent {
  const SampleStarted();
}

class SampleBloc extends Bloc<SampleEvent, SampleViewModel> {
  SampleBloc() : super(const SampleViewModel()) {
    on<SampleStarted>((event, emit) async {
      emit(state.copyWith(isLoading: true));
      await Future.delayed(const Duration(seconds: 1));
      emit(state.copyWith(isLoading: false));
    });
  }
}
