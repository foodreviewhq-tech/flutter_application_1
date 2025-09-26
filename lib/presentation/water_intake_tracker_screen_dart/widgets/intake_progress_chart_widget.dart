import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../../core/app_export.dart';
import '../../../../../theme/app_theme.dart';

class IntakeProgressChartWidget extends StatelessWidget {
  final String selectedPeriod;
  final List<Map<String, dynamic>> chartData;

  const IntakeProgressChartWidget({
    Key? key,
    required this.selectedPeriod,
    required this.chartData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 25.h,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            selectedPeriod == 'Daily'
                ? 'Today\'s Progress'
                : selectedPeriod == 'Weekly'
                    ? 'Weekly Progress'
                    : 'Monthly Progress',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          Expanded(
            child: selectedPeriod == 'Monthly'
                ? _buildCalendarHeatMap()
                : _buildBarChart(),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 3000,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            tooltipBgColor:
                AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.8),
            tooltipRoundedRadius: 8,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.round()}ml',
                AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ) ??
                    const TextStyle(),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < chartData.length) {
                  return Text(
                    chartData[value.toInt()]['label'] as String,
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${(value / 1000).toStringAsFixed(1)}L',
                  style: AppTheme.lightTheme.textTheme.bodySmall,
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: chartData.asMap().entries.map((entry) {
          final index = entry.key;
          final data = entry.value;
          final intake = (data['intake'] as num).toDouble();
          final goal = (data['goal'] as num).toDouble();

          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: intake,
                color: intake >= goal
                    ? AppTheme.lightTheme.colorScheme.tertiary
                    : AppTheme.lightTheme.colorScheme.primary,
                width: 6.w,
                borderRadius: BorderRadius.circular(4),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: goal,
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.3),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCalendarHeatMap() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: chartData.length,
      itemBuilder: (context, index) {
        final data = chartData[index];
        final intake = (data['intake'] as num).toDouble();
        final goal = (data['goal'] as num).toDouble();
        final percentage = goal > 0 ? (intake / goal).clamp(0.0, 1.0) : 0.0;

        Color cellColor;
        if (percentage == 0) {
          cellColor =
              AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.1);
        } else if (percentage < 0.25) {
          cellColor =
              AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.2);
        } else if (percentage < 0.5) {
          cellColor =
              AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.4);
        } else if (percentage < 0.75) {
          cellColor =
              AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.6);
        } else if (percentage < 1.0) {
          cellColor =
              AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.8);
        } else {
          cellColor = AppTheme.lightTheme.colorScheme.tertiary;
        }

        return Container(
          decoration: BoxDecoration(
            color: cellColor,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Center(
            child: Text(
              '${data['day']}',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                fontSize: 10.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        );
      },
    );
  }
}