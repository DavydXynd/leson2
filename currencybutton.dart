import 'package:flutter/material.dart';
import 'package:currency_app/main.dart';
import 'package:currency_app/theme/main_theme.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

class DropdownButtonCurrency extends StatelessWidget {
  final Box myBox; // передаем открытую коробку Hive извне
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final String displayHint;

  const DropdownButtonCurrency({
    Key? key,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.displayHint,
    required this.myBox,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 30),
      child: Container(
        width: 365,
        decoration: BoxDecoration(
          border: Border.all(
            color: const Color.fromARGB(255, 255, 255, 255),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: DropdownButton<String>(
          value: value,
          hint: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              value ?? displayHint, // если value null, показываем displayHint
              style: const TextStyle(color: Colors.white),
            ),
          ),
          icon: const Icon(Icons.arrow_drop_down_outlined, color: Colors.white),
          dropdownColor: const Color.fromARGB(221, 28, 28, 28),
          style: const TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 16,
            color: Colors.white,
          ),
          isExpanded: true,
          underline: const SizedBox(),
          items: items.map((currency) {
            return DropdownMenuItem<String>(
              value: currency,
              child: Center(child: Text(currency)),
            );
          }).toList(),
          onChanged: (selected) {
            onChanged(selected);
            if (selected != null) {
              myBox.put('mainCurrency', selected); // сохраняем выбор в Hive
            }
            onChanged(selected); // вызываем callback для обновления UI
          },
        ),
      ),
    );
  }
}
