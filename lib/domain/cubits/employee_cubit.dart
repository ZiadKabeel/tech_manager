import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/local/database_helper.dart';
import '../../data/models/employee.dart';
import '../../data/remote/api_service.dart';

// States
abstract class EmployeeState {}
class EmployeeLoading extends EmployeeState {}
class EmployeeLoaded extends EmployeeState {
  final List<Employee> employees;
  EmployeeLoaded(this.employees);
}
class EmployeeError extends EmployeeState {
  final String message;
  EmployeeError(this.message);
}

// Cubit
class EmployeeCubit extends Cubit<EmployeeState> {
  final DatabaseHelper dbHelper = DatabaseHelper.instance;
  final ApiService apiService = ApiService();

  EmployeeCubit() : super(EmployeeLoading());

  Future<void> loadEmployees() async {
    emit(EmployeeLoading());
    try {
      List<Employee> localData = await dbHelper.getEmployees();
      if (localData.isNotEmpty) emit(EmployeeLoaded(localData));

      final apiData = await apiService.fetchEmployees();
      debugPrint('Fetched ${apiData.length} employees from API');
      for (var emp in apiData) {
        await dbHelper.insertEmployee(emp);
      }
      
      final updatedData = await dbHelper.getEmployees();
      emit(EmployeeLoaded(updatedData));
    } catch (e) {
      final localData = await dbHelper.getEmployees();
      if (localData.isNotEmpty) {
        emit(EmployeeLoaded(localData));
      } else {
        emit(EmployeeError("No Internet and no local employee data found"));
      }
    }
  }

  Future<void> addEmployee(Employee employee) async {
    final newEmp = await dbHelper.insertEmployee(employee);
    await apiService.postEmployee(newEmp);
    loadEmployees();
  }

  Future<void> updateEmployee(Employee employee) async {
    await dbHelper.updateEmployee(employee);
    await apiService.updateEmployee(employee);
    loadEmployees();
  }

  Future<void> deleteEmployee(int id) async {
    await dbHelper.deleteEmployee(id);
    await apiService.deleteEmployee(id);
    loadEmployees();
  }

  Future<void> toggleFavorite(Employee employee) async {
    final updated = employee.copyWith(isFavorite: !employee.isFavorite);
    await updateEmployee(updated);
  }
}