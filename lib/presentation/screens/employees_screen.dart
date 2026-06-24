import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/employee.dart';
import '../../domain/cubits/employee_cubit.dart';
import 'employee_form_screen.dart';
import '../../domain/cubits/theme_cubit.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({Key? key}) : super(key: key);

  @override
  _EmployeesScreenState createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  String _searchQuery = '';
  EmployeeDepartment? _selectedDept;
  bool _showFavsOnly = false;
  String _sortBy = 'name';

  void _openAddScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EmployeeFormScreen()),
    );
    if (result != null && result is Employee) {
      context.read<EmployeeCubit>().addEmployee(result);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${result.fullName} added')));
    }
  }

  void _openEditScreen(Employee employee) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EmployeeFormScreen(employee: employee)),
    );
    if (result != null && result is Employee) {
      context.read<EmployeeCubit>().updateEmployee(result);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${result.fullName} updated')));
    }
  }

  void _deleteEmployee(Employee employee) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Delete ${employee.fullName}?'),
        content: const Text("This action can't be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed == true) {
        context.read<EmployeeCubit>().deleteEmployee(employee.id);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${employee.fullName} deleted')));
      }
    });
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      builder: (c) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.sort_by_alpha),
            title: const Text('Sort by Name'),
            onTap: () {
              setState(() => _sortBy = 'name');
              Navigator.pop(c);
            },
          ),
          ListTile(
            leading: const Icon(Icons.payments),
            title: const Text('Sort by Salary'),
            onTap: () {
              setState(() => _sortBy = 'salary');
              Navigator.pop(c);
            },
          ),
          ListTile(
            leading: const Icon(Icons.business_center),
            title: const Text('Sort by Job Title'),
            onTap: () {
              setState(() => _sortBy = 'jobTitle');
              Navigator.pop(c);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employees'),
        actions: [
          Row(
            children: [
              const Icon(Icons.light_mode_outlined),
              BlocBuilder<ThemeCubit, ThemeMode>(
                builder: (context, themeMode) {
                  return Switch(
                    value: themeMode == ThemeMode.dark,
                    onChanged: (value) =>
                        context.read<ThemeCubit>().toggleTheme(value),
                  );
                },
              ),
              const Icon(Icons.dark_mode_outlined),
            ],
          ),
          IconButton(icon: const Icon(Icons.sort), onPressed: _showSortSheet),
        ],
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddScreen,
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<EmployeeCubit, EmployeeState>(
        builder: (context, state) {
          if (state is EmployeeLoading)
            return const Center(child: CircularProgressIndicator());
          if (state is EmployeeError) return Center(child: Text(state.message));

          if (state is EmployeeLoaded) {
            var filtered = state.employees.where((e) {
              final matchesSearch =
                  e.fullName.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ) ||
                  e.jobTitle.toLowerCase().contains(_searchQuery.toLowerCase());
              final matchesDept =
                  _selectedDept == null || e.department == _selectedDept;
              final matchesFav = !_showFavsOnly || e.isFavorite;
              return matchesSearch && matchesDept && matchesFav;
            }).toList();

            if (_sortBy == 'name') {
              filtered.sort((a, b) => a.fullName.compareTo(b.fullName));
            } else if (_sortBy == 'salary') {
              filtered.sort((a, b) => b.salary.compareTo(a.salary));
            } else if (_sortBy == 'jobTitle') {
              filtered.sort((a, b) => a.jobTitle.compareTo(b.jobTitle));
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        decoration: const InputDecoration(
                          labelText: 'Search employees',
                          hintText: 'Search by name, title...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (v) => setState(() => _searchQuery = v),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: EmployeeDepartment.values
                            .map(
                              (d) => FilterChip(
                                label: Text(d.label),
                                selected: _selectedDept == d,
                                onSelected: (s) => setState(
                                  () => _selectedDept = s ? d : null,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      SwitchListTile(
                        title: const Text('Show favorites only'),
                        value: _showFavsOnly,
                        onChanged: (v) => setState(() => _showFavsOnly = v),
                      ),
                      TextButton.icon(
                        onPressed: () => setState(() {
                          _searchQuery = '';
                          _selectedDept = null;
                          _showFavsOnly = false;
                        }),
                        icon: const Icon(Icons.clear),
                        label: const Text('Clear filters'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_search, size: 64),
                              Text('No Employees Found'),
                            ],
                          ),
                        )
                      : ListView.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 4),
                          itemBuilder: (context, index) {
                            final emp = filtered[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  child: Text(emp.fullName[0].toUpperCase()),
                                ),
                                title: Text(emp.fullName),
                                subtitle: Text(
                                  '${emp.jobTitle} • ${emp.department.label}\nSalary: ${emp.salary} EGP',
                                ),
                                trailing: IconButton(
                                  icon: Icon(
                                    emp.isFavorite
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: emp.isFavorite ? Colors.red : null,
                                  ),
                                  onPressed: () => context
                                      .read<EmployeeCubit>()
                                      .toggleFavorite(emp),
                                ),
                                onTap: () => _openEditScreen(emp),
                                onLongPress: () => _deleteEmployee(emp),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
