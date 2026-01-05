import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

/// EVENTS
abstract class OtpEvent {}

class SubmitOtp extends OtpEvent {
  final String otp;
  SubmitOtp(this.otp);
}

class ResendOtp extends OtpEvent {}

/// STATES
abstract class OtpState {}

class OtpInitial extends OtpState {}

class OtpVerifying extends OtpState {}

class OtpSuccess extends OtpState {}

class OtpError extends OtpState {}

class OtpResendReady extends OtpState {}

/// BLOC
class OtpBloc extends Bloc<OtpEvent, OtpState> {
  OtpBloc() : super(OtpInitial()) {
    on<SubmitOtp>(_onSubmitOtp);
    on<ResendOtp>(_onResendOtp);
  }

  Future<void> _onSubmitOtp(SubmitOtp event, Emitter<OtpState> emit) async {
    emit(OtpVerifying());
    await Future.delayed(const Duration(seconds: 1));

    // 🔐 Replace with backend verification
    if (event.otp == "123456") {
      emit(OtpSuccess());
    } else {
      emit(OtpError());
    }
  }

  void _onResendOtp(ResendOtp event, Emitter<OtpState> emit) {
    emit(OtpResendReady());
  }
}
