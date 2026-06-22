import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/language_service.dart';

class LocaleCubit extends Cubit<Locale> {
  final LanguageService _languageService;

  LocaleCubit({required LanguageService languageService})
      : _languageService = languageService,
        super(const Locale('en')) {
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    final code = await _languageService.getLanguageCode();
    if (code != null) {
      emit(Locale(code));
    }
  }

  Future<void> setLocale(String languageCode) async {
    await _languageService.setLanguageCode(languageCode);
    emit(Locale(languageCode));
  }
}
