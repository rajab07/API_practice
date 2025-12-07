import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';

/// Candle model
class CandleData {
  final double open;
  final double high;
  final double low;
  final double close;
  final DateTime time;

  CandleData({
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.time,
  });
}

class CoinGraphPage extends StatefulWidget {
  final String coinId;
  final String coinName;

  const CoinGraphPage({
    super.key,
    required this.coinId,
    required this.coinName,
  });

  @override
  State<CoinGraphPage> createState() => _CoinGraphPageState();
}

class _CoinGraphPageState extends State<CoinGraphPage> {
  List<CandleData> candleData = [];
  bool isLoading = true;
  Map<String, dynamic>? coinDetails;

  // UI tuning — change if you want thicker / thinner candles
  final double candleWidth = 28.0;
  final double spacing = 6.0;
  final double leftPadding = 10.0;

  // controllers / keys to compute accurate tap position with scrolling
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _chartKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    fetchCoinChartData();
    fetchCoinDetails();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Fetch Candle Data
  Future<void> fetchCoinChartData() async {
    try {
      final url =
          'https://api.coingecko.com/api/v3/coins/${widget.coinId}/market_chart?vs_currency=usd&days=7&interval=daily';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final prices = data['prices'] as List;

        List<CandleData> candles = [];

        for (int i = 0; i < prices.length - 1; i++) {
          final currentPrice = (prices[i][1] as num).toDouble();
          final nextPrice = (prices[i + 1][1] as num).toDouble();
          final timestamp =
              DateTime.fromMillisecondsSinceEpoch((prices[i][0] as num).toInt());

          double high = currentPrice > nextPrice ? currentPrice : nextPrice;
          double low = currentPrice < nextPrice ? currentPrice : nextPrice;
          high *= (1 + 0.02);
          low *= (1 - 0.02);

          candles.add(CandleData(
            open: currentPrice,
            high: high,
            low: low,
            close: nextPrice,
            time: timestamp,
          ));
        }

        setState(() {
          candleData = candles;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint('Error fetching chart: $e');
      setState(() => isLoading = false);
    }
  }

  /// Fetch Coin Details
  Future<void> fetchCoinDetails() async {
    try {
      final url =
          'https://api.coingecko.com/api/v3/coins/${widget.coinId}?localization=false&market_data=true';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        setState(() {
          coinDetails = jsonDecode(response.body);
        });
      }
    } catch (e) {
      debugPrint('Error fetching coin details: $e');
    }
  }

  /// Show centered candle details dialog
  void _showCenteredCandleDialog(CandleData candle) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 300,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      'Candle Details',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Date: ${candle.time.toLocal()}',
                      style: const TextStyle(color: Colors.white70)),
                  Text('Open: \$${candle.open.toStringAsFixed(4)}',
                      style: const TextStyle(color: Colors.white70)),
                  Text('Close: \$${candle.close.toStringAsFixed(4)}',
                      style: const TextStyle(color: Colors.white70)),
                  Text('High: \$${candle.high.toStringAsFixed(4)}',
                      style: const TextStyle(color: Colors.white70)),
                  Text('Low: \$${candle.low.toStringAsFixed(4)}',
                      style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.center,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white),
                      child: const Text('Close', style: TextStyle(
                        color: Colors.black,
                      ),),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Handle tap: convert global tap to chart-local coordinate including scroll offset,
  /// then calculate candle index
  void _handleTapOnChart(TapUpDetails details) {
    if (candleData.isEmpty) return;

    // Get RenderBox of the chart area
    final RenderBox? box = _chartKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;

    // local position inside the chart widget
    final local = box.globalToLocal(details.globalPosition);

    // compute effective x including scroll offset and left padding used in painter/layout
    final scrollOffset = _scrollController.hasClients ? _scrollController.offset : 0.0;
    final effectiveX = local.dx + scrollOffset - leftPadding;

    final double perCandle = candleWidth + spacing;
    final int index = (effectiveX / perCandle).floor();

    if (index >= 0 && index < candleData.length) {
      _showCenteredCandleDialog(candleData[index]);
    }
  }

  Widget _buildCandleChartArea(double height) {
    if (candleData.isEmpty) {
      return const Center(child: Text('No chart data available', style: TextStyle(color: Colors.white)));
    }

    // compute min/max for chart scaling
    double minPrice = candleData.map((c) => c.low).reduce((a, b) => a < b ? a : b);
    double maxPrice = candleData.map((c) => c.high).reduce((a, b) => a > b ? a : b);
    if (minPrice == maxPrice) maxPrice = minPrice + 1.0;
    minPrice *= 0.99;
    maxPrice *= 1.01;

    final perCandle = candleWidth + spacing;
    final totalWidth = leftPadding + candleData.length * perCandle + 20;

    // Use GestureDetector on the chart area and SingleChildScrollView with controller.
    return GestureDetector(
      onTapUp: _handleTapOnChart,
      child: SingleChildScrollView(
        key: _chartKey,
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: SizedBox(
          width: totalWidth < MediaQuery.of(context).size.width ? MediaQuery.of(context).size.width : totalWidth,
          height: height,
          child: CustomPaint(
            size: Size(totalWidth, height),
            painter: _ChartPainter(
              candles: candleData,
              candleWidth: candleWidth,
              spacing: spacing,
              leftPadding: leftPadding,
              minPrice: minPrice,
              maxPrice: maxPrice,
            ),
          ),
        ),
      ),
    );
  }

  /// Safe helper to read coinDetails numeric fields
  double? _safeMarketField(List<String> path) {
    try {
      dynamic cur = coinDetails;
      for (final p in path) {
        if (cur == null) return null;
        cur = cur[p];
      }
      if (cur is num && cur.isFinite) return cur.toDouble();
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: const Color(0xFF494F55),
      appBar: AppBar(
        backgroundColor: const Color(0xFF494F55),
        title: Text(widget.coinName, style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              Container(
                height: height * 0.45,
                padding: const EdgeInsets.all(12),
                child: _buildCandleChartArea(height * 0.45 - 24),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  decoration: BoxDecoration(
                    color: Colors.grey[850],
                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25)),
                  ),
                  child: coinDetails == null
                      ? const Center(child: CircularProgressIndicator())
                      : SingleChildScrollView(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            if (coinDetails?['image']?['large'] != null)
                              Image.network(coinDetails!['image']['large'], height: 40, width: 40, errorBuilder: (_, __, ___) => const Icon(Icons.error, color: Colors.white))
                            else
                              const SizedBox(width: 40, height: 40),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(coinDetails?['name'] ?? widget.coinName, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text((coinDetails?['symbol'] ?? '').toString().toUpperCase(), style: const TextStyle(color: Colors.grey)),
                              ]),
                            ),
                            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                              Text('\$${_safeMarketField(['market_data', 'current_price', 'usd'])?.toStringAsFixed(4) ?? '—'}',
                                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Text(
                                '${_safeMarketField(['market_data', 'price_change_percentage_24h'])?.toStringAsFixed(2) ?? '0.00'}%',
                                style: TextStyle(
                                    color: (_safeMarketField(['market_data', 'price_change_percentage_24h']) ?? 0) >= 0 ? Colors.greenAccent : Colors.redAccent,
                                    fontWeight: FontWeight.bold),
                              ),
                            ]),
                          ]),
                          const SizedBox(height: 16),
                          _statRow('Market Cap', '\$${_safeMarketField(['market_data', 'market_cap', 'usd'])?.toStringAsFixed(0) ?? '—'}'),
                          const SizedBox(height: 8),
                          _statRow('Circulating Supply', '${_safeMarketField(['market_data', 'circulating_supply'])?.toStringAsFixed(0) ?? '—'}'),
                          const SizedBox(height: 8),
                          _statRow('Total Supply', '${_safeMarketField(['market_data', 'total_supply'])?.toStringAsFixed(0) ?? '—'}'),
                          const SizedBox(height: 12),
                          const Text('Description', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(_extractDescription() ?? 'No description.', style: const TextStyle(color: Colors.white70)),
                          const SizedBox(height: 20),
                        ])),
                ),
              ),
            ]),
    );
  }

  Widget _statRow(String label, String value) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: Colors.grey)),
      Text(value, style: const TextStyle(color: Colors.white)),
    ]);
  }

  String? _extractDescription() {
    try {
      final desc = coinDetails?['description']?['en'];
      if (desc == null) return null;
      final clean = desc.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
      return clean.length > 400 ? '${clean.substring(0, 400)}...' : clean;
    } catch (_) {
      return null;
    }
  }
}

/// Custom painter draws wicks + bodies — no interaction handling here
class _ChartPainter extends CustomPainter {
  final List<CandleData> candles;
  final double candleWidth;
  final double spacing;
  final double leftPadding;
  final double minPrice;
  final double maxPrice;

  _ChartPainter({
    required this.candles,
    required this.candleWidth,
    required this.spacing,
    required this.leftPadding,
    required this.minPrice,
    required this.maxPrice,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty) return;

    final paintUp = Paint()..color = Colors.greenAccent;
    final paintDown = Paint()..color = Colors.redAccent;
    final wickPaint = Paint()..color = Colors.grey..strokeWidth = 1.2;

    final range = (maxPrice - minPrice) == 0 ? 1.0 : (maxPrice - minPrice);

    double x = leftPadding;

    for (int i = 0; i < candles.length; i++) {
      final c = candles[i];

      double yOf(double price) => size.height * (1 - (price - minPrice) / range);

      final double highY = yOf(c.high);
      final double lowY = yOf(c.low);
      final double openY = yOf(c.open);
      final double closeY = yOf(c.close);

      final paintBody = c.close >= c.open ? paintUp : paintDown;

      // wick
      canvas.drawLine(Offset(x + candleWidth / 2, highY), Offset(x + candleWidth / 2, lowY), wickPaint);

      // body rect (ensure at least 1 px height)
      final top = openY;
      final bottom = closeY;
      final rect = Rect.fromLTRB(x, top, x + candleWidth, bottom == top ? bottom + 1 : bottom);
      canvas.drawRect(rect, paintBody);

      x += candleWidth + spacing;
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter old) {
    return old.candles != candles || old.candleWidth != candleWidth || old.spacing != spacing;
  }
}
