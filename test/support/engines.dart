import 'package:seaman/domain/search_engine.dart';

SearchEngine engine({
  String id = 'id-1',
  String name = 'GitHub',
  String alias = '@gh',
  String urlTemplate = 'https://github.com/search?q={searchTerms}',
  String? description,
  String? iconUrl,
}) => SearchEngine(
  id: id,
  name: name,
  alias: alias,
  urlTemplate: urlTemplate,
  description: description,
  iconUrl: iconUrl,
);

SearchEngineDraft draft({
  String name = 'GitHub',
  String alias = '@gh',
  String urlTemplate = 'https://github.com/search?q={searchTerms}',
  String description = '',
  String iconUrl = '',
}) => SearchEngineDraft(
  name: name,
  alias: alias,
  urlTemplate: urlTemplate,
  description: description,
  iconUrl: iconUrl,
);
