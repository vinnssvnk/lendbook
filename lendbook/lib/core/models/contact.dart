class Contact {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String note;

  const Contact({
    required this.id,
    required this.name,
    this.phone = '',
    this.email = '',
    this.note = '',
  });

  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Contact copyWith({
    String? name,
    String? phone,
    String? email,
    String? note,
  }) {
    return Contact(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      note: note ?? this.note,
    );
  }
}