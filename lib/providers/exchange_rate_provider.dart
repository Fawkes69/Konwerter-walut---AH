import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/exchange_rate_model.dart';
import '../services/exchange_rate_service.dart';

final exchangeRateServiceProvider =
Provider((ref) => ExchangeRateService());

final exchangeRateProvider =
FutureProvider.family<ExchangeRate, String>((ref, baseCurrency) {
  final service = ref.read(exchangeRateServiceProvider);
  return service.fetchRates(baseCurrency);
});
