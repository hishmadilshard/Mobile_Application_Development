import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/health_record.dart';
import '../providers/health_provider.dart';
import '../widgets/custom_icon.dart';
import 'add_record_screen.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HealthProvider>(context, listen: false).loadRecords();
    });
  }

  Future<void> _refreshData() async {
    final healthProvider = Provider.of<HealthProvider>(context, listen: false);
    await healthProvider.loadRecords();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Records'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const CustomIcon(icon: Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<HealthProvider>(
        builder: (context, healthProvider, child) {
          if (healthProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              _buildSearchBar(healthProvider),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshData,
                  child: healthProvider.records.isEmpty
                      ? _buildEmptyState()
                      : _buildRecordsList(healthProvider),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchBar(HealthProvider healthProvider) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search by date (YYYY-MM-DD)',
          prefixIcon: const CustomIcon(icon: CustomIcons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const CustomIcon(icon: CustomIcons.clear),
                  onPressed: () {
                    _searchController.clear();
                    healthProvider.filterRecordsByDate('');
                  },
                )
              : null,
        ),
        onChanged: (value) {
          healthProvider.filterRecordsByDate(value);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIcon(
            icon: CustomIcons.health,
            size: 64,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'No health records found',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Add your first health record to get started!',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordsList(HealthProvider healthProvider) {
    return ListView.builder(
      itemCount: healthProvider.records.length,
      itemBuilder: (context, index) {
        final record = healthProvider.records[index];
        return _buildRecordItem(record, healthProvider);
      },
    );
  }

  Widget _buildRecordItem(HealthRecord record, HealthProvider healthProvider) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 2,
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: CustomIcon(
            icon: CustomIcons.fitness,
            color: Colors.blue[700],
          ),
        ),
        title: Text(
          'Date: ${record.date}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Steps: ${record.steps}'),
            Text('Calories: ${record.calories} kcal'),
            Text('Water: ${record.water} ml'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handlePopupMenu(value, record, healthProvider),
          itemBuilder: (BuildContext context) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }

  void _handlePopupMenu(String value, HealthRecord record, HealthProvider healthProvider) {
    switch (value) {
      case 'edit':
        _editRecord(record);
        break;
      case 'delete':
        _deleteRecord(record.id!, healthProvider);
        break;
    }
  }

  void _editRecord(HealthRecord record) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddRecordScreen(record: record),
      ),
    );
  }

  void _deleteRecord(int id, HealthProvider healthProvider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Record'),
          content: const Text('Are you sure you want to delete this record?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await healthProvider.deleteRecord(id);
                if (mounted) {
                  // ignore: use_build_context_synchronously
                  Navigator.of(context).pop();
                  // ignore: use_build_context_synchronously
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Record deleted successfully')),
                  );
                }
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}