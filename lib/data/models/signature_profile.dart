class SignatureProfile {
  final String   id;
  final String   name;
  final String   imagePath;
  final DateTime createdAt;
  final bool     isDefault;

  const SignatureProfile({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.createdAt,
    this.isDefault = false,
  });

  Map<String, dynamic> toMap() => {
    'id':         id,
    'name':       name,
    'image_path': imagePath,
    'created_at': createdAt.millisecondsSinceEpoch,
    'is_default': isDefault ? 1 : 0,
  };

  factory SignatureProfile.fromMap(Map<String, dynamic> m) => SignatureProfile(
    id:        m['id'] as String,
    name:      m['name'] as String,
    imagePath: m['image_path'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
    isDefault: (m['is_default'] as int) == 1,
  );

  SignatureProfile copyWith({String? name, bool? isDefault}) => SignatureProfile(
    id:        id,
    name:      name      ?? this.name,
    imagePath: imagePath,
    createdAt: createdAt,
    isDefault: isDefault ?? this.isDefault,
  );
}
