import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/health_record.dart';
import '../providers/health_provider.dart';

class AddRecordScreen extends StatefulWidget {
  final HealthRecord? record;

  const AddRecordScreen({super.key, this.record});

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _dateController;
  late TextEditingController _stepsController;
  late TextEditingController _caloriesController;
  late TextEditingController _waterController;

  @override
  void initState() {
    super.initState();
    _dateController = TextEditingController(
        text: widget.record?.date ?? DateTime.now().toIso8601String().split('T')[0]);
    _stepsController = TextEditingController(text: widget.record?.steps.toString() ?? '');
    _caloriesController = TextEditingController(text: widget.record?.calories.toString() ?? '');
    _waterController = TextEditingController(text: widget.record?.water.toString() ?? '');
  }

  @override
  void dispose() {
    _dateController.dispose();
    _stepsController.dispose();
    _caloriesController.dispose();
    _waterController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _dateController.text = picked.toIso8601String().split('T')[0];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.record != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Record' : 'Add Record')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _dateController,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: () => _selectDate(context),
                validator: (value) => value!.isEmpty ? 'Please select a date' : null,
              ),
              TextFormField(
                controller: _stepsController,
                decoration: const InputDecoration(labelText: 'Steps'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Please enter steps' : null,
              ),
              TextFormField(
                controller: _caloriesController,
                decoration: const InputDecoration(labelText: 'Calories'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Please enter calories' : null,
              ),
              TextFormField(
                controller: _waterController,
                decoration: const InputDecoration(labelText: 'Water (ml)'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Please enter water intake' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final record = HealthRecord(
                      id: widget.record?.id,
                      date: _dateController.text,
                      steps: int.parse(_stepsController.text),
                      calories: int.parse(_caloriesController.text),
                      water: int.parse(_waterController.text),
                    );

                    final provider = Provider.of<HealthProvider>(context, listen: false);
                    if (isEditing) {
                      provider.updateRecord(record);
                    } else {
                      provider.addRecord(record);
                    }
                    
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Record Saved')),
                      );
                      _stepsController.clear();
                      _caloriesController.clear();
                      _waterController.clear();
                    }
                  }
                },
                child: Text(isEditing ? 'Update' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
