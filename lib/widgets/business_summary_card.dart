import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/services/currency_format.dart';

class BusinessSummaryCard extends StatelessWidget {
  final int todaySalesAmount;
  final int monthlyPurchasesAmount;
  final int? grossProfitToday;
  final int? cogsToday;

  const BusinessSummaryCard({
    super.key,
    required this.todaySalesAmount,
    required this.monthlyPurchasesAmount,
    this.grossProfitToday,
    this.cogsToday,
  });

  static const int _minScaleCeiling = 200000;
  static const Color _cardSurface = Color(0xFFFCFBF9);
  static const Color _cardBorder = Color(0xFFEFEAE4);
  static const Color _warmTrack = Color(0xFFF5E5DA);
  static const Color _purchaseBarColor = Color(0xFFB57444);
  static const Color _marginTrack = Color(0xFFE1EFE9);
  static const Color _marginBarColor = Color(0xFF1A845C);

  int _computeScaleCeiling() {
    final rawMax = math.max(todaySalesAmount, monthlyPurchasesAmount);
    if (rawMax <= _minScaleCeiling) return _minScaleCeiling;

    final exp = (math.log(rawMax) / math.ln10).floor();
    final base = math.pow(10, exp).toDouble();
    final ratio = rawMax / base;
    final double multiplier;
    if (ratio <= 1) {
      multiplier = 1;
    } else if (ratio <= 2) {
      multiplier = 2;
    } else if (ratio <= 5) {
      multiplier = 5;
    } else {
      multiplier = 10;
    }
    return (multiplier * base).round();
  }

  String _formatPercentId(double value) {
    final fixed = value.toStringAsFixed(1);
    final clean = fixed.endsWith('.0')
        ? fixed.substring(0, fixed.length - 2)
        : fixed;
    return '${clean.replaceAll('.', ',')}%';
  }

  @override
  Widget build(BuildContext context) {
    final scaleMax = _computeScaleCeiling();
    final salesRatio = scaleMax > 0
        ? (todaySalesAmount / scaleMax).clamp(0.0, 1.0)
        : 0.0;
    final purchasesRatio = scaleMax > 0
        ? (monthlyPurchasesAmount / scaleMax).clamp(0.0, 1.0)
        : 0.0;

    final hasMarginData = todaySalesAmount > 0 && grossProfitToday != null;
    final marginPercent = hasMarginData
        ? (grossProfitToday! / todaySalesAmount) * 100
        : null;
    final marginRatio = marginPercent != null
        ? (marginPercent / 100).clamp(0.0, 1.0)
        : 0.0;

    final String marginValueText = marginPercent != null
        ? _formatPercentId(marginPercent)
        : '—';

    final String marginCaption;
    if (hasMarginData) {
      final resolvedCogs = cogsToday ?? (todaySalesAmount - grossProfitToday!);
      marginCaption =
          'Laba kotor ${CurrencyFormat.convertToIdr(grossProfitToday!)} · '
          'HPP ${CurrencyFormat.convertToIdr(resolvedCogs)}';
    } else if (todaySalesAmount > 0) {
      marginCaption = 'Data HPP belum tersedia dari server.';
    } else {
      marginCaption = 'Margin muncul setelah ada penjualan.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SummaryMetricRow(
            label: 'Penjualan hari ini',
            value: CurrencyFormat.convertToIdr(todaySalesAmount),
            valueColor: AppTheme.blackColor,
            progress: salesRatio,
            fillColor: AppTheme.primaryColor,
            trackColor: _warmTrack,
          ),
          const SizedBox(height: 14),
          _SummaryMetricRow(
            label: 'Pembelian bulan ini',
            value: CurrencyFormat.convertToIdr(monthlyPurchasesAmount),
            valueColor: AppTheme.blackColor,
            progress: purchasesRatio,
            fillColor: _purchaseBarColor,
            trackColor: _warmTrack,
            caption: 'Skala nominal Rp0–${CurrencyFormat.convertToIdr(scaleMax)}',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, thickness: 1, color: _cardBorder),
          ),
          _SummaryMetricRow(
            label: 'Margin laba kotor hari ini',
            value: marginValueText,
            valueColor: _marginBarColor,
            progress: marginRatio,
            fillColor: _marginBarColor,
            trackColor: _marginTrack,
            caption: marginCaption,
          ),
        ],
      ),
    );
  }
}

class _SummaryMetricRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final double progress;
  final Color fillColor;
  final Color trackColor;
  final String? caption;

  const _SummaryMetricRow({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.progress,
    required this.fillColor,
    required this.trackColor,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF5D534B),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Onest',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(500),
          child: SizedBox(
            height: 7,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: trackColor),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: fillColor,
                      borderRadius: BorderRadius.circular(500),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (caption != null) ...[
          const SizedBox(height: 6),
          Text(
            caption!,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 11.5,
              color: Color(0xFF8A7F76),
            ),
          ),
        ],
      ],
    );
  }
}