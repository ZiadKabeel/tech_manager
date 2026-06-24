import 'package:flutter/material.dart';
import '../../data/models/employee.dart';

class EmployeeFormScreen extends StatefulWidget {
  final Employee? employee;
  const EmployeeFormScreen({Key? key, this.employee}) : super(key: key);

  @override
  _EmployeeFormScreenState createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _fullName;
  late String _jobTitle;
  late int _salary;
  late EmployeeDepartment _department;
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _fullName = widget.employee?.fullName ?? '';
    _jobTitle = widget.employee?.jobTitle ?? '';
    _salary = widget.employee?.salary ?? 0;
    _department = widget.employee?.department ?? EmployeeDepartment.engineering;
    _isFavorite = widget.employee?.isFavorite ?? false;
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final emp = Employee(
        id: widget.employee?.id ?? 0,
        fullName: _fullName,
        jobTitle: _jobTitle,
        department: _department,
        salary: _salary,
        isFavorite: _isFavorite,
      );
      Navigator.pop(context, emp);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.employee != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Employee' : 'Add Employee')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(child: Text(isEditing ? 'Edit Employee' : 'Add Employee', style: const TextStyle(fontSize: 24))),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _fullName,
                decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onSaved: (v) => _fullName = v!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _jobTitle,
                decoration: const InputDecoration(labelText: 'Job title', prefixIcon: Icon(Icons.work_outline), border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onSaved: (v) => _jobTitle = v!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _salary == 0 ? '' : _salary.toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Salary', prefixIcon: Icon(Icons.payments_outlined), border: OutlineInputBorder()),
                validator: (v) {
                  if (v!.isEmpty) return 'Required';
                  final val = int.tryParse(v);
                  if (val == null || val < 3000 || val > 200000) return 'Must be between 3000 and 200000';
                  return null;
                },
                onSaved: (v) => _salary = int.parse(v!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<EmployeeDepartment>(
                value: _department,
                decoration: const InputDecoration(labelText: 'Department', prefixIcon: Icon(Icons.account_tree_outlined), border: OutlineInputBorder()),
                items: EmployeeDepartment.values.map((d) => DropdownMenuItem(value: d, child: Text(d.label))).toList(),
                onChanged: (v) => setState(() => _department = v!),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Mark as favorite'),
                value: _isFavorite,
                onChanged: (v) => setState(() => _isFavorite = v),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity, height: 48,
                child: FilledButton.icon(
                  onPressed: _submit, icon: const Icon(Icons.save_outlined), label: Text(isEditing ? 'Save Employee' : 'Add Employee'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity, height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close), label: const Text('Cancel'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}