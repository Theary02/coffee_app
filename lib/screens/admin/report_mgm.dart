import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:project_coffee/theme/color.dart';
import '../../services/report_service.dart';

class AdminReportManagement extends StatefulWidget {
  const AdminReportManagement({super.key});

  @override
  State<AdminReportManagement> createState() => _AdminReportManagementState();
}

class _AdminReportManagementState extends State<AdminReportManagement> {
  final ReportService reportService = ReportService();

  Map<String, dynamic> summary = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports() async {
    setState(() => loading = true);

    try {
      final summaryData = await reportService.fetchReportSummary();
      final dailySales = await reportService.fetchDailySales();
      final topDrinks = await reportService.fetchTopDrinks();

      setState(() {
        summary = summaryData;
        summary['orders_by_day'] = dailySales;
        summary['top_drinks'] = topDrinks;
        print(dailySales);
        print(topDrinks);
        loading = false;
      });
    } catch (e) {
      debugPrint("Error loading reports: $e");
      setState(() => loading = false);
    }
  }

  Widget statCard(String title, String value, IconData icon) {
    return Card(
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white)),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          /// ===== SUMMARY CARDS =====
          LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = 4;

              if (constraints.maxWidth < 900) {
                crossAxisCount = 2; // tablet
              }
              if (constraints.maxWidth < 600) {
                crossAxisCount = 1; // phone
              }

              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                childAspectRatio: 2.5,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  statCard(
                    "Total Orders",
                    (summary['total_orders'] ?? 0).toString(),
                    Icons.receipt_long,
                  ),
                  statCard(
                    "Revenue",
                    "\$${summary['total_revenue'] ?? 0}",
                    Icons.attach_money,
                  ),
                  statCard(
                    "Users",
                    (summary['total_users'] ?? 0).toString(),
                    Icons.people,
                  ),
                  statCard(
                    "Drinks Sold",
                    (summary['drinks_sold'] ?? 0).toString(),
                    Icons.local_cafe,
                  ),
                ],
              );
            },
          ),

          const Text(
            "Reports Overview",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 20),

          ordersLineChart(),

          const SizedBox(height: 20),

          drinksBarChart(),
        ],
      ),
    );
  }

  Widget ordersLineChart() {
    final List orders = summary['orders_by_day'] ?? [];

    if (orders.isEmpty) {
      return const Text("No order data yet");
    }

    List<FlSpot> spots = [];

    for (int i = 0; i < orders.length; i++) {
      final item = orders[i];

      final sales = double.tryParse(item['sales'].toString()) ?? 0;

      spots.add(FlSpot(i.toDouble(), sales));
    }

    return Card(
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Sales Over Time",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      barWidth: 3,
                      dotData: FlDotData(show: true),
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget drinksBarChart() {
    final drinks = summary['top_drinks'] ?? [];

    if (drinks.isEmpty) {
      return const Text("No drink data yet");
    }

    return Card(
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Top Drinks Sold",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 200,

              child: BarChart(
                BarChartData(
                  barGroups: List.generate(drinks.length, (index) {
                    final item = drinks[index];

                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY:
                              double.tryParse(item['total_sold'].toString()) ??
                              0,

                          color: Colors.white,
                          width: 20,
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
