class Student {
  final int id;
  final String name;
  final int standard;
  final DateTime dob;
  final String parentPhone;
  final String place;
  bool? status;

  Student({
    required this.id,
    required this.name,
    required this.standard,
    required this.dob,
    required this.parentPhone,
    required this.place,
    this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'standard': standard,
      'dob': dob.toIso8601String(),
      'parentPhone': parentPhone,
      'place': place,
      'status': status,
    };
  }

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'],
      standard: json['standard'],
      dob: DateTime.parse(json['dob']),
      parentPhone: json['parentPhone'],
      place: json['place'],
      status: json['status'],
    );
  }
}
