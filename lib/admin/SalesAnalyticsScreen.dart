import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class SalesAnalyticsScreen extends StatefulWidget {
  static const String routeName = '/salesAnalytics';
  const SalesAnalyticsScreen({super.key});

  @override
  State<SalesAnalyticsScreen> createState() => _SalesAnalyticsScreenState();
}

class _SalesAnalyticsScreenState extends State<SalesAnalyticsScreen> {
  final Map<String, Map<String, dynamic>> salesData = {
    "2022": {
      "totalRevenue": "\RM 1,200,000",
      "salesTrends": "Upward",
      "productPerformance": "Top Product: Clothes",
      "monthlySales": [
        100,
        120,
        150,
        130,
        170,
        200,
        190,
        180,
        210,
        230,
        220,
        240
      ],
    },
    "2023": {
      "totalRevenue": "\RM 1,350,000",
      "salesTrends": "Stable",
      "productPerformance": "Top Product: Cosmetics",
      "monthlySales": [
        120,
        130,
        140,
        150,
        160,
        180,
        200,
        190,
        210,
        200,
        190,
        250
      ],
    },
    "2024": {
      "totalRevenue": "\RM 1,500,000",
      "salesTrends": "Downward",
      "productPerformance": "Top Product: Phones",
      "monthlySales": [
        200,
        190,
        180,
        170,
        160,
        150,
        140,
        130,
        120,
        110,
        100,
        90
      ],
    },
  };

  String selectedYear = "2022";

  @override
  Widget build(BuildContext context) {
    final currentData = salesData[selectedYear] ?? {};
    final monthlySales = currentData["monthlySales"] as List<int>? ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text("Sales Analytics - $selectedYear"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dropdown for filtering by year
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Filter by Year:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  DropdownButton<String>(
                    value: selectedYear,
                    items: salesData.keys
                        .map((year) => DropdownMenuItem(
                              value: year,
                              child: Text(
                                year,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ))
                        .toList(),
                    onChanged: (String? value) {
                      setState(() {
                        selectedYear = value!;
                      });
                    },
                    style: const TextStyle(color: Colors.black, fontSize: 16),
                    dropdownColor: Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Sales Data Card
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Sales Report",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text("Year: $selectedYear"),
                      const SizedBox(height: 8),
                      Text("Total Revenue: ${currentData["totalRevenue"]}"),
                      Text("Sales Trends: ${currentData["salesTrends"]}"),
                      Text(
                          "Product Performance: ${currentData["productPerformance"]}"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Line Chart for Monthly Sales
              const Text(
                "Monthly Sales (in \$1000):",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 300,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(show: true),
                    titlesData: FlTitlesData(
                      leftTitles: SideTitles(
                        showTitles: true,
                        getTitles: (value) {
                          return '${value.toInt()}k';
                        },
                      ),
                      bottomTitles: SideTitles(
                        showTitles: true,
                        getTitles: (value) {
                          const months = [
                            "Jan",
                            "Feb",
                            "Mar",
                            "Apr",
                            "May",
                            "Jun",
                            "Jul",
                            "Aug",
                            "Sep",
                            "Oct",
                            "Nov",
                            "Dec"
                          ];
                          if (value.toInt() < months.length) {
                            return months[value.toInt()];
                          }
                          return '';
                        },
                      ),
                    ),
                    borderData: FlBorderData(show: true),
                    lineBarsData: [
                      LineChartBarData(
                        isCurved: true,
                        colors: [Colors.blue],
                        spots: monthlySales
                            .asMap()
                            .entries
                            .map((entry) => FlSpot(
                                entry.key.toDouble(), entry.value.toDouble()))
                            .toList(),
                        barWidth: 4,
                        belowBarData: BarAreaData(show: true, colors: [
                          Colors.blue.withOpacity(0.3),
                        ]),
                        dotData: FlDotData(
                          show: true,
                          checkToShowDot: (spot, barData) {
                            return spot.y ==
                                monthlySales.reduce((a, b) => a > b ? a : b);
                          },
                        ),
                      ),
                    ],
                    lineTouchData: LineTouchData(
                      touchTooltipData: LineTouchTooltipData(
                        tooltipBgColor: Colors.blueAccent,
                        getTooltipItems: (touchedSpots) {
                          return touchedSpots.map((spot) {
                            return LineTooltipItem(
                              '${spot.x.toInt()} (${spot.y.toInt()}k)',
                              const TextStyle(color: Colors.white),
                            );
                          }).toList();
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
