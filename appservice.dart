import 'dart:async';
import 'dart:math';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:atradeassessment/model/appmodel.dart';

class MarketService {
  static final instance = MarketService._();
  MarketService._();

  final random = Random();
  Timer? timer;

  static const int tickRate = 100;

  final Map<String, ValueNotifier<MarketQuote>> prices = {
    for (final stock in StockModel.stocks)
      stock.symbol: ValueNotifier(MarketQuote(stock.price, stock.price, true)),
  };

  int walletPaise = 10000000;

  final Map<String, HoldingModel> holdings = {};
  final List<OrderModel> orders = [];
  final ValueNotifier<int> holdingsRevision = ValueNotifier(0);

  bool loaded = false;

  Future<void> loadData() async {
    if (loaded) return;

    final prefs = await SharedPreferences.getInstance();

    walletPaise = prefs.getInt('wallet') ?? 10000000;

    final holdingData = prefs.getString('holdings');

    if (holdingData != null) {
      final data = jsonDecode(holdingData) as Map<String, dynamic>;

      data.forEach((key, value) {
        holdings[key] = HoldingModel.fromJson(value);
      });
    }

    final orderData = prefs.getString('orders');

    if (orderData != null) {
      final data = jsonDecode(orderData) as List;

      orders.addAll(data.map((item) => OrderModel.fromJson(item)));
    }

    loaded = true;
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('wallet', walletPaise);

    await prefs.setString(
      'holdings',
      jsonEncode(holdings.map((key, value) => MapEntry(key, value.toJson()))),
    );

    await prefs.setString(
      'orders',
      jsonEncode(orders.map((e) => e.toJson()).toList()),
    );
  }

  void start() {
    if (timer != null) return;

    timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      for (final item in prices.values) {
        final old = item.value;
        final movement = (random.nextDouble() - 0.5) * 2;
        final newPrice = max(0.01, old.price + movement);

        item.value = MarketQuote(
          double.parse(newPrice.toStringAsFixed(2)),
          old.basePrice,
          newPrice >= old.price,
        );
      }
    });
  }

  /* void start() {
    if (timer != null) return;

    timer = Timer.periodic(
      const Duration(milliseconds: tickRate),
      (_) {
        for (final item in prices.values) {
          final old = item.value;
          final movement = (random.nextDouble() - 0.5) * 2;
          final newPrice = max(0.01, old.price + movement).toDouble();

          item.value = MarketQuote(
            double.parse(newPrice.toStringAsFixed(2)),
            old.basePrice,
            newPrice >= old.price,
          );
        }
      },
    );
  }*/

  ValueListenable<MarketQuote> quote(String symbol) => prices[symbol]!;

  double getPrice(String symbol) => prices[symbol]!.value.price;

  Future<String?> executeOrder(String symbol, String side, int quantity) async {
    await loadData();

    if (quantity <= 0) return 'Enter valid quantity';

    final pricePaise = (getPrice(symbol) * 100).round();
    final totalPaise = pricePaise * quantity;

    if (side == 'BUY') {
      if (walletPaise < totalPaise) {
        return 'Insufficient wallet balance';
      }

      walletPaise -= totalPaise;

      final holding = holdings[symbol];

      if (holding == null) {
        holdings[symbol] = HoldingModel(quantity, pricePaise);
      } else {
        final oldTotal = holding.quantity * holding.averagePricePaise;

        final newQuantity = holding.quantity + quantity;

        holding.averagePricePaise = ((oldTotal + totalPaise) / newQuantity)
            .round();

        holding.quantity = newQuantity;
      }
    } else if (side == 'SELL') {
      final holding = holdings[symbol];

      if (holding == null || holding.quantity < quantity) {
        return 'Insufficient holdings';
      }

      walletPaise += totalPaise;
      holding.quantity -= quantity;

      if (holding.quantity == 0) {
        holdings.remove(symbol);
      }
    } else {
      return 'Invalid order side';
    }

    orders.insert(
      0,
      OrderModel(
        symbol: symbol,
        side: side,
        quantity: quantity,
        pricePaise: pricePaise,
        time: DateTime.now(),
      ),
    );
    holdingsRevision.value++;

    await saveData();

    return null;
  }

  void stop() {
    timer?.cancel();
    timer = null;
  }
}
