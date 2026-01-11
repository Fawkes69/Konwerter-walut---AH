import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/currency_converter_provider.dart';
import '../providers/exchange_rate_provider.dart';
import 'manual_exchange.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCurrency = ref.watch(currencyProvider);
    final ratesAsync = ref.watch(exchangeRateProvider(selectedCurrency));

    return Scaffold(
      appBar: AppBar(title: const Text('Kursy walut')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CurrencyConverterScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Przejdź do manualnego sprawdzania'),
            ),
          ),
          Expanded(
            child: ratesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(err.toString())),
              data: (exchangeRate) {
                return Column(
                  children: [
                    // Nagłówek z polem wyboru
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Aktualnie 1 ',
                            style: TextStyle(fontSize: 16),
                          ),
                          // Dropdown do wyboru waluty
                          DropdownButton<String>(
                            value: selectedCurrency,
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                ref.read(currencyProvider.notifier).state = newValue;
                              }
                            },
                            items: exchangeRate.rates.keys
                                .map<DropdownMenuItem<String>>((String currency) {
                              return DropdownMenuItem<String>(
                                value: currency,
                                child: Text(currency),
                              );
                            }).toList(),
                          ),
                          const Text(
                            ' to:',
                            style: TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                    // Linia separatora
                    const Divider(height: 1, thickness: 1),
                    // Lista kursów
                    Expanded(
                      child: ListView(
                        children: exchangeRate.rates.entries.map((entry) {
                          return ListTile(
                            title: Text(entry.key),
                            trailing: Text(entry.value.toStringAsFixed(4)),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}