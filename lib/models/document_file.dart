import 'package:equatable/equatable.dart';

class DocumentFile extends Equatable {
  const DocumentFile({
    required this.id,
    required this.name,
    required this.path,
    required this.size,
    required this.createdAt,
    required this.type,
    this.isFavorite = false,
  });

  final String id;
  final String name;
  final String path;
  final int size;
  final DateTime createdAt;
  final String type;
  final bool isFavorite;

  @override
  List<Object?> get props => [id, name, path, size, createdAt, type, isFavorite];

  DocumentFile copyWith({
    String? id,
    String? name,
    String? path,
    int? size,
    DateTime? createdAt,
    String? type,
    bool? isFavorite,
  }) {
    return DocumentFile(
      id: id ?? this.id,
      name: name ?? this.name,
      path: path ?? this.path,
      size: size ?? this.size,
      createdAt: createdAt ?? this.createdAt,
      type: type ?? this.type,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'path': path,
      'size': size,
      'createdAt': createdAt.toIso8601String(),
      'type': type,
      'isFavorite': isFavorite,
    };
  }
}
