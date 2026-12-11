import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:atradeassessment/service.dart/appservice.dart';
import 'package:atradeassessment/model/appmodel.dart';

class BuySellScreen extends StatefulWidget {
  final String symbol;

  BuySellScreen({super.key, required this.symbol});

  @override
  State<BuySellScreen> createState() => _BuySellScreenState();
}

class _BuySellScreenState extends State<BuySellScreen> {
  final MarketService service = MarketService.instance;
  final TextEditingController quantityController = TextEditingController(
    text: '1',
  );

  bool isBuy = true;
  bool loading = true;
  bool submitting = false;
  String? errorMessage;

  int get quantity => int.tryParse(quantityController.text) ?? 0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    await service.loadData();
    if (mounted) setState(() => loading = false);
  }

  String money(double value) => '₹${value.toStringAsFixed(2)}';

  void updateQuantity(int value) {
    if (value < 1) return;

    quantityController.text = value.toString();
    setState(() => errorMessage = null);
  }

  Future<void> placeOrder() async {
    if (submitting) return;

    final qty = quantity;
    if (qty <= 0) {
      setState(() => errorMessage = 'Please enter a valid quantity');
      return;
    }

    final holding = service.holdings[widget.symbol];

    if (!isBuy && (holding == null || holding.quantity < qty)) {
      setState(() => errorMessage = 'Not enough shares available to sell');
      return;
    }

    final currentPrice = service.getPrice(widget.symbol);
    final totalPaise = (currentPrice * 100).round() * qty;

    if (isBuy && totalPaise > service.walletPaise) {
      setState(() => errorMessage = 'Insufficient wallet balance');
      return;
    }

    setState(() {
      submitting = true;
      errorMessage = null;
    });

    final result = await service.executeOrder(
      widget.symbol,
      isBuy ? 'BUY' : 'SELL',
      qty,
    );

    if (!mounted) return;

    setState(() => submitting = false);

    if (result != null) {
      setState(() => errorMessage = result);
      return;
    }

    final order = service.orders.first;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderConfirmationScreen(
          symbol: order.symbol,
          side: order.side,
          quantity: order.quantity,
          price: order.pricePaise / 100,
        ),
      ),
    );
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stock = StockModel.getStock(widget.symbol);

    return Scaffold(
      backgroundColor: Color(0xffF4F6FA),
      appBar: AppBar(
        backgroundColor: Color(0xff101B2D),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Place Order',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : ValueListenableBuilder<MarketQuote>(
              valueListenable: service.quote(widget.symbol),
              builder: (context, quote, child) {
                final total = quote.price * quantity;
                final available =
                    service.holdings[widget.symbol]?.quantity ?? 0;

                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Color(0xff101B2D),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        height: 48,
                                        width: 48,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.show_chart,
                                          color: Color(0xff38D996),
                                          size: 28,
                                        ),
                                      ),
                                      SizedBox(width: 13),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              stock.symbol,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 19,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              stock.name,
                                              style: TextStyle(
                                                color: Colors.white60,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.circle,
                                        color: Color.fromARGB(255, 238, 82, 39),
                                        size: 9,
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        'LIVE',
                                        style: TextStyle(
                                          color: Color.fromARGB(
                                            255,
                                            238,
                                            82,
                                            39,
                                          ),
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 24),
                                  Text(
                                    'CURRENT MARKET PRICE',
                                    style: TextStyle(
                                      color: Colors.white60,
                                      fontSize: 11,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  SizedBox(height: 7),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        money(quote.price),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 29,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Padding(
                                        padding: EdgeInsets.only(bottom: 5),
                                        child: Text(
                                          '${quote.changePercent >= 0 ? '+' : ''}${quote.changePercent.toStringAsFixed(2)}%',
                                          style: TextStyle(
                                            color: quote.changePercent >= 0
                                                ? Color(0xff38D996)
                                                : Color(0xffFF7777),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 20),

                            Text(
                              'Select Transaction',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 12),
                            Container(
                              padding: EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Row(
                                children: [
                                  Expanded(child: sideButton('BUY', true)),
                                  SizedBox(width: 6),
                                  Expanded(child: sideButton('SELL', false)),
                                ],
                              ),
                            ),

                            SizedBox(height: 20),

                            infoCard(
                              icon: isBuy
                                  ? Icons.account_balance_wallet_outlined
                                  : Icons.inventory_2_outlined,
                              title: isBuy
                                  ? 'Available Wallet Balance'
                                  : 'Available Shares',
                              value: isBuy
                                  ? money(service.walletPaise / 100)
                                  : '$available shares',
                            ),

                            SizedBox(height: 22),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Quantity',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (!isBuy)
                                  Text(
                                    'Available: $available',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: 12),

                            Row(
                              children: [
                                quantityButton(
                                  Icons.remove,
                                  () => updateQuantity(quantity - 1),
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: quantityController,
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: Colors.white,
                                      hintText: 'Enter quantity',
                                      contentPadding: EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(13),
                                        borderSide: BorderSide(
                                          color: Color(0xffE1E6ED),
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(13),
                                        borderSide: BorderSide(
                                          color: Color(0xffE1E6ED),
                                        ),
                                      ),
                                    ),
                                    onChanged: (_) {
                                      setState(() => errorMessage = null);
                                    },
                                  ),
                                ),
                                SizedBox(width: 10),
                                quantityButton(
                                  Icons.add,
                                  () => updateQuantity(quantity + 1),
                                ),
                              ],
                            ),

                            SizedBox(height: 22),

                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: Color(0xffE5EAF0)),
                              ),
                              child: Column(
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'Order Summary',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 18),
                                  summaryRow('Stock', stock.symbol),
                                  SizedBox(height: 12),
                                  summaryRow(
                                    'Price per share',
                                    money(quote.price),
                                  ),
                                  SizedBox(height: 12),
                                  summaryRow('Quantity', '$quantity'),
                                  Divider(height: 25),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Estimated Total',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        money(total),
                                        style: TextStyle(
                                          color: isBuy
                                              ? Color(0xff079B64)
                                              : Color(0xffE34E55),
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 7),
                                  Text(
                                    'Final execution price will be the live price at order submission.',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            if (errorMessage != null) ...[
                              SizedBox(height: 15),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(13),
                                decoration: BoxDecoration(
                                  color: Color(0xffffeeee),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      color: Colors.red,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        errorMessage!,
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    Container(
                      padding: EdgeInsets.fromLTRB(18, 14, 18, 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x10000000),
                            blurRadius: 12,
                            offset: Offset(0, -3),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: submitting ? null : placeOrder,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isBuy
                                ? Color(0xff079B64)
                                : Color(0xffE34E55),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: submitting
                              ? SizedBox(
                                  height: 23,
                                  width: 23,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  isBuy
                                      ? 'BUY ${stock.symbol}'
                                      : 'SELL ${stock.symbol}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget sideButton(String title, bool buy) {
    final selected = isBuy == buy;
    final color = buy ? Color(0xff079B64) : Color(0xffE34E55);

    return GestureDetector(
      onTap: () {
        setState(() {
          isBuy = buy;
          errorMessage = null;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: selected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black54,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget infoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xffE5EAF0)),
      ),
      child: Row(
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: Color(0xffE9F7F1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Color(0xff079B64)),
          ),
          SizedBox(width: 13),
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
          Text(
            value,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget quantityButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 52,
        width: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Color(0xffE1E6ED)),
        ),
        child: Icon(icon, color: Color(0xff26364A)),
      ),
    );
  }

  Widget summaryRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyle(color: Colors.grey, fontSize: 13)),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ],
    );
  }
}

class OrderConfirmationScreen extends StatelessWidget {
  final String symbol;
  final String side;
  final int quantity;
  final double price;

  OrderConfirmationScreen({
    super.key,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    final total = price * quantity;
    final isBuy = side == 'BUY';

    return Scaffold(
      backgroundColor: Color(0xffF4F6FA),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(22),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Column(
                children: [
                  Container(
                    height: 85,
                    width: 85,
                    decoration: BoxDecoration(
                      color: Color(0xffE4F8EF),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Icon(
                      Icons.check_circle,
                      color: Color(0xff079B64),
                      size: 65,
                    ),
                  ),
                  SizedBox(height: 22),
                  Text(
                    'Order Successful!',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Your ${side.toLowerCase()} order has been executed.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  SizedBox(height: 28),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Color(0xffF4F6FA),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          side,
                          style: TextStyle(
                            color: isBuy
                                ? Color(0xff079B64)
                                : Color(0xffE34E55),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          symbol,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 18),
                        summaryRowStatic('Quantity', '$quantity shares'),
                        SizedBox(height: 12),
                        summaryRowStatic(
                          'Execution Price',
                          '₹${price.toStringAsFixed(2)}',
                        ),
                        Divider(height: 25),
                        summaryRowStatic(
                          'Total Amount',
                          '₹${total.toStringAsFixed(2)}',
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 53,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xff101B2D),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Done',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget summaryRowStatic(String title, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: TextStyle(color: Colors.grey, fontSize: 13)),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: bold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
