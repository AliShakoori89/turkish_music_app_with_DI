
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:ritim/data/data_base/database_migration.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  group('DatabaseMigration', () {
    late Database db;

    setUp(() async {
      db = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE RecentlyPlaylistTable (
                songId INTEGER PRIMARY KEY AUTOINCREMENT,
                songName TEXT,
                singerName TEXT,
                imageFilePath TEXT,
                audioFilePath TEXT,
                audioFileMin TEXT,
                audioFileSec TEXT,
                albumName TEXT,
                audioFileAlbumId INTEGER,
                translation TEXT
              )
            ''');

            await db.insert('RecentlyPlaylistTable', {
              'songName': 'Test Song',
              'singerName': 'Test Singer',
              'audioFilePath': '/music/test.mp3',
            });
          },
        ),
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('preserves existing records when migrating from version 1', () async {
      await DatabaseMigration.migrate(db, 1, 3);

      final rows = await db.query('RecentlyPlaylistTable');

      expect(rows, hasLength(1));
      expect(rows.first['songName'], 'Test Song');
      expect(rows.first['singerName'], 'Test Singer');
      expect(rows.first['audioFilePath'], '/music/test.mp3');
      expect(rows.first['played_at'], isA<int>());
      expect(rows.first['played_at'], greaterThan(0));
    });

    test('does not overwrite existing played_at values', () async {
      await db.execute('''
        ALTER TABLE RecentlyPlaylistTable
        ADD COLUMN played_at INTEGER
      ''');

      const existingTimestamp = 1700000000000;

      await db.update(
        'RecentlyPlaylistTable',
        {'played_at': existingTimestamp},
      );

      await DatabaseMigration.migrate(db, 2, 3);

      final rows = await db.query('RecentlyPlaylistTable');

      expect(rows.first['played_at'], existingTimestamp);
    });

    test('does not delete existing records when played_at exists', () async {
      await db.execute('''
        ALTER TABLE RecentlyPlaylistTable
        ADD COLUMN played_at INTEGER
      ''');

      await db.update(
        'RecentlyPlaylistTable',
        {'played_at': 1700000000000},
      );

      await DatabaseMigration.migrate(db, 2, 3);

      final rows = await db.query('RecentlyPlaylistTable');

      expect(rows, hasLength(1));
      expect(rows.first['songName'], 'Test Song');
    });
  });
}
