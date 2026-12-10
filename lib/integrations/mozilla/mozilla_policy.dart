import 'dart:convert';

import '../../domain/search_engine.dart';

/// One entry of the Firefox enterprise policy `SearchEngines.Add`.
///
/// Reference: https://firefox-admin-docs.mozilla.org/reference/policies/searchengines/
/// Only `Name` and `URLTemplate` are required. `Method` is omitted because
/// `GET`, its default, is the only method the application supports.
final class MozillaPolicyEngine {
  const MozillaPolicyEngine({
    required this.name,
    required this.urlTemplate,
    this.alias,
    this.description,
    this.iconUrl,
  });

  factory MozillaPolicyEngine.fromSearchEngine(SearchEngine engine) =>
      MozillaPolicyEngine(
        name: engine.name,
        urlTemplate: engine.urlTemplate,
        alias: engine.alias,
        description: engine.description,
        iconUrl: engine.iconUrl,
      );

  final String name;
  final String urlTemplate;
  final String? alias;
  final String? description;
  final String? iconUrl;

  Map<String, Object> toJson() => {
    'Name': name,
    'URLTemplate': urlTemplate,
    'Alias': ?alias,
    'Description': ?description,
    'IconURL': ?iconUrl,
  };
}

/// What exporting changes in a policy document.
final class PolicyExport {
  const PolicyExport({
    required this.content,
    required this.added,
    required this.replaced,
    required this.keptEngines,
    required this.keptPolicies,
  });

  /// The resulting `policies.json` text.
  final String content;

  /// Engines that were not in the document before.
  final int added;

  /// Existing `SearchEngines.Add` entries replaced because they have the same
  /// name as an exported engine.
  final int replaced;

  /// Existing `SearchEngines.Add` entries left as they were.
  final int keptEngines;

  /// Other top-level policies left as they were.
  final int keptPolicies;
}

/// Builds Firefox `policies.json` documents containing search engines.
abstract final class MozillaPolicyExporter {
  /// A new document with only [engines] under `SearchEngines.Add`.
  static PolicyExport create(Iterable<SearchEngine> engines) =>
      merge(const {}, engines);

  /// Adds [engines] to the existing document [source], preserving everything
  /// that does not belong to them: other policies, other `SearchEngines`
  /// keys and `Add` entries with other names, all in their original order.
  /// An existing entry with the same name (case-insensitive, as names
  /// identify engines in Firefox) is replaced in place.
  ///
  /// Throws [PolicyFormatException] when [source] is not a policy document
  /// this method can safely modify.
  static PolicyExport mergeInto(String source, Iterable<SearchEngine> engines) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (e) {
      throw PolicyFormatException(PolicyFormatError.invalidJson, e.message);
    }
    if (decoded is! Map<String, Object?>) {
      throw const PolicyFormatException(PolicyFormatError.notAnObject);
    }
    return merge(decoded, engines);
  }

  /// See [mergeInto]; [document] is an already decoded JSON object.
  static PolicyExport merge(
    Map<String, Object?> document,
    Iterable<SearchEngine> engines,
  ) {
    final policies = _object(document['policies'], 'policies');
    final searchEngines = _object(
      policies['SearchEngines'],
      'policies.SearchEngines',
    );
    final existingAdd = searchEngines['Add'] ?? const <Object?>[];
    if (existingAdd is! List<Object?>) {
      throw const PolicyFormatException(
        PolicyFormatError.unexpectedShape,
        'policies.SearchEngines.Add',
      );
    }

    final pending = {
      for (final engine in engines)
        _nameKey(engine.name): MozillaPolicyEngine.fromSearchEngine(engine)
            .toJson(),
    };
    var replaced = 0;
    final add = <Object?>[];
    for (final entry in existingAdd) {
      final name = _entryName(entry);
      final replacement = name == null ? null : pending.remove(_nameKey(name));
      if (replacement != null) replaced++;
      add.add(replacement ?? entry);
    }
    final added = pending.length;
    add.addAll(pending.values);

    final result = {
      ...document,
      'policies': {
        ...policies,
        'SearchEngines': {...searchEngines, 'Add': add},
      },
    };
    return PolicyExport(
      content: '${const JsonEncoder.withIndent('  ').convert(result)}\n',
      added: added,
      replaced: replaced,
      keptEngines: existingAdd.length - replaced,
      keptPolicies: policies.keys.where((k) => k != 'SearchEngines').length,
    );
  }

  /// Names whose engines would collide in Firefox, which identifies search
  /// engines by name.
  static Set<String> duplicateNames(Iterable<SearchEngine> engines) {
    final byKey = <String, List<String>>{};
    for (final engine in engines) {
      (byKey[_nameKey(engine.name)] ??= []).add(engine.name);
    }
    return {
      for (final names in byKey.values)
        if (names.length > 1) ...names,
    };
  }

  static String _nameKey(String name) => name.trim().toLowerCase();

  static String? _entryName(Object? entry) => switch (entry) {
    {'Name': final String name} => name,
    _ => null,
  };

  static Map<String, Object?> _object(Object? value, String path) =>
      switch (value) {
        null => const {},
        final Map<String, Object?> map => map,
        _ => throw PolicyFormatException(
          PolicyFormatError.unexpectedShape,
          path,
        ),
      };
}

enum PolicyFormatError { invalidJson, notAnObject, unexpectedShape }

final class PolicyFormatException implements Exception {
  const PolicyFormatException(this.error, [this.detail]);

  final PolicyFormatError error;
  final String? detail;

  @override
  String toString() =>
      'PolicyFormatException(${error.name}'
      '${detail == null ? '' : ': $detail'})';
}
