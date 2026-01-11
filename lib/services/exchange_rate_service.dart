import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/exchange_rate_model.dart';

class ExchangeRateService {
  static const String _apiKey = '';//API wpisać podczas zaliczenia
  static const String _baseUrl =
      'https://v6.exchangerate-api.com/v6';

  Future<ExchangeRate> fetchRates(String baseCurrency) async {
    final url = Uri.parse('$_baseUrl/$_apiKey/latest/$baseCurrency');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return ExchangeRate.fromJson(data);
    } else {
      throw Exception('Nie udało się pobrać kursów');
    }
  }
}
