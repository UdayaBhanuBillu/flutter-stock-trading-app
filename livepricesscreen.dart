import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:atradeassessment/model/appmodel.dart';
import 'package:atradeassessment/service.dart/appservice.dart';

class LivePricesScreen extends StatefulWidget {
  LivePricesScreen({super.key});

  @override
  State<LivePricesScreen> createState() => _LivePricesScreenState();
}

class _LivePricesScreenState extends State<LivePricesScreen> {
  final MarketService service = MarketService.instance;

  @override
  void initState() {
    super.initState();

    service.start();
  }

  String money(double value) => '₹${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF3F6FA),
      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 49, 110, 232),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Live Market',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: Row(
              children: [
                Icon(Icons.circle, color: Color(0xff38D996), size: 10),
                SizedBox(width: 6),
                Text(
                  'LIVE',
                  style: TextStyle(
                    color: Color(0xff38D996),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(18, 18, 18, 25),
            decoration: BoxDecoration(
              color: Color.fromARGB(255, 49, 110, 232),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MARKET OVERVIEW',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 11,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Track your stocks',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: headerCard(
                        Icons.show_chart,
                        'Stocks',
                        '${StockModel.stocks.length}',
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: headerCard(
                        Icons.speed,
                        'Update Rate',
                        '${(1000 / MarketService.tickRate).toStringAsFixed(0)} / sec',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(18, 20, 18, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'All Stocks',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff17263C),
                  ),
                ),
                Text(
                  '${StockModel.stocks.length} instruments',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 20),
              itemCount: StockModel.stocks.length,
              itemBuilder: (context, index) {
                final stock = StockModel.stocks[index];

                return LivePriceRow(
                  key: ValueKey(stock.symbol),
                  stock: stock,
                  priceListenable: service.quote(stock.symbol),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget headerCard(IconData icon, String title, String value) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.09),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Color(0xff38D996), size: 23),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: Colors.white60, fontSize: 11),
                ),
                SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LivePriceRow extends StatefulWidget {
  final StockModel stock;
  final ValueListenable<MarketQuote> priceListenable;

  LivePriceRow({super.key, required this.stock, required this.priceListenable});

  @override
  State<LivePriceRow> createState() => _LivePriceRowState();
}

class _LivePriceRowState extends State<LivePriceRow> {
  late MarketQuote quote;
  Timer? flashTimer;
  Color flashColor = Colors.transparent;

  @override
  void initState() {
    super.initState();

    quote = widget.priceListenable.value;
    widget.priceListenable.addListener(onPriceUpdate);
  }

  void onPriceUpdate() {
    final newQuote = widget.priceListenable.value;

    if (!mounted) return;

    setState(() {
      quote = newQuote;
      flashColor = newQuote.isUp ? Color(0xffDDF8E9) : Color(0xffFFE3E3);
    });

    flashTimer?.cancel();
    flashTimer = Timer(Duration(milliseconds: 350), () {
      if (mounted) {
        setState(() {
          flashColor = Colors.transparent;
        });
      }
    });
  }

  @override
  void dispose() {
    widget.priceListenable.removeListener(onPriceUpdate);
    flashTimer?.cancel();
    super.dispose();
  }

  String money(double value) => '₹${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final positive = quote.change >= 0;
    final movementColor = positive ? Color(0xff079B64) : Color(0xffE34E55);

    return AnimatedContainer(
      duration: Duration(milliseconds: 250),
      margin: EdgeInsets.only(bottom: 11),
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 17),
      decoration: BoxDecoration(
        color: flashColor == Colors.transparent ? Colors.white : flashColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Color(0xffE8ECF1)),
      ),
      child: Row(
        children: [
          // STOCK ICON
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: Color(0xffEEF2F8),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(Icons.show_chart, color: movementColor, size: 25),
          ),

          SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.stock.symbol,
                  style: TextStyle(
                    color: Color(0xff17263C),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      positive ? Icons.arrow_upward : Icons.arrow_downward,
                      color: movementColor,
                      size: 13,
                    ),
                    SizedBox(width: 3),
                    Text(
                      '${positive ? '+' : ''}${quote.change.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: movementColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 6),
                    Text(
                      '${positive ? '+' : ''}${quote.changePercent.toStringAsFixed(2)}%',
                      style: TextStyle(
                        color: movementColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                money(quote.price),
                style: TextStyle(
                  color: Color(0xff17263C),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              Text('LTP', style: TextStyle(color: Colors.grey, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}
