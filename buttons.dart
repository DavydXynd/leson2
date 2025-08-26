import 'package:flutter/material.dart';
import 'package:currency_app/main.dart';
import 'package:currency_app/theme/main_theme.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DropdownButtonConvert extends StatelessWidget {
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const DropdownButtonConvert({
    Key? key,
    required this.value,
    required this.items,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 155,
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color.fromARGB(255, 247, 158, 27),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButton<String>(
        value: value,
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
        onChanged: onChanged,
      ),
    );
  }
}
