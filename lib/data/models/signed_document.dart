class SignedDocument {
  final String   id;
  final String   name;
  final String   originalPath;
  final String?  signedPath;
  final String   type;         // 'pdf' | 'image'
  final DateTime createdAt;
  final String?  signatureId;

  const SignedDocument({
    required this.id,
    required this.name,
    required this.originalPath,
    this.signedPath,
    required this.type,
    required this.createdAt,
    this.signatureId,
  });

  bool get isSigned => signedPath != null;

  Map<String, dynamic> toMap() => {
    'id':            id,
    'name':          name,
    'original_path': originalPath,
    'signed_path':   signedPath,
    'type':          type,
    'created_at':    createdAt.millisecondsSinceEpoch,
    'signature_id':  signatureId,
  };

  factory SignedDocument.fromMap(Map<String, dynamic> m) => SignedDocument(
    id:           m['id'] as String,
    name:         m['name'] as String,
    originalPath: m['original_path'] as String,
    signedPath:   m['signed_path'] as String?,
    type:         m['type'] as String,
    createdAt:    DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
    signatureId:  m['signature_id'] as String?,
  );

  SignedDocument copyWith({
    String?  signedPath,
    String?  signatureId,
  }) => SignedDocument(
    id:           id,
    name:         name,
    originalPath: originalPath,
    signedPath:   signedPath   ?? this.signedPath,
    type:         type,
    createdAt:    createdAt,
    signatureId:  signatureId  ?? this.signatureId,
  );
}
