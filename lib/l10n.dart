import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

// To nie jest potrzebne jeśli nie używasz flutter_localizations.
// locale: const Locale('pl', 'PL') w main.dart wystarczy dla DatePicker z intl.
// Jeśli DatePicker nie działa po polsku, dodaj do pubspec.yaml:
//
// dependencies:
//   flutter_localizations:
//     sdk: flutter
//
// i w MaterialApp dodaj:
//   localizationsDelegates: [
//     GlobalMaterialLocalizations.delegate,
//     GlobalWidgetsLocalizations.delegate,
//     GlobalCupertinoLocalizations.delegate,
//   ],
//   supportedLocales: [const Locale('pl', 'PL'), const Locale('en', 'US')],
