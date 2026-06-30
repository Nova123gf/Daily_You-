const String albumsTable = 'albums';
const String albumEntriesTable = 'album_entries';
const String albumEntryImagesTable = 'album_entry_images';

class AlbumFields {
  static const List<String> values = [id, name, timeCreate, timeModified];
  static const String id = 'id';
  static const String name = 'name';
  static const String timeCreate = 'time_create';
  static const String timeModified = 'time_modified';
}

class AlbumEntryFields {
  static const List<String> values = [albumId, entryId, text, timeCreate];
  static const String albumId = 'album_id';
  static const String entryId = 'entry_id';
  static const String text = 'text';
  static const String timeCreate = 'time_create';
}

class AlbumEntryImageFields {
  static const List<String> values = [albumId, entryId, imageId];
  static const String albumId = 'album_id';
  static const String entryId = 'entry_id';
  static const String imageId = 'image_id';
}

class Album {
  final int? id;
  final String name;
  final DateTime timeCreate;
  final DateTime timeModified;

  const Album({
    this.id,
    required this.name,
    required this.timeCreate,
    required this.timeModified,
  });

  Album copy({
    int? id,
    String? name,
    DateTime? timeCreate,
    DateTime? timeModified,
  }) =>
      Album(
        id: id ?? this.id,
        name: name ?? this.name,
        timeCreate: timeCreate ?? this.timeCreate,
        timeModified: timeModified ?? this.timeModified,
      );

  static Album fromJson(Map<String, Object?> json) => Album(
        id: json[AlbumFields.id] as int?,
        name: json[AlbumFields.name] as String,
        timeCreate: DateTime.parse(json[AlbumFields.timeCreate] as String),
        timeModified: DateTime.parse(json[AlbumFields.timeModified] as String),
      );

  Map<String, Object?> toJson() => {
        AlbumFields.id: id,
        AlbumFields.name: name,
        AlbumFields.timeCreate: timeCreate.toIso8601String(),
        AlbumFields.timeModified: timeModified.toIso8601String(),
      };
}

class AlbumEntry {
  final int albumId;
  final int entryId;
  final String text;
  final DateTime timeCreate;

  const AlbumEntry({
    required this.albumId,
    required this.entryId,
    required this.text,
    required this.timeCreate,
  });

  AlbumEntry copy({
    int? albumId,
    int? entryId,
    String? text,
    DateTime? timeCreate,
  }) =>
      AlbumEntry(
        albumId: albumId ?? this.albumId,
        entryId: entryId ?? this.entryId,
        text: text ?? this.text,
        timeCreate: timeCreate ?? this.timeCreate,
      );

  static AlbumEntry fromJson(Map<String, Object?> json) => AlbumEntry(
        albumId: json[AlbumEntryFields.albumId] as int,
        entryId: json[AlbumEntryFields.entryId] as int,
        text: json[AlbumEntryFields.text] as String,
        timeCreate: DateTime.parse(json[AlbumEntryFields.timeCreate] as String),
      );

  Map<String, Object?> toJson() => {
        AlbumEntryFields.albumId: albumId,
        AlbumEntryFields.entryId: entryId,
        AlbumEntryFields.text: text,
        AlbumEntryFields.timeCreate: timeCreate.toIso8601String(),
      };
}
