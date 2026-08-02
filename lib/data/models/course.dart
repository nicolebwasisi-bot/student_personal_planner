class Course {
  final String id;
  final String name;
  final String code;
  final int colorIndex;

  const Course({
    required this.id,
    required this.name,
    required this.code,
    required this.colorIndex,
  });

  Course copyWith({String? name, String? code, int? colorIndex}) {
    return Course(
      id: id,
      name: name ?? this.name,
      code: code ?? this.code,
      colorIndex: colorIndex ?? this.colorIndex,
    );
  }
}
