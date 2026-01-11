import 'package:flutter_riverpod/flutter_riverpod.dart';

class CurrencyConverterState {
  final double amount;
  final String fromCurrency;
  final String toCurrency;

  CurrencyConverterState({
    required this.amount,
    required this.fromCurrency,
    required this.toCurrency,
  });

  CurrencyConverterState copyWith({
    double? amount,
    String? fromCurrency,
    String? toCurrency,
  }) {
    return CurrencyConverterState(
      amount: amount ?? this.amount,
      fromCurrency: fromCurrency ?? this.fromCurrency,
      toCurrency: toCurrency ?? this.toCurrency,
    );
  }
}

class CurrencyConverterNotifier
    extends StateNotifier<CurrencyConverterState> {
  CurrencyConverterNotifier()
      : super(
    CurrencyConverterState(
      amount: 1,
      fromCurrency: 'USD',
      toCurrency: 'EUR',
    ),
  );

  void setAmount(double value) {
    state = state.copyWith(amount: value);
  }

  void setFromCurrency(String value) {
    state = state.copyWith(fromCurrency: value);
  }

  void setToCurrency(String value) {
    state = state.copyWith(toCurrency: value);
  }
}

final currencyConverterProvider =
StateNotifierProvider<CurrencyConverterNotifier, CurrencyConverterState>(
      (ref) => CurrencyConverterNotifier(),
);
final currencyProvider = StateProvider<String>((ref) => 'USD');