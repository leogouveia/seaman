// Standalone helper run as a separate process by json_engine_store_test.dart
// to check that the file lock serializes writers across processes.
//
// Usage: dart test/support/store_writer.dart <file> <prefix> <count>
import 'dart:io';

import 'package:seaman/data/json_engine_store.dart';
import 'package:seaman/domain/search_engine.dart';

Future<void> main(List<String> args) async {
  final store = JsonEngineStore(File(args[0]));
  final prefix = args[1];
  final count = int.parse(args[2]);
  for (var i = 0; i < count; i++) {
    await store.update(
      (current) => [
        ...current,
        SearchEngine(
          id: '$prefix-$i',
          name: '$prefix $i',
          alias: '@$prefix$i',
          urlTemplate: 'https://example.com/{searchTerms}',
        ),
      ],
    );
  }
}
