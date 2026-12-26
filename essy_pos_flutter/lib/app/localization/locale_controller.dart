import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Supported display locales for Essy POS (`en`, `si`, `ta`).
abstract final class EssyLocales {
  static const Locale english = Locale('en');
  static const Locale sinhala = Locale('si');
  static const Locale tamil = Locale('ta');

  static const List<Locale> supportedLocales = <Locale>[
    english,
    sinhala,
    tamil,
  ];

  static Locale fromLanguageCode(String? code) {
    return switch (code) {
      'si' => sinhala,
      'ta' => tamil,
      _ => english,
    };
  }
}

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() => EssyLocales.english;

  void setLocale(Locale locale) {
    if (!EssyLocales.supportedLocales.contains(locale)) {
      return;
    }
    state = locale;
  }
}

final localeControllerProvider =
    NotifierProvider<LocaleController, Locale>(LocaleController.new);
