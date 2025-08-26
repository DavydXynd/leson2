import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/material.dart';

class ActualCurrencyList extends StatelessWidget {
  final String currencyIcon;
  final String currencyName;
  final double currencyValue;

  ActualCurrencyList({
    super.key,
    required this.currencyIcon,
    required this.currencyName,
    required this.currencyValue,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color.fromARGB(221, 28, 28, 28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: ListTile(
        leading: Image.asset(
          currencyIcon,
          width: 32,
          height: 32,
          fit: BoxFit.contain,
        ),
        title: Text(
          currencyName,
          style: const TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        trailing: Text(
          currencyValue.toStringAsFixed(2), // выводим курс с 2 знаками
          style: const TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.orangeAccent,
          ),
        ),
      ),
    );
  }
}
