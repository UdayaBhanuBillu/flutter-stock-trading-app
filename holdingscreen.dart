import 'package:flutter/material.dart';
import 'package:atradeassessment/model/appmodel.dart';
import 'package:atradeassessment/screens/buysellpage.dart';
import 'package:atradeassessment/service.dart/appservice.dart';

class HoldingsScreen extends StatefulWidget {
  final VoidCallback onExploreStocks;

  HoldingsScreen({super.key, required this.onExploreStocks});

  @override
  State<HoldingsScreen> createState() => _HoldingsScreenState();
}

enum HoldingSort { pnl, symbol, currentValue }

class _HoldingsScreenState extends State<HoldingsScreen> {
  final MarketService service = MarketService.instance;

  HoldingSort selectedSort = HoldingSort.pnl;

  static const Color background = Color(0xFF0B1020);
  static const Color cardColor = Color(0xFF151D33);
  static const Color purple = Color(0xFF7047FF);
  static const Color green = Color(0xFF00C981);
  static const Color red = Color(0xFFFF4D61);
  static const Color muted = Color(0xFF9BA9D5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ValueListenableBuilder<int>(
          valueListenable: service.holdingsRevision,
          builder: (context, revision, child) {
            final symbols = _sortedSymbols();

            if (symbols.isEmpty) return _emptyState();

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _header()),
                SliverToBoxAdapter(child: _summary()),
                SliverToBoxAdapter(child: _sortOptions()),
                SliverPadding(
                  padding: EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final symbol = symbols[index];

                      return HoldingTile(
                        key: ValueKey(symbol),
                        symbol: symbol,
                        service: service,
                        onTap: () => _openTrade(symbol),
                      );
                    }, childCount: symbols.length),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: EdgeInsets.all(20),
      child: Row(
        children: [
          Icon(Icons.account_balance_wallet, color: purple, size: 32),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Holdings',
                  style: TextStyle(
                    color: background,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Your Portfolio Overview',
                  style: TextStyle(color: background, fontSize: 12),
                ),
              ],
            ),
          ),
          Icon(Icons.circle, color: green, size: 10),
          SizedBox(width: 5),
          Text(
            'LIVE',
            style: TextStyle(color: green, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _summary() {
    final invested = _totalInvested();
    final current = _totalCurrent();
    final pnl = current - invested;
    final percent = invested == 0 ? 0.0 : pnl / invested * 100;
    final color = pnl >= 0 ? green : red;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF18365A), Color(0xFF30145C)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Total P&L', style: TextStyle(color: muted)),
          SizedBox(height: 8),
          Text(
            '${pnl >= 0 ? '+' : '-'}${_money(pnl.abs())}',
            style: TextStyle(
              color: color,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '${percent >= 0 ? '+' : ''}${percent.toStringAsFixed(2)}%',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
          Divider(color: Colors.white24, height: 30),
          Row(
            children: [
              Expanded(child: _summaryItem('Invested', invested)),
              Expanded(child: _summaryItem('Current Value', current)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String title, int value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(color: muted, fontSize: 12)),
        SizedBox(height: 6),
        Text(
          _money(value),
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _sortOptions() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        children: [
          _sortButton('P&L ↓', HoldingSort.pnl),
          _sortButton('Symbol', HoldingSort.symbol),
          _sortButton('Value ↓', HoldingSort.currentValue),
        ],
      ),
    );
  }

  Widget _sortButton(String title, HoldingSort sort) {
    final selected = selectedSort == sort;

    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: GestureDetector(
          onTap: () => setState(() => selectedSort = sort),
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: selected ? purple : cardColor,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.show_chart, color: purple, size: 75),
            SizedBox(height: 18),
            Text(
              'No Holdings Yet!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Start investing to build your portfolio',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
            SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: widget.onExploreStocks,
              icon: Icon(Icons.explore),
              label: Text('Explore Stocks'),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _sortedSymbols() {
    final symbols = service.holdings.keys.toList();

    if (selectedSort == HoldingSort.symbol) {
      symbols.sort();
    } else if (selectedSort == HoldingSort.currentValue) {
      symbols.sort((a, b) => _currentValue(b).compareTo(_currentValue(a)));
    } else {
      symbols.sort((a, b) => _pnl(b).compareTo(_pnl(a)));
    }

    return symbols;
  }

  int _totalInvested() {
    return service.holdings.values.fold(
      0,
      (sum, holding) => sum + holding.quantity * holding.averagePricePaise,
    );
  }

  int _totalCurrent() {
    return service.holdings.keys.fold(
      0,
      (sum, symbol) => sum + _currentValue(symbol),
    );
  }

  int _currentValue(String symbol) {
    final holding = service.holdings[symbol];
    if (holding == null) return 0;

    final price = (service.getPrice(symbol) * 100).round();
    return holding.quantity * price;
  }

  int _pnl(String symbol) {
    final holding = service.holdings[symbol];
    if (holding == null) return 0;

    return _currentValue(symbol) -
        (holding.quantity * holding.averagePricePaise);
  }

  String _money(int paise) => '₹${(paise / 100).toStringAsFixed(2)}';

  void _openTrade(String symbol) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => BuySellScreen(symbol: symbol)),
    );
  }
}

class HoldingTile extends StatelessWidget {
  final String symbol;
  final MarketService service;
  final VoidCallback onTap;

  HoldingTile({
    super.key,
    required this.symbol,
    required this.service,
    required this.onTap,
  });

  static const green = Color(0xFF00C981);
  static const red = Color(0xFFFF4D61);
  static const muted = Color(0xFF9BA9D5);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<MarketQuote>(
      valueListenable: service.quote(symbol),
      builder: (context, quote, child) {
        final holding = service.holdings[symbol];
        if (holding == null) return const SizedBox.shrink();

        final ltp = (quote.price * 100).round();
        final invested = holding.quantity * holding.averagePricePaise;
        final current = holding.quantity * ltp;
        final pnl = current - invested;
        final percent = invested == 0 ? 0.0 : pnl / invested * 100;
        final color = pnl >= 0 ? green : red;

        return Container(
          margin: EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Color(0xFF151D33),
            borderRadius: BorderRadius.circular(18),
          ),
          child: ListTile(
            onTap: onTap,
            contentPadding: EdgeInsets.all(14),
            title: Text(
              symbol,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                '${holding.quantity} shares  •  Avg ${_money(holding.averagePricePaise)}',
                style: TextStyle(color: muted, fontSize: 11),
              ),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _money(ltp),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  '${pnl >= 0 ? '+' : '-'}${_money(pnl.abs())}',
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${percent >= 0 ? '+' : ''}${percent.toStringAsFixed(2)}%',
                  style: TextStyle(color: color, fontSize: 11),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _money(int paise) => '₹${(paise / 100).toStringAsFixed(2)}';
}
