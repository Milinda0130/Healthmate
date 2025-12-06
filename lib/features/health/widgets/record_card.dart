import 'package:flutter/material.dart';
import '../models/health_record.dart';

class RecordCard extends StatelessWidget {
  final HealthRecord record;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const RecordCard({
    super.key,
    required this.record,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text('Date: ${record.date}'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Steps: ${record.steps}'),
            Text('Calories: ${record.calories}'),
            Text('Water: ${record.water} ml'),
          ],
        ),
        onTap: onTap,
        trailing: IconButton(
          icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
