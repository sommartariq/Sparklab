import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class FuelPieChart extends StatelessWidget {
  final int activeCount;
  final int inactiveCount;

  const FuelPieChart({
    Key? key,
    required this.activeCount,
    required this.inactiveCount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sections: [
            PieChartSectionData(
              color: Colors.green,
              value: activeCount.toDouble(),
              title: 'Active',
              radius: 50,
              titleStyle: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
            ),
            PieChartSectionData(
              color: Colors.redAccent,
              value: inactiveCount.toDouble(),
              title: 'Inactive',
              radius: 50,
              titleStyle: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
            ),
          ],
          sectionsSpace: 2,
          centerSpaceRadius: 30,
        ),
      ),
    );
  }
}
