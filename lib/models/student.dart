class Student {
  final String name;
  final String id;
  final String department;
  final String degree;

  Student({
    required this.name,
    required this.id,
    required this.department,
    required this.degree,
  });

  factory Student.fromMap(
    Map<String, dynamic> map,
  ) {
    return Student(
      name: map['name'] ?? '',
      id: map['id'] ?? '',
      department: map['department'] ?? '',
      degree: map['degree'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "name": name,
      "id": id,
      "department": department,
      "degree": degree,
    };
  }
}