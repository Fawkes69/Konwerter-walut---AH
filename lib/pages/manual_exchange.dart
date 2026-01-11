import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/currency_converter_provider.dart';
import '../providers/exchange_rate_provider.dart';

class CurrencyConverterScreen extends ConsumerWidget {
  const CurrencyConverterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final converterState = ref.watch(currencyConverterProvider);
    final ratesAsync = ref.watch(exchangeRateProvider(converterState.fromCurrency));

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 56,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Przelicz to sam'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Kwota',
                border: OutlineInputBorder(),
              ),
              controller: TextEditingController(
                text: converterState.amount == 0 ? '' : converterState.amount.toString(),
              ),
              onChanged: (value) {
                final amount = double.tryParse(value) ?? 0;
                ref.read(currencyConverterProvider.notifier).setAmount(amount);
              },
            ),

            const SizedBox(height: 16),

            // Waluta źródłowa
            ratesAsync.when(
              loading: () => _buildDropdownLoading('Z', converterState.fromCurrency),
              error: (err, _) => _buildDropdownError('Z'),
              data: (exchangeRate) {
                final currencies = exchangeRate.rates.keys.toList();
                final currentValue = currencies.contains(converterState.fromCurrency)
                    ? converterState.fromCurrency
                    : (currencies.isNotEmpty ? currencies.first : 'USD');

                return DropdownButtonFormField<String>(
                  initialValue: currentValue,
                  decoration: const InputDecoration(
                    labelText: 'Przelicz z',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                  ),
                  items: currencies.map((currency) {
                    return DropdownMenuItem<String>(
                      value: currency,
                      child: Text(currency),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(currencyConverterProvider.notifier).setFromCurrency(value);
                    }
                  },
                );
              },
            ),

            const SizedBox(height: 16),

            // Waluta docelowa
            ratesAsync.when(
              loading: () => _buildDropdownLoading('Na', converterState.toCurrency),
              error: (err, _) => _buildDropdownError('Na'),
              data: (exchangeRate) {
                final currencies = exchangeRate.rates.keys.toList();
                final currentValue = currencies.contains(converterState.toCurrency)
                    ? converterState.toCurrency
                    : (currencies.isNotEmpty ? currencies.first : 'EUR');

                return DropdownButtonFormField<String>(
                  initialValue: currentValue,
                  decoration: const InputDecoration(
                    labelText: 'Przelicz na',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                  ),
                  items: currencies.map((currency) {
                    return DropdownMenuItem<String>(
                      value: currency,
                      child: Text(currency),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(currencyConverterProvider.notifier).setToCurrency(value);
                    }
                  },
                );
              },
            ),

            const SizedBox(height: 24),

            // Wynik
            ratesAsync.when(
              loading: () => const CircularProgressIndicator(),
              error: (err, _) => Text('Błąd: $err'),
              data: (exchangeRate) {
                final rate = exchangeRate.rates[converterState.toCurrency];

                if (rate == null) {
                  return const Text('Brak kursu dla wybranej waluty');
                }

                final result = converterState.amount * rate;

                return Column(
                  children: [
                    const Text(
                      'Wynik',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                '${result.toStringAsFixed(2)} ${converterState.toCurrency}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '1 ${converterState.fromCurrency} = ${rate.toStringAsFixed(4)} ${converterState.toCurrency}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownLoading(String label, String currentValue) {
    return DropdownButtonFormField<String>(
      initialValue: currentValue,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixIcon: const CircularProgressIndicator(strokeWidth: 2),
      ),
      items: [DropdownMenuItem(value: currentValue, child: Text(currentValue))],
      onChanged: null,
    );
  }


  Widget _buildDropdownError(String label) {
    return TextField(
      enabled: false,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        suffixIcon: const Icon(Icons.error, color: Colors.red),
      ),
      controller: TextEditingController(text: 'Błąd ładowania'),
    );
  }
}