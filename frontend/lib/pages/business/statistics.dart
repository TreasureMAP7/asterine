import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:frontend/config/theme.dart';
import 'package:frontend/services/order.dart';

class BusinessStatisticsPage extends StatefulWidget {
  const new({super.key});

  @override
  State<BusinessStatisticsPage> createState() => _BusinessStatisticsPageState();
}

class _BusinessStatisticsPageState extends State<BusinessStatisticsPage> {
  Map<String, dynamic> _stats = {};
  List<Map<String, dynamic>> _dailySales = [];
  List<Map<String, dynamic>> _bestSelling = [];

  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await OrderService.getOrderStatistics();

      if (!mounted) return;
      setState(() {
        _stats = Map<String, dynamic>.from(response['statistics'] ?? {});
        _dailySales = List<Map<String, dynamic>>.from(
          response['dailySales'] ?? [],
        );
        _bestSelling = List<Map<String, dynamic>>.from(
          response['bestSellingProducts'] ?? [],
        );
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  String _formatCurrency(dynamic value) {
    final amount = double.tryParse(value?.toString() ?? '0')?.round() ?? 0;
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  String _formatCompact(dynamic value) {
    final amount = double.tryParse(value?.toString() ?? '0') ?? 0;
    if (amount >= 1000000000)
      return '${(amount / 1000000000).toStringAsFixed(1)}B';
    if (amount >= 1000000) return '${(amount / 1000000).toStringAsFixed(1)}M';
    if (amount >= 1000) return '${(amount / 1000).toStringAsFixed(0)}K';
    return amount.toStringAsFixed(0);
  }

  String _formatDateShort(String date) {
    try {
      final parsed = DateTime.parse(date);
      return '${parsed.day}/${parsed.month}';
    } catch (_) {
      return date;
    }
  }

  Widget _buildGroupHeader(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value, {
    IconData? icon,
    Color? color,
  }) {
    final accent = color ?? AppColor.businessMain;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withAlpha(18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withAlpha(50)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: accent),
            const SizedBox(height: 6),
          ],
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: accent,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 11),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewGroup() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildGroupHeader("Overview", subtitle: "Overall business performance"),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.7,
          children: [
            _buildStatCard(
              "Total Orders",
              "${_stats['totalOrders'] ?? 0}",
              icon: Icons.receipt_long,
            ),
            _buildStatCard(
              "Total Revenue",
              "Rp ${_formatCompact(_stats['totalRevenue'])}",
              icon: Icons.payments,
              color: Colors.green,
            ),
            _buildStatCard(
              "Avg. Order Value",
              "Rp ${_formatCompact(_stats['averageOrderValue'])}",
              icon: Icons.trending_up,
            ),
            _buildStatCard(
              "Items Sold",
              "${_stats['totalItemsSold'] ?? 0}",
              icon: Icons.inventory_2,
            ),
            _buildStatCard(
              "Average Rating",
              "${_stats['averageRating'] ?? 0} / 5",
              icon: Icons.star,
              color: Colors.amber,
            ),
            _buildStatCard(
              "Total Ratings",
              "${_stats['totalRatings'] ?? 0}",
              icon: Icons.reviews,
              color: Colors.amber,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusGroup() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildGroupHeader("Order Status", subtitle: "Breakdown by status"),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.9,
          children: [
            _buildStatCard(
              "Pending",
              "${_stats['pendingOrders'] ?? 0}",
              icon: Icons.hourglass_empty,
              color: Colors.orange,
            ),
            _buildStatCard(
              "Preparing",
              "${_stats['preparingOrders'] ?? 0}",
              icon: Icons.soup_kitchen,
              color: Colors.blue,
            ),
            _buildStatCard(
              "Completed",
              "${_stats['completedOrders'] ?? 0}",
              icon: Icons.check_circle,
              color: Colors.green,
            ),
            _buildStatCard(
              "Cancelled",
              "${_stats['cancelledOrders'] ?? 0}",
              icon: Icons.cancel,
              color: Colors.red,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRevenueGroup() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildGroupHeader("Revenue Trend", subtitle: "Daily sales performance"),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColor.businessMain,
                AppColor.businessMain.withAlpha(180),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Average Daily Revenue",
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                "Rp ${_formatCurrency(_stats['averageDailyRevenue'])}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        if (_dailySales.isEmpty)
          Container(
            height: 180,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              "No sales data yet",
              style: TextStyle(color: Colors.grey),
            ),
          )
        else
          SizedBox(height: 220, child: _buildLineChart()),
      ],
    );
  }

  Widget _buildLineChart() {
    final spots = <FlSpot>[];
    double maxY = 0;

    for (int i = 0; i < _dailySales.length; i++) {
      final revenue =
          double.tryParse(_dailySales[i]['revenue']?.toString() ?? '0') ?? 0;
      spots.add(FlSpot(i.toDouble(), revenue));
      if (revenue > maxY) maxY = revenue;
    }

    final chartMaxY = maxY == 0 ? 100000.0 : maxY * 1.25;
    final interval = chartMaxY / 4;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (_dailySales.length - 1).toDouble(),
        minY: 0,
        maxY: chartMaxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: interval,
          getDrawingHorizontalLine: (value) =>
              FlLine(color: Colors.grey.shade300, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              interval: interval,
              getTitlesWidget: (value, meta) {
                if (value == chartMaxY) return const SizedBox();
                return Text(
                  _formatCompact(value),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 10),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= _dailySales.length) {
                  return const SizedBox();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _formatDateShort(_dailySales[index]['date']),
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 10),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final data = _dailySales[spot.x.toInt()];
                return LineTooltipItem(
                  "${_formatDateShort(data['date'])}\n"
                  "Rp ${_formatCurrency(data['revenue'])}\n"
                  "${data['orderCount']} order(s)",
                  const TextStyle(color: Colors.white, fontSize: 12),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: AppColor.businessMain,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                radius: 4,
                color: Colors.white,
                strokeWidth: 2,
                strokeColor: AppColor.businessMain,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: AppColor.businessMain.withAlpha(40),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBestSellingGroup() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildGroupHeader(
          "Best Selling Products",
          subtitle: "Top performers by units sold",
        ),
        const SizedBox(height: 12),
        if (_bestSelling.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              "No products sold yet",
              style: TextStyle(color: Colors.grey),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _bestSelling.length,
            itemBuilder: (context, index) {
              final product = _bestSelling[index];
              final isTopThree = index < 3;

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isTopThree
                          ? AppColor.businessMain.withAlpha(25)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "${index + 1}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isTopThree
                            ? AppColor.businessMain
                            : Colors.grey.shade700,
                      ),
                    ),
                  ),
                  title: Text(
                    product['productName'] ?? 'Unknown',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    "${product['totalSold'] ?? 0} sold",
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  trailing: Text(
                    "Rp ${_formatCompact(product['totalRevenue'])}",
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Statistics")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: loadStatistics,
                      icon: const Icon(Icons.refresh),
                      label: const Text("Retry"),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: loadStatistics,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildOverviewGroup(),
                    const Divider(height: 40),
                    _buildStatusGroup(),
                    const Divider(height: 40),
                    _buildRevenueGroup(),
                    const Divider(height: 40),
                    _buildBestSellingGroup(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }
}
