import 'dart:convert';
import 'package:atradeassessment/screens/buysellpage.dart';
import 'package:atradeassessment/service.dart/appservice.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/appmodel.dart';

class WatchlistScreen extends StatefulWidget {
  WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  final MarketService service = MarketService.instance;

  final Color navy = Color.fromARGB(255, 27, 92, 224);
  final Color green = Color(0xFF16A36A);
  final Color background = Color(0xFFF4F7FA);
  final Color red = Color(0xFFE34B59);

  List<WatchlistModel> watchlists = [];
  int selectedIndex = 0;
  bool loading = true;

  WatchlistModel get currentWatchlist => watchlists[selectedIndex];

  List<String> get selectedStocks => currentWatchlist.symbols;

  @override
  void initState() {
    super.initState();
    service.start();
    loadWatchlists();
  }

  Future<void> loadWatchlists() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('watchlists');

    if (data != null) {
      try {
        final decoded = jsonDecode(data) as List;

        watchlists = decoded.map((item) {
          return WatchlistModel.fromJson(Map<String, dynamic>.from(item));
        }).toList();

        for (final list in watchlists) {
          list.symbols = list.symbols
              .where(
                (symbol) =>
                    StockModel.stocks.any((stock) => stock.symbol == symbol),
              )
              .toSet()
              .toList();
        }
      } catch (_) {
        watchlists = [];
      }
    }

    if (watchlists.isEmpty) {
      watchlists = [
        WatchlistModel(
          'My Watchlist',
          StockModel.stocks.map((stock) => stock.symbol).toList(),
        ),
      ];
      await saveWatchlists();
    }

    if (!mounted) return;

    setState(() {
      selectedIndex = 0;
      loading = false;
    });
  }

  Future<void> saveWatchlists() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'watchlists',
      jsonEncode(watchlists.map((list) => list.toJson()).toList()),
    );
  }

  Future<void> editWatchlist({int? index}) async {
    String name = index == null ? '' : watchlists[index].name;

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(index == null ? 'Create Watchlist' : 'Rename Watchlist'),
          content: TextField(
            autofocus: true,
            controller: TextEditingController(text: name),
            onChanged: (value) => name = value.trim(),
            decoration: InputDecoration(
              hintText: 'Enter watchlist name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (name.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, name.trim());
                }
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );

    if (result == null || result.trim().isEmpty) return;

    setState(() {
      if (index == null) {
        watchlists.add(WatchlistModel(result));
        selectedIndex = watchlists.length - 1;
      } else {
        watchlists[index].name = result;
      }
    });

    await saveWatchlists();
  }

  Future<void> deleteWatchlist(int index) async {
    if (watchlists.length == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('At least one watchlist is required')),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete Watchlist?'),
        content: Text('Delete "${watchlists[index].name}" permanently?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      watchlists.removeAt(index);

      if (selectedIndex >= watchlists.length) {
        selectedIndex = watchlists.length - 1;
      } else if (index < selectedIndex) {
        selectedIndex--;
      }
    });

    await saveWatchlists();
  }

  Future<void> addStocks() async {
    final Set<String> tempStocks = Set.from(selectedStocks);

    final result = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SizedBox(
              height: MediaQuery.of(context).size.height * 0.75,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Add Stocks',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(sheetContext, tempStocks.toList());
                          },
                          child: Text('Done'),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1),
                  Expanded(
                    child: ListView.builder(
                      itemCount: StockModel.stocks.length,
                      itemBuilder: (context, index) {
                        final stock = StockModel.stocks[index];

                        return CheckboxListTile(
                          activeColor: green,
                          value: tempStocks.contains(stock.symbol),
                          title: Text(
                            stock.symbol,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(stock.name),
                          onChanged: (value) {
                            setSheetState(() {
                              if (value == true) {
                                tempStocks.add(stock.symbol);
                              } else {
                                tempStocks.remove(stock.symbol);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (result == null) return;

    setState(() {
      currentWatchlist.symbols
        ..clear()
        ..addAll(result);
    });

    await saveWatchlists();
  }

  Future<void> removeStock(String symbol) async {
    setState(() {
      currentWatchlist.symbols.remove(symbol);
    });

    await saveWatchlists();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$symbol removed from watchlist'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> reorderStocks(int oldIndex, int newIndex) async {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex--;
      }

      final stock = currentWatchlist.symbols.removeAt(oldIndex);
      currentWatchlist.symbols.insert(newIndex, stock);
    });

    await saveWatchlists();
  }

  void showStockMenu(String symbol) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: ListTile(
          leading: Icon(Icons.remove_circle_outline, color: Colors.red),
          title: Text('Remove from Watchlist'),
          onTap: () {
            Navigator.pop(context);
            removeStock(symbol);
          },
        ),
      ),
    );
  }

  Widget watchlistMenu(int index) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: Colors.black54),
      onSelected: (value) {
        if (value == 'rename') {
          editWatchlist(index: index);
        } else if (value == 'delete') {
          deleteWatchlist(index);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'rename',
          child: Row(
            children: [
              Icon(Icons.edit, size: 19),
              SizedBox(width: 10),
              Text('Rename'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.red, size: 19),
              SizedBox(width: 10),
              Text('Delete'),
            ],
          ),
        ),
      ],
    );
  }

  Widget stockRow(String symbol) {
    final stock = StockModel.getStock(symbol);

    return ValueListenableBuilder<MarketQuote>(
      key: ValueKey(symbol),
      valueListenable: service.quote(symbol),
      builder: (context, quote, child) {
        final isPositive = quote.change >= 0;
        final changeColor = isPositive ? green : red;
        final tickColor = quote.isUp ? green : red;

        return Container(
          key: ValueKey('row_$symbol'),
          margin: EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Color(0xFFE8EDF2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.025),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BuySellScreen(symbol: stock.symbol),
                      ),
                    );
                  },
                  child: Padding(
                    padding: EdgeInsets.all(15),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 23,
                          backgroundColor: Color(0xFFEAF5EF),
                          child: Text(
                            stock.symbol.substring(0, 1),
                            style: TextStyle(
                              color: navy,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                stock.symbol,
                                style: TextStyle(
                                  color: navy,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                stock.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Color(0xFF84909D),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 5),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            AnimatedContainer(
                              duration: Duration(milliseconds: 180),
                              padding: EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: tickColor.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '₹${quote.price.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: navy,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              '${isPositive ? '+' : ''}'
                              '${quote.change.toStringAsFixed(2)} '
                              '(${isPositive ? '+' : ''}'
                              '${quote.changePercent.toStringAsFixed(2)}%)',
                              style: TextStyle(
                                color: changeColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Remove stock',
                onPressed: () => showStockMenu(symbol),
                icon: Icon(Icons.more_vert, color: Color(0xFF98A2B3)),
              ),
              SizedBox(width: 5),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          ' 021 Trading App',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Add stocks',
            onPressed: addStocks,
            icon: Icon(Icons.add),
          ),
          IconButton(
            tooltip: 'Create watchlist',
            onPressed: () => editWatchlist(),
            icon: Icon(Icons.create_new_folder_outlined),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(22, 20, 22, 22),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MARKET OVERVIEW',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),

                SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.circle, color: green, size: 9),
                    SizedBox(width: 7),
                    Text(
                      'Market Live',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(
            height: 66,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              itemCount: watchlists.length,
              itemBuilder: (context, index) {
                final isSelected = selectedIndex == index;

                return Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text(watchlists[index].name),
                        selected: isSelected,
                        selectedColor: green.withOpacity(0.15),
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: isSelected ? green : navy,
                          fontWeight: FontWeight.w600,
                        ),
                        side: BorderSide(
                          color: isSelected ? green : Color(0xFFE1E6EC),
                        ),
                        onSelected: (_) {
                          setState(() {
                            selectedIndex = index;
                          });
                        },
                      ),
                      watchlistMenu(index),
                    ],
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: EdgeInsets.fromLTRB(18, 10, 18, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  currentWatchlist.name,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                Text(
                  '${selectedStocks.length} Stocks',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),

          Expanded(
            child: selectedStocks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.show_chart,
                          size: 55,
                          color: Colors.grey.shade400,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No stocks added',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Add stocks to get started',
                          style: TextStyle(color: Colors.grey),
                        ),
                        SizedBox(height: 15),
                        ElevatedButton.icon(
                          onPressed: addStocks,
                          icon: Icon(Icons.add),
                          label: Text('Add Stocks'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                : ReorderableListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    itemCount: selectedStocks.length,
                    onReorder: reorderStocks,
                    buildDefaultDragHandles: true,
                    itemBuilder: (context, index) {
                      final symbol = selectedStocks[index];

                      return stockRow(symbol);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
