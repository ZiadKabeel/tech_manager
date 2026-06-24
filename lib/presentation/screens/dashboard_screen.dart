import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/cubits/employee_cubit.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        leading: const Icon(Icons.dashboard_outlined),
        actions: [
          Icon(Icons.notifications_none_outlined),
          const SizedBox(width: 16),
        ],
      ),
      body: BlocBuilder<EmployeeCubit, EmployeeState>(
        builder: (context, state) {
          int total = 0, favs = 0, depts = 0, avgSalary = 0;
          if (state is EmployeeLoaded) {
            total = state.employees.length;
            favs = state.employees.where((e) => e.isFavorite).length;
            depts = state.employees.map((e) => e.department).toSet().length;
            if (total > 0) {
              avgSalary =
                  (state.employees.fold(0, (sum, e) => sum + e.salary) / total)
                      .round();
            }
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const Icon(Icons.corporate_fare, size: 64),
                      const SizedBox(height: 16),
                      const Text(
                        'Company Overview',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text('HR summary and employee insights'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.5,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _statCard(
                    context,
                    'Employees',
                    total.toString(),
                    Icons.groups,
                    Colors.blue,
                  ),
                  _statCard(
                    context,
                    'Favorites',
                    favs.toString(),
                    Icons.favorite,
                    Colors.red,
                  ),
                  _statCard(
                    context,
                    'Departments',
                    depts.toString(),
                    Icons.account_tree,
                    Colors.green,
                  ),
                  _statCard(
                    context,
                    'Avg Salary',
                    '$avgSalary',
                    Icons.payments,
                    Colors.orange,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Recent Activity',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Card(
                child: ListTile(
                  leading: Icon(Icons.person_add),
                  title: Text('New employee added'),
                ),
              ),
              Card(
                child: ListTile(
                  leading: Icon(Icons.edit),
                  title: Text('Employee profile updated'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _statCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color ? color,
  ) {
    return Card(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 48, color: color ?? Theme.of(context).colorScheme.primary ),
          const SizedBox(width: 16),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title),
              Text(
                value,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
