enum EmployeeDepartment { engineering, design, hr, marketing, sales }

extension DepartmentExtension on EmployeeDepartment {
  String get label {
    switch (this) {
      case EmployeeDepartment.engineering: return 'Engineering';
      case EmployeeDepartment.design: return 'Design';
      case EmployeeDepartment.hr: return 'HR';
      case EmployeeDepartment.marketing: return 'Marketing';
      case EmployeeDepartment.sales: return 'Sales';
    }
  }
}

class Employee {
  final int id;
  final String fullName;
  final String jobTitle;
  final EmployeeDepartment department;
  final int salary;
  final bool isFavorite;

  Employee({
    required this.id,
    required this.fullName,
    required this.jobTitle,
    required this.department,
    required this.salary,
    required this.isFavorite,
  });

  Employee copyWith({
    int? id,
    String? fullName,
    String? jobTitle,
    EmployeeDepartment? department,
    int? salary,
    bool? isFavorite,
  }) {
    return Employee(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      jobTitle: jobTitle ?? this.jobTitle,
      department: department ?? this.department,
      salary: salary ?? this.salary,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != 0) 'id': id, 
      'fullName': fullName,
      'jobTitle': jobTitle,
      'department': department.name,
      'salary': salary,
      'isFavorite': isFavorite ? 1 : 0, // SQLite needs 1/0
    };
  }

  Map<String, dynamic> toApiMap() {
    return {
      if (id != 0) 'id': id, 
      'fullName': fullName,
      'jobTitle': jobTitle,
      'department': department.name,
      'salary': salary.toString(),
      'isFavorite': isFavorite, // API uses boolean
    };
  }

  factory Employee.fromMap(Map<String, dynamic> map) {
    int parsedSalary = 0;
    if (map['salary'] is String) {
      parsedSalary = int.tryParse(map['salary']) ?? 0;
    } else if (map['salary'] is int) {
      parsedSalary = map['salary'];
    }

    bool parsedIsFavorite = false;
    if (map['isFavorite'] is bool) {
      parsedIsFavorite = map['isFavorite'];
    } else if (map['isFavorite'] is int) {
      parsedIsFavorite = map['isFavorite'] == 1;
    }

    return Employee(
      id: map['id'] is String ? int.tryParse(map['id']) ?? 0 : map['id']?.toInt() ?? 0,
      fullName: map['fullName'] ?? '',
      jobTitle: map['jobTitle'] ?? '',
      department: EmployeeDepartment.values.firstWhere(
        (e) => e.name.toLowerCase() == map['department']?.toString().toLowerCase(),
        orElse: () => EmployeeDepartment.engineering,
      ),
      salary: parsedSalary,
      isFavorite: parsedIsFavorite,
    );
  }
}