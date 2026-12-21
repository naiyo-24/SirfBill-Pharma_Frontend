class Doctor {
  final String id;
  final String name;

  Doctor({required this.id, required this.name});

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(id: json['id'] ?? '', name: json['name'] ?? 'Unknown Doctor');
  }
}

class DoctorService {
  static Future<List<Doctor>> fetchDoctors() async {
    return [];
  }
}
