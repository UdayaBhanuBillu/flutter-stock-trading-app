class StockModel {
  final String symbol;
  final String name;
  final double price;
  final double change;

  const StockModel(this.symbol, this.name, this.price, this.change);

  static const List<StockModel> stocks = [
    StockModel('RELIANCE', 'Reliance Industries', 1548.50, 1.25),
    StockModel('TCS', 'Tata Consultancy Services', 3420.80, -0.45),
    StockModel('INFY', 'Infosys Limited', 1625.30, 0.82),
    StockModel('HDFCBANK', 'HDFC Bank', 1780.20, 0.65),
    StockModel('ICICIBANK', 'ICICI Bank', 1245.60, -0.32),
    StockModel('SBIN', 'State Bank of India', 825.40, 1.10),
    StockModel('ITC', 'ITC Limited', 435.75, -0.20),
    StockModel('LT', 'Larsen & Toubro', 3650.00, 0.95),
    StockModel('BHARTIARTL', 'Bharti Airtel', 1890.25, 0.55),
    StockModel('AXISBANK', 'Axis Bank', 1120.80, -0.60),
  ];

  static StockModel getStock(String symbol) =>
      stocks.firstWhere((s) => s.symbol == symbol);
}

class WatchlistModel {
  String name;
  List<String> symbols;

  WatchlistModel(this.name, [List<String>? symbols]) : symbols = symbols ?? [];

  Map<String, dynamic> toJson() => {'name': name, 'symbols': symbols};

  factory WatchlistModel.fromJson(Map<String, dynamic> json) {
    return WatchlistModel(json['name'], List<String>.from(json['symbols']));
  }
}

class MarketQuote {
  final double price;
  final double basePrice;
  final bool isUp;

  const MarketQuote(this.price, this.basePrice, this.isUp);

  double get change => price - basePrice;

  double get changePercent => basePrice == 0 ? 0 : (change / basePrice) * 100;
}

class HoldingModel {
  int quantity;
  int averagePricePaise;

  HoldingModel(this.quantity, this.averagePricePaise);

  Map<String, dynamic> toJson() => {
    'quantity': quantity,
    'averagePricePaise': averagePricePaise,
  };

  factory HoldingModel.fromJson(Map<String, dynamic> json) {
    return HoldingModel(json['quantity'], json['averagePricePaise']);
  }
}

class OrderModel {
  final String symbol;
  final String side;
  final int quantity;
  final int pricePaise;
  final DateTime time;

  OrderModel({
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.pricePaise,
    required this.time,
  });

  Map<String, dynamic> toJson() => {
    'symbol': symbol,
    'side': side,
    'quantity': quantity,
    'pricePaise': pricePaise,
    'time': time.toIso8601String(),
  };

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      symbol: json['symbol'],
      side: json['side'],
      quantity: json['quantity'],
      pricePaise: json['pricePaise'],
      time: DateTime.parse(json['time']),
    );
  }
}
