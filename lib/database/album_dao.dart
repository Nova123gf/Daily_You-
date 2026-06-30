import 'package:daily_you/database/app_database.dart';
import 'package:daily_you/models/album.dart';
import 'package:sqflite/sqflite.dart';

class AlbumDao {
  static Future<List<Album>> getAll() async {
    final result = await AppDatabase.instance.database!
        .query(albumsTable, orderBy: '${AlbumFields.timeModified} DESC');

    return result.map((json) => Album.fromJson(json)).toList();
  }

  static Future<Album> add(Album album) async {
    final id = await AppDatabase.instance.database!
        .insert(albumsTable, album.toJson());
    return album.copy(id: id);
  }

  static Future<void> update(Album album) async {
    await AppDatabase.instance.database!.update(
      albumsTable,
      album.toJson(),
      where: '${AlbumFields.id} = ?',
      whereArgs: [album.id],
    );
  }

  static Future<void> remove(int id) async {
    final db = AppDatabase.instance.database!;
    await db.delete(
      albumEntryImagesTable,
      where: '${AlbumEntryImageFields.albumId} = ?',
      whereArgs: [id],
    );
    await db.delete(
      albumEntriesTable,
      where: '${AlbumEntryFields.albumId} = ?',
      whereArgs: [id],
    );
    await db.delete(
      albumsTable,
      where: '${AlbumFields.id} = ?',
      whereArgs: [id],
    );
  }

  static Future<Map<int, List<AlbumEntry>>> getEntriesByAlbum() async {
    final result = await AppDatabase.instance.database!.query(
      albumEntriesTable,
      orderBy: '${AlbumEntryFields.timeCreate} DESC',
    );
    final map = <int, List<AlbumEntry>>{};
    for (final row in result) {
      final albumEntry = AlbumEntry.fromJson(row);
      map.putIfAbsent(albumEntry.albumId, () => []).add(albumEntry);
    }
    return map;
  }

  static Future<Map<String, List<int>>> getImageIdsByAlbumEntry() async {
    final result =
        await AppDatabase.instance.database!.query(albumEntryImagesTable);
    final map = <String, List<int>>{};
    for (final row in result) {
      final albumId = row[AlbumEntryImageFields.albumId] as int;
      final entryId = row[AlbumEntryImageFields.entryId] as int;
      final imageId = row[AlbumEntryImageFields.imageId] as int;
      map.putIfAbsent('$albumId:$entryId', () => []).add(imageId);
    }
    return map;
  }

  static Future<void> addEntry(
    int albumId,
    int entryId,
    String text,
    List<int> imageIds,
  ) async {
    final db = AppDatabase.instance.database!;
    await db.transaction((txn) async {
      await txn.insert(
        albumEntriesTable,
        {
          AlbumEntryFields.albumId: albumId,
          AlbumEntryFields.entryId: entryId,
          AlbumEntryFields.text: text,
          AlbumEntryFields.timeCreate: DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      for (final imageId in imageIds) {
        await txn.insert(
          albumEntryImagesTable,
          {
            AlbumEntryImageFields.albumId: albumId,
            AlbumEntryImageFields.entryId: entryId,
            AlbumEntryImageFields.imageId: imageId,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });
  }

  static Future<void> updateEntry(
    int albumId,
    int entryId,
    String text,
    List<int> imageIds,
  ) async {
    final db = AppDatabase.instance.database!;
    await db.transaction((txn) async {
      await txn.update(
        albumEntriesTable,
        {AlbumEntryFields.text: text},
        where:
            '${AlbumEntryFields.albumId} = ? AND ${AlbumEntryFields.entryId} = ?',
        whereArgs: [albumId, entryId],
      );
      await txn.delete(
        albumEntryImagesTable,
        where:
            '${AlbumEntryImageFields.albumId} = ? AND ${AlbumEntryImageFields.entryId} = ?',
        whereArgs: [albumId, entryId],
      );
      for (final imageId in imageIds) {
        await txn.insert(
          albumEntryImagesTable,
          {
            AlbumEntryImageFields.albumId: albumId,
            AlbumEntryImageFields.entryId: entryId,
            AlbumEntryImageFields.imageId: imageId,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    });
  }

  static Future<void> removeEntry(int albumId, int entryId) async {
    final db = AppDatabase.instance.database!;
    await db.delete(albumEntryImagesTable,
        where:
            '${AlbumEntryImageFields.albumId} = ? AND ${AlbumEntryImageFields.entryId} = ?',
        whereArgs: [albumId, entryId]);
    await db.delete(albumEntriesTable,
        where:
            '${AlbumEntryFields.albumId} = ? AND ${AlbumEntryFields.entryId} = ?',
        whereArgs: [albumId, entryId]);
  }
}
