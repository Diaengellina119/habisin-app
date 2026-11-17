import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/dimens.dart';
import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/repositories/savings_repository.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_loading.dart';
import '../../shared/widgets/segmented_control.dart';

/// S5 Ringkasan Dampak (PRD 10.8).
class ImpactPage extends ConsumerStatefulWidget {
  const ImpactPage({super.key});

  @override
  ConsumerState<ImpactPage> createState() => _ImpactPageState();
}

class _ImpactPageState extends ConsumerState<ImpactPage> {
  SavingsPeriod _period = SavingsPeriod.month;

  void _openBreakdown() {
    final value = _period == SavingsPeriod.all ? 'all' : 'month';
    context.push('/breakdown?period=$value');
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final summary = ref.watch(savingsSummaryProvider(_period));

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.lg,
          AppSpacing.screen,
          AppSpacing.xxxl,
        ),
        children: [
          Text('Ringkasan Dampak', style: AppTextStyles.heading4Bold),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Setiap bahan yang diselamatkan mengurangi foodwaste dan emisi karbon.',
            style: AppTextStyles.paragraph2Secondary,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppSegmentedControl<SavingsPeriod>(
            options: [
              SegmentOption(
                value: SavingsPeriod.month,
                label: 'Bulan ini (${AppFormat.monthYear(now)})',
              ),
              const SegmentOption(
                value: SavingsPeriod.all,
                label: 'Semua Waktu',
              ),
            ],
            selected: _period,
            onChanged: (value) => setState(() => _period = value),
          ),
          const SizedBox(height: AppSpacing.lg),
          summary.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.xxxl),
              child: AppLoading(),
            ),
            error: (error, stackTrace) => AppErrorView(
              message: error.toString(),
              onRetry: () =>
                  ref.invalidate(savingsSummaryProvider(_period)),
            ),
            data: (value) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DonutCard(summary: value, onDetail: _openBreakdown),
                const SizedBox(height: AppSpacing.md),
                _BarCard(
                  title: 'Akumulasi Emisi Karbon',
                  points: value.co2Bars,
                  color: AppColors.primary500,
                  icon: Icons.eco_outlined,
                  unit: 'kg CO₂e',
                  valueLabel: (v) => '${AppFormat.carbonValue(v)} kg',
                  onDetail: _openBreakdown,
                ),
                const SizedBox(height: AppSpacing.md),
                _BarCard(
                  title: 'Akumulasi Biaya Dihemat',
                  points: value.idrBars,
                  color: AppColors.warning700,
                  icon: Icons.savings_outlined,
                  unit: 'rupiah',
                  valueLabel: _compactRupiah,
                  onDetail: _openBreakdown,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _compactRupiah(double value) {
  if (value >= 1000000) {
    return 'Rp ${AppFormat.decimal(value / 1000000)} jt';
  }
  if (value >= 1000) {
    return 'Rp ${AppFormat.decimal(value / 1000)} rb';
  }
  return AppFormat.rupiah(value);
}

class _DonutCard extends StatelessWidget {
  const _DonutCard({required this.summary, required this.onDetail});

  final SavingsSummary summary;
  final VoidCallback onDetail;

  @override
  Widget build(BuildContext context) {
    final percent = summary.cookedPercent;
    final hasData = summary.total > 0;

    return _ChartCard(
      title: 'Akumulasi Foodwaste',
      onDetail: onDetail,
      child: hasData
          ? Column(
              children: [
                SizedBox(
                  height: AppSizes.chartHeight,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          startDegreeOffset: -90,
                          sectionsSpace: AppSpacing.xs,
                          centerSpaceRadius: AppSizes.chartHeight / 2 -
                              AppSizes.chartRingWidth -
                              AppSpacing.md,
                          sections: [
                            PieChartSectionData(
                              value: summary.cookedCount.toDouble(),
                              color: AppColors.primary500,
                              radius: AppSizes.chartRingWidth,
                              showTitle: false,
                            ),
                            if (summary.wastedCount > 0)
                              PieChartSectionData(
                                value: summary.wastedCount.toDouble(),
                                color: AppColors.danger600,
                                radius: AppSizes.chartRingWidth,
                                showTitle: false,
                              ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            percent == null ? '-' : '$percent%',
                            style: AppTextStyles.heading4SemiBold,
                          ),
                          Text(
                            'Bahan Dimasak',
                            style: AppTextStyles.label1Secondary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _LegendRow(
                  color: AppColors.primary500,
                  label: '${summary.cookedCount} Bahan Berhasil Dimasak',
                ),
                const SizedBox(height: AppSpacing.sm),
                _LegendRow(
                  color: AppColors.danger600,
                  label: '${summary.wastedCount} Bahan Terbuang',
                ),
              ],
            )
          : const _ChartEmpty(
              icon: Icons.donut_large_outlined,
              message: 'Belum ada data',
            ),
    );
  }
}

class _BarCard extends StatelessWidget {
  const _BarCard({
    required this.title,
    required this.points,
    required this.color,
    required this.icon,
    required this.unit,
    required this.valueLabel,
    required this.onDetail,
  });

  final String title;
  final List<BarPoint> points;
  final Color color;
  final IconData icon;
  final String unit;
  final String Function(double value) valueLabel;
  final VoidCallback onDetail;

  @override
  Widget build(BuildContext context) {
    final hasData = points.isNotEmpty && points.any((point) => point.value > 0);
    if (!hasData) {
      return _ChartCard(
        title: title,
        onDetail: onDetail,
        child: _ChartEmpty(icon: icon, message: 'Belum ada data'),
      );
    }

    final maxValue =
        points.map((point) => point.value).reduce((a, b) => a > b ? a : b);
    final maxY = maxValue * 1.35;
    final interval = maxY / 4;

    return _ChartCard(
      title: title,
      onDetail: onDetail,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Satuan: $unit', style: AppTextStyles.label1Secondary),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: AppSizes.chartHeight,
            child: BarChart(
              BarChartData(
                minY: 0,
                maxY: maxY,
                alignment: BarChartAlignment.spaceAround,
                barTouchData: BarTouchData(
                  enabled: false,
                  handleBuiltInTouches: false,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (group) => Colors.transparent,
                    tooltipPadding: EdgeInsets.zero,
                    tooltipMargin: AppSpacing.xs,
                    fitInsideHorizontally: true,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      if (rod.toY <= 0) return null;
                      return BarTooltipItem(
                        valueLabel(rod.toY),
                        AppTextStyles.label1SemiBold.copyWith(color: color),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: AppSizes.chartAxisHeight,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= points.length) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          space: AppSpacing.xs,
                          child: Text(
                            points[index].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.label1Secondary,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: interval,
                  getDrawingHorizontalLine: (value) => const FlLine(
                    color: AppColors.background600,
                    strokeWidth: AppSizes.hairline,
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: [
                  for (var i = 0; i < points.length; i++)
                    BarChartGroupData(
                      x: i,
                      showingTooltipIndicators: const [0],
                      barRods: [
                        BarChartRodData(
                          toY: points[i].value,
                          width: AppSizes.chartBarWidth,
                          color: color,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppRadius.bar),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.onDetail,
    required this.child,
  });

  final String title;
  final VoidCallback onDetail;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: AppTextStyles.subheading2SemiBold),
              ),
              TextButton(
                onPressed: onDetail,
                child: const Text('Lihat Rincian'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class _ChartEmpty extends StatelessWidget {
  const _ChartEmpty({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.chartHeight,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSizes.iconLarge, color: AppColors.textSecondary),
            const SizedBox(height: AppSpacing.sm),
            Text(message, style: AppTextStyles.paragraph2Secondary),
          ],
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: AppSizes.unreadDot,
          height: AppSizes.unreadDot,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(label, style: AppTextStyles.paragraph2Regular),
        ),
      ],
    );
  }
}
