import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/health_provider.dart';
import '../widgets/record_card.dart';
import 'add_record_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String? _filterDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2101),
              );
              if (picked != null) {
                setState(() {
                  _filterDate = picked.toIso8601String().split('T')[0];
                });
              }
            },
          ),
          if (_filterDate != null)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                setState(() {
                  _filterDate = null;
                });
              },
            ),
        ],
      ),
      body: Consumer<HealthProvider>(
        builder: (context, provider, child) {
          final records = _filterDate == null
              ? provider.records
              : provider.records.where((r) => r.date == _filterDate).toList();

          if (records.isEmpty) {
            return const Center(child: Text('No records found'));
          }

          return ListView.builder(
            itemCount: records.length,
            itemBuilder: (context, index) {
              final record = records[index];
              return RecordCard(
                record: record,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddRecordScreen(record: record),
                    ),
                  );
                },
                onDelete: () {
                  provider.deleteRecord(record.id!);
                },
              );
            },
          );
        },
      ),
    );
  }
}
