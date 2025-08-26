import 'package:flutter/material.dart';
import 'package:currency_app/screens/home_screen.dart';
import 'dart:ui';

final theme = ThemeData(
  scaffoldBackgroundColor: const Color.fromARGB(221, 28, 28, 28),
  appBarTheme: AppBarTheme(
    color: Colors.transparent,
    titleTextStyle: TextStyle(
      color: Colors.white,
      fontSize: 24,
      fontWeight: FontWeight.bold,
      fontFamily: 'Montserrat',
    ),
  ),
  textTheme: TextTheme(
    bodyLarge: TextStyle(
      color: const Color.fromARGB(255, 247, 158, 27),
      fontWeight: FontWeight.w700,
      fontFamily: 'Montserrat',
    ),
    bodyMedium: TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w500,
      fontFamily: 'Montserrat',
    ),
  ),
  fontFamily: 'Montserrat',
);
