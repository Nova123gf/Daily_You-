import 'package:daily_you/database/album_dao.dart';
import 'package:daily_you/database/app_database.dart';
import 'package:daily_you/models/album.dart';
import 'package:daily_you/models/entry.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/providers/entry_images_provider.dart';
import 'package:flutter/material.dart';

class AlbumEntryView {
  final AlbumEntry albumEntry;
  final Entry entry;
  final Entry displayEntry;

  const AlbumEntryView({
    required this.albumEntry,
    required this.entry,
    required this.displayEntry,
  });
}

class AlbumsProvider with ChangeNotifier {
  static final AlbumsProvider instance = AlbumsProvider._init();

  AlbumsProvider._init();

  List<Album> albums = List.empty();
  Map<int, List<AlbumEntry>> _entriesByAlbum = {};
  Map<String, List<int>> _imageIdsByAlbumEntry = {};

  Future<void> load() async {
    albums = await AlbumDao.getAll();
    _entriesByAlbum = await AlbumDao.getEntriesByAlbum();
    _imageIdsByAlbumEntry = await AlbumDao.getImageIdsByAlbumEntry();
    notifyListeners();
  }

  Future<Album> add(String name) async {
    final now = DateTime.now();
    final album = await AlbumDao.add(
      Album(name: name, timeCreate: now, timeModified: now),
    );
    albums = [album, ...albums];
    _entriesByAlbum[album.id!] = [];
    await AppDatabase.instance.updateExternalDatabase();
    notifyListeners();
    return album;
  }

  Future<void> update(Album album, String name) async {
    final updated = album.copy(name: name, timeModified: DateTime.now());
    await AlbumDao.update(updated);
    final index = albums.indexWhere((x) => x.id == album.id);
    if (index != -1) {
      albums[index] = updated;
    }
    await AppDatabase.instance.updateExternalDatabase();
    notifyListeners();
  }

  Future<void> remove(Album album) async {
    await AlbumDao.remove(album.id!);
    albums = albums.where((x) => x.id != album.id).toList();
    _entriesByAlbum.remove(album.id);
    await AppDatabase.instance.updateExternalDatabase();
    notifyListeners();
  }

  Future<void> addEntry(Album album, Entry entry,
      {bool skipNotify = false}) async {
    final imageIds = EntryImagesProvider.instance
        .getForEntry(entry)
        .map((image) => image.id)
        .whereType<int>()
        .toList();
    await AlbumDao.addEntry(album.id!, entry.id!, entry.text, imageIds);
    _entriesByAlbum.putIfAbsent(album.id!, () => []);
    if (!_entriesByAlbum[album.id!]!.any((x) => x.entryId == entry.id)) {
      _entriesByAlbum[album.id!]!.insert(
        0,
        AlbumEntry(
          albumId: album.id!,
          entryId: entry.id!,
          text: entry.text,
          timeCreate: DateTime.now(),
        ),
      );
      _imageIdsByAlbumEntry[_key(album.id!, entry.id!)] = imageIds;
    }
    await AppDatabase.instance.updateExternalDatabase();
    if (!skipNotify) {
      notifyListeners();
    }
  }

  Future<void> addEntries(Album album, List<Entry> entries) async {
    for (final entry in entries) {
      await addEntry(album, entry, skipNotify: true);
    }
    notifyListeners();
  }

  Future<void> updateEntry(
    Album album,
    Entry entry,
    String text,
    List<int> imageIds,
  ) async {
    await AlbumDao.updateEntry(album.id!, entry.id!, text, imageIds);
    final list = _entriesByAlbum[album.id] ?? [];
    final index = list.indexWhere((x) => x.entryId == entry.id);
    if (index != -1) {
      list[index] = list[index].copy(text: text);
    }
    _imageIdsByAlbumEntry[_key(album.id!, entry.id!)] = imageIds;
    await AppDatabase.instance.updateExternalDatabase();
    notifyListeners();
  }

  Future<void> removeEntry(Album album, Entry entry) async {
    await AlbumDao.removeEntry(album.id!, entry.id!);
    _entriesByAlbum[album.id]?.removeWhere((x) => x.entryId == entry.id);
    _imageIdsByAlbumEntry.remove(_key(album.id!, entry.id!));
    await AppDatabase.instance.updateExternalDatabase();
    notifyListeners();
  }

  bool containsEntry(Album album, Entry entry) {
    return _entriesByAlbum[album.id]?.any((x) => x.entryId == entry.id) ??
        false;
  }

  int entryCount(Album album) => _entriesByAlbum[album.id]?.length ?? 0;

  List<Entry> getEntries(Album album) {
    return getEntryViews(album).map((view) => view.displayEntry).toList();
  }

  List<AlbumEntryView> getEntryViews(Album album) {
    final albumEntries = _entriesByAlbum[album.id] ?? [];
    final entriesById = EntriesProvider.instance.entriesById;
    return albumEntries
        .map((albumEntry) {
          final entry = entriesById[albumEntry.entryId];
          if (entry == null) return null;
          return AlbumEntryView(
            albumEntry: albumEntry,
            entry: entry,
            displayEntry: entry.copy(text: albumEntry.text),
          );
        })
        .whereType<AlbumEntryView>()
        .toList(growable: false);
  }

  List<int> getSelectedImageIds(Album album, Entry entry) {
    return _imageIdsByAlbumEntry[_key(album.id!, entry.id!)] ?? [];
  }

  String _key(int albumId, int entryId) => '$albumId:$entryId';
}
