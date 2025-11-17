import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/health_provider.dart';
import '../widgets/metric_card.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_icon.dart';
import 'add_record_screen.dart';
import 'records_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Load data after the UI is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    final healthProvider = Provider.of<HealthProvider>(context, listen: false);
    await healthProvider.loadRecords();
  }

  Future<void> _refreshData() async {
    final healthProvider = Provider.of<HealthProvider>(context, listen: false);
    await healthProvider.loadRecords();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Health Dashboard"),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const CustomIcon(icon: Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(8.0),
          child: Consumer<HealthProvider>(
            builder: (context, healthProvider, child) {
              final waterIntake = healthProvider.getTodayWaterIntake();
              final steps = healthProvider.getTodaySteps();
              final calories = healthProvider.getTodayCalories();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildDateHeader(),
                  const SizedBox(height: 12),

                  // ✅ These now show correct progress
                  MetricCard(
                    title: 'Water Intake',
                    value: '${waterIntake}ml',
                    icon: CustomIcons.water,
                    color: Colors.blue,
                    goal: 2000,
                    current: waterIntake,
                  ),
                  const SizedBox(height: 10),
                  MetricCard(
                    title: 'Steps',
                    value: steps.toString(),
                    icon: CustomIcons.steps,
                    color: Colors.green,
                    goal: 10000,
                    current: steps,
                  ),
                  const SizedBox(height: 10),
                  MetricCard(
                    title: 'Calories',
                    value: '$calories kcal',
                    icon: CustomIcons.calories,
                    color: Colors.orange,
                    goal: 500,
                    current: calories,
                  ),
                  const SizedBox(height: 12),

                  _buildQuickActions(context),
                  const SizedBox(height: 8),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDateHeader() {
    final today = DateTime.now();
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(
              'Today\'s Summary',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _formatDate(today),
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: CustomButtons.secondaryButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddRecordScreen(),
                        ),
                      ).then((value) {
                        if (value == true) _refreshData();
                      });
                    },
                    text: 'Add Record',
                    icon: CustomIcons.add,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomButtons.secondaryButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RecordsScreen(),
                        ),
                      );
                    },
                    text: 'View All',
                    icon: CustomIcons.records,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
