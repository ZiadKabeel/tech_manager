import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../models/employee.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'https://retoolapi.dev/ggfBeA')); // Placeholder API

  Future<List<Employee>> fetchEmployees() async {
    try {
      //debugPrint('Fetching employees from API...');
      final response = await _dio.get('/employees');
      //debugPrint('API Response: ${response.data}');
      return (response.data as List).map((e) => Employee.fromMap(e)).toList();
    } catch (e) {
      debugPrint('API Error: $e');
      throw Exception('Failed to fetch from API: $e');
    }
  }

  Future<void> postEmployee(Employee employee) async {
     try {
       await _dio.post('/employees', data: employee.toApiMap());
     } catch (e) {
       debugPrint('API Post Error: $e');
       throw Exception('Failed to post to API: $e');
     }
  }

  Future<void> updateEmployee(Employee employee) async {
     try {
       await _dio.put('/employees/${employee.id}', data: employee.toApiMap());
     } catch (e) {
       debugPrint('API Update Error: $e');
       throw Exception('Failed to update API: $e');
     }
  }

  Future<void> deleteEmployee(int id) async {
     try {
       await _dio.delete('/employees/$id');
     } catch (e) {
       debugPrint('API Delete Error: $e');
       throw Exception('Failed to delete from API: $e');
     }
  }
}