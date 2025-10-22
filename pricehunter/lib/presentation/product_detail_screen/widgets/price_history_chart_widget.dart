import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class PriceHistoryChartWidget extends StatefulWidget {
  final List<Map<String, dynamic>> priceHistory;

  const PriceHistoryChartWidget({
    super.key,
    required this.priceHistory,
  });

  @override
  State<PriceHistoryChartWidget> createState() =>
      _PriceHistoryChartWidgetState();
}

class _PriceHistoryChartWidgetState extends State<PriceHistoryChartWidget> {
  int _selectedIndex = -1;

  @override
  Widget build(BuildContext context) {
    if (widget.priceHistory.isEmpty) {
      return const SizedBox.shrink();
    }

    final spots = widget.priceHistory.asMap().entries.map((entry) {
      final index = entry.key;
      final data = entry.value;
      return FlSpot(index.toDouble(), (data['price'] as double));
    }).toList();

    final minPrice =
        spots.map((spot) => spot.y).reduce((a, b) => a < b ? a : b);
    final maxPrice =
        spots.map((spot) => spot.y).reduce((a, b) => a > b ? a : b);
    final priceRange = maxPrice - minPrice;

    return Container(
        width: double.infinity,
        padding: EdgeInsets.all(4.w),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Price History',
              style: AppTheme.lightTheme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600)),

          SizedBox(height: 2.h),

          Container(
              height: 30.h,
              width: double.infinity,
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(3.w),
                  border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.outline,
                      width: 1)),
              child: LineChart(LineChartData(
                  gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: priceRange / 4,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                            color: AppTheme.lightTheme.colorScheme.outline
                                .withValues(alpha: 0.3),
                            strokeWidth: 1);
                      }),
                  titlesData: FlTitlesData(
                      show: true,
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              interval: 1,
                              getTitlesWidget: (double value, TitleMeta meta) {
                                final index = value.toInt();
                                if (index >= 0 &&
                                    index < widget.priceHistory.length) {
                                  final date = widget.priceHistory[index]
                                      ['date'] as String;
                                  return SideTitleWidget(
                                      axisSide: meta.axisSide,
                                      child: Text(
                                          date.split('-')[1], // Show month
                                          style: AppTheme
                                              .lightTheme.textTheme.bodySmall
                                              ?.copyWith(fontSize: 10.sp)));
                                }
                                return const Text('');
                              })),
                      leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                              showTitles: true,
                              interval: priceRange / 4,
                              reservedSize: 60,
                              getTitlesWidget: (double value, TitleMeta meta) {
                                return SideTitleWidget(
                                    axisSide: meta.axisSide,
                                    child: Text('\$${value.toInt()}',
                                        style: AppTheme
                                            .lightTheme.textTheme.bodySmall
                                            ?.copyWith(fontSize: 10.sp)));
                              }))),
                  borderData: FlBorderData(
                      show: true,
                      border: Border.all(
                          color: AppTheme.lightTheme.colorScheme.outline
                              .withValues(alpha: 0.3))),
                  minX: 0,
                  maxX: (widget.priceHistory.length - 1).toDouble(),
                  minY: minPrice - (priceRange * 0.1),
                  maxY: maxPrice + (priceRange * 0.1),
                  lineBarsData: [
                    LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        gradient: LinearGradient(colors: [
                          AppTheme.lightTheme.primaryColor,
                          AppTheme.lightTheme.primaryColor
                              .withValues(alpha: 0.7),
                        ]),
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                  radius: _selectedIndex == index ? 6 : 4,
                                  color: AppTheme.lightTheme.primaryColor,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white);
                            }),
                        belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                                colors: [
                                  AppTheme.lightTheme.primaryColor
                                      .withValues(alpha: 0.3),
                                  AppTheme.lightTheme.primaryColor
                                      .withValues(alpha: 0.1),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter))),
                  ],
                  lineTouchData: LineTouchData(
                      enabled: true,
                      touchCallback: (FlTouchEvent event,
                          LineTouchResponse? touchResponse) {
                        setState(() {
                          if (touchResponse != null &&
                              touchResponse.lineBarSpots != null) {
                            _selectedIndex =
                                touchResponse.lineBarSpots!.first.spotIndex;
                          } else {
                            _selectedIndex = -1;
                          }
                        });
                      },
                      touchTooltipData: LineTouchTooltipData(
                          tooltipRoundedRadius: 8,
                          tooltipPadding: EdgeInsets.all(2.w),
                          tooltipMargin: 8,
                          getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                            return touchedBarSpots.map((barSpot) {
                              final index = barSpot.spotIndex;
                              final data = widget.priceHistory[index];
                              return LineTooltipItem(
                                  '\$${barSpot.y.toStringAsFixed(2)}\n${data['date']}',
                                  AppTheme.lightTheme.textTheme.bodySmall!
                                      .copyWith(
                                          color: AppTheme
                                              .lightTheme.colorScheme.onSurface,
                                          fontWeight: FontWeight.w500));
                            }).toList();
                          }))))),

          SizedBox(height: 2.h),

          // Price Statistics
          Row(children: [
            Expanded(
                child: _buildPriceStat('Lowest',
                    '\$${minPrice.toStringAsFixed(2)}', Colors.green)),
            SizedBox(width: 2.w),
            Expanded(
                child: _buildPriceStat(
                    'Highest', '\$${maxPrice.toStringAsFixed(2)}', Colors.red)),
            SizedBox(width: 2.w),
            Expanded(
                child: _buildPriceStat(
                    'Average',
                    '\$${(spots.map((s) => s.y).reduce((a, b) => a + b) / spots.length).toStringAsFixed(2)}',
                    AppTheme.lightTheme.primaryColor)),
          ]),
        ]));
  }

  Widget _buildPriceStat(String label, String value, Color color) {
    return Container(
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(2.w),
            border: Border.all(color: color.withValues(alpha: 0.3), width: 1)),
        child: Column(children: [
          Text(label,
              style: AppTheme.lightTheme.textTheme.bodySmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w500)),
          SizedBox(height: 0.5.h),
          Text(value,
              style: AppTheme.priceTextStyle(
                  isLight: true,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: color)),
        ]));
  }
}
