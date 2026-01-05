import 'package:chatapp/domain/constants/cubits/themestates.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

class Themecubit extends Cubit<ThemeStates> {
  Themecubit():super(LightThemeState());


  void toggletheme(){
    if (state is LightThemeState) {
      emit(DarkThemeState());
    } else {
      emit(LightThemeState());
    }
  }
}