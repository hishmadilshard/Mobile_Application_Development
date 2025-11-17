import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/health_record.dart';
import '../providers/health_provider.dart';
import '../widgets/custom_icon.dart';
import '../widgets/custom_buttons.dart';

class AddRecordScreen extends StatefulWidget {
  final HealthRecord? record;

  const AddRecordScreen({super.key, this.record});

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _stepsController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();
  final TextEditingController _waterController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.record != null) {
      _dateController.text = widget.record!.date;
      _stepsController.text = widget.record!.steps.toString();
      _caloriesController.text = widget.record!.calories.toString();
      _waterController.text = widget.record!.water.toString();
    } else {
      _dateController.text = DateTime.now().toString().split('T')[0];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.record != null ? 'Edit Record' : 'Add Health Record'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildDateField(),
              const SizedBox(height: 20),
              _buildStepsField(),
              const SizedBox(height: 20),
              _buildCaloriesField(),
              const SizedBox(height: 20),
              _buildWaterField(),
              const SizedBox(height: 30),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateField() {
    return TextFormField(
      controller: _dateController,
      decoration: InputDecoration(
        labelText: 'Date',
        hintText: 'YYYY-MM-DD',
        prefixIcon: const CustomIcon(icon: CustomIcons.calendar),
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter a date';
        }
        final regex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
        if (!regex.hasMatch(value)) {
          return 'Please enter date in YYYY-MM-DD format';
        }
        return null;
      },
    );
  }

  Widget _buildStepsField() {
    return TextFormField(
      controller: _stepsController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'Steps',
        hintText: 'Enter number of steps',
        prefixIcon: const CustomIcon(icon: CustomIcons.steps),
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter number of steps';
        }
        final steps = int.tryParse(value);
        if (steps == null || steps < 0) {
          return 'Please enter a valid positive number';
        }
        return null;
      },
    );
  }

  Widget _buildCaloriesField() {
    return TextFormField(
      controller: _caloriesController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'Calories Burned',
        hintText: 'Enter calories burned',
        prefixIcon: const CustomIcon(icon: CustomIcons.calories),
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter calories burned';
        }
        final calories = int.tryParse(value);
        if (calories == null || calories < 0) {
          return 'Please enter a valid positive number';
        }
        return null;
      },
    );
  }

  Widget _buildWaterField() {
    return TextFormField(
      controller: _waterController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'Water Intake (ml)',
        hintText: 'Enter water intake in milliliters',
        prefixIcon: const CustomIcon(icon: CustomIcons.water),
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter water intake';
        }
        final water = int.tryParse(value);
        if (water == null || water < 0) {
          return 'Please enter a valid positive number';
        }
        return null;
      },
    );
  }

  Widget _buildSubmitButton() {
    return CustomButtons.primaryButton(
      onPressed: _submitForm,
      text: widget.record != null ? 'Update Record' : 'Add Record',
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final healthProvider = Provider.of<HealthProvider>(context, listen: false);
      
      final record = HealthRecord(
        id: widget.record?.id,
        date: _dateController.text,
        steps: int.parse(_stepsController.text),
        calories: int.parse(_caloriesController.text),
        water: int.parse(_waterController.text),
      );

      try {
        if (widget.record != null) {
          await healthProvider.updateRecord(record);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Record updated successfully')),
            );
          }
        } else {
          await healthProvider.addRecord(record);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Record added successfully')),
            );
          }
        }
        
        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${e.toString()}')),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _stepsController.dispose();
    _caloriesController.dispose();
    _waterController.dispose();
    super.dispose();
  }
}