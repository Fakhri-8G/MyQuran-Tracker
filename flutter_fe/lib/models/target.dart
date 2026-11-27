
class Target {
  final int id;
  final String name;

  Target({
    required this.id,
    required this.name,
  });

  factory Target.fromJson(Map<String, dynamic> json) {
    return Target(
      id: json['id'],
      name: json['name'],
    );
  }
}
