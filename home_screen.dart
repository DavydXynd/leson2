import 'package:flutter/material.dart';
import 'package:currency_app/theme/main_theme.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:currency_app/currency_repository/app_buttons/buttons.dart';
import 'package:currency_app/currency_repository/app_buttons/currencybutton.dart';
import 'package:currency_app/database/database_cureency.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:currency_app/screens/account_page.dart';
import 'package:currency_app/screens/settings_page.dart';
import 'package:currency_app/screens/auth_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final TextEditingController controller = TextEditingController();
  final supabase = Supabase.instance.client;

  String? fromCurrency;
  String? toCurrency;
  String? mainCurrency;
  List<String> currencies = [];
  bool isLoading = true;
  double? convertedValue;

  Map<String, dynamic> rates = {};

  final Map<String, String> currencyIcons = {
    "USD": "assets/icons/usa.png",
    "EUR": "assets/icons/eur.png",
    "UAH": "assets/icons/uah.png",
    "GBP": "assets/icons/gbp.png",
    "JPY": "assets/icons/jpy.png",
    "AED": "assets/icons/aed.png",
    "BYN": "assets/icons/byn.png",
    "RUB": "assets/icons/rub.png",
    "CNY": "assets/icons/cny.png",
    "CHF": "assets/icons/chf.png",
  };

  late Box _myBox;
  @override
  void initState() {
    super.initState();
    _myBox = Hive.box('myBox');
    final savedCurrency = _myBox.get('mainCurrency');
    if (savedCurrency != null && savedCurrency is String) {
      mainCurrency = savedCurrency;
    }

    fetchCurrencies();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> fetchCurrencies() async {
    final apiKey = dotenv.env['API_KEY'];
    if (apiKey == null || apiKey.isEmpty) return;

    final url = Uri.parse(
      'https://data.fixer.io/api/latest?access_key=$apiKey',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        rates = data['rates'] as Map<String, dynamic>;

        final allowedCurrencies = [
          'USD',
          'EUR',
          'GBP',
          'UAH',
          'JPY',
          'AED',
          'BYN',
          'RUB',
          'CNY',
          'CHF',
        ];

        setState(() {
          currencies =
              rates.keys.where((c) => allowedCurrencies.contains(c)).toList()
                ..sort();

          if (mainCurrency != null && currencies.contains(mainCurrency)) {
            fromCurrency = mainCurrency;
          } else if (currencies.isNotEmpty) {
            fromCurrency = currencies.first;
          }
          isLoading = false;
        });
      }
    } catch (e) {
      print('Loading error: $e');
    }
  }

  Future<void> getCurrency() async {
    if (fromCurrency == null || toCurrency == null) return;

    final apiKey = dotenv.env['API_KEY'];
    if (apiKey == null || apiKey.isEmpty) return;

    final url = Uri.parse(
      'https://data.fixer.io/api/latest?access_key=$apiKey',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rates = data['rates'] as Map<String, dynamic>;

        final double? fromRate = (rates[fromCurrency] as num?)?.toDouble();
        final double? toRate = (rates[toCurrency] as num?)?.toDouble();
        final double? inputValue = double.tryParse(controller.text);

        if (fromRate != null && toRate != null && inputValue != null) {
          setState(() {
            convertedValue = inputValue * toRate / fromRate;
          });
        }
      }
    } catch (e) {
      print('Error fetching rate: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 28, 28, 28),
      appBar: AppBar(
        title: const Text("Currency converter"),
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.account_circle, size: 40),
            onSelected: (item) async {
              switch (item) {
                case 0:
                  print("Account selected");
                  break;
                case 1:
                  print("Settings selected");
                  break;
                case 2:
                  // Logout
                  await supabase.auth.signOut();
                  if (mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const AuthPage()),
                      (route) => false,
                    );
                  }
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<int>(value: 0, child: Text('Account')),
              const PopupMenuItem<int>(value: 1, child: Text('Settings')),
              const PopupMenuItem<int>(value: 2, child: Text('Log out')),
            ],
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: convertedValue == null
                        ? const Text(
                            "Here will be currency",
                            style: TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          )
                        : FittedBox(
                            // оборачиваем весь Row в FittedBox
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  toCurrency ?? '',
                                  style: const TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 55,
                                    fontWeight: FontWeight.w700,
                                    color: Color.fromARGB(221, 28, 28, 28),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  convertedValue!.toStringAsFixed(2),
                                  style: const TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 55,
                                    fontWeight: FontWeight.w700,
                                    color: Color.fromARGB(255, 247, 158, 27),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      DropdownButtonConvert(
                        value: fromCurrency ?? mainCurrency,
                        items: currencies,
                        onChanged: (val) => setState(() => fromCurrency = val),
                      ),
                      const Icon(
                        Icons.arrow_right_alt,
                        size: 30,
                        color: Colors.white,
                      ),
                      DropdownButtonConvert(
                        value: toCurrency,
                        items: currencies,
                        onChanged: (val) => setState(() => toCurrency = val),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color.fromARGB(255, 83, 83, 83),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      hintText: "Input value",
                      hintStyle: const TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 16,
                        color: Color.fromARGB(255, 158, 158, 158),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: getCurrency,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 247, 158, 27),
                      minimumSize: const Size(260, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'Convert',
                      style: TextStyle(
                        fontFamily: 'Montserrat',
                        fontSize: 16,
                        color: Color.fromARGB(221, 28, 28, 28),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  DropdownButtonCurrency(
                    value: mainCurrency,
                    items: currencies,
                    onChanged: (val) => setState(() => mainCurrency = val),
                    displayHint: "Main Currency", // дефолтный текст
                    myBox: _myBox,
                  ),
                  const SizedBox(height: 20),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: currencies.length,
                    itemBuilder: (context, index) {
                      final String currency = currencies[index];

                      final double rate =
                          (rates[currency] as num?)?.toDouble() ?? 0.0;
                      final String iconPath =
                          currencyIcons[currency] ?? 'assets/icons/default.png';

                      return ActualCurrencyList(
                        currencyIcon: iconPath,
                        currencyName: currency,
                        currencyValue: rate,
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
