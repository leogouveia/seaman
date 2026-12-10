import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yaru/yaru.dart';

import '../../domain/search_engine.dart';
import '../../l10n/app_localizations.dart';

/// One row of the engine list: icon, name, alias and URL, with edit and
/// delete actions as buttons, a context menu (secondary click) and keyboard
/// shortcuts (Enter edits, Delete deletes).
class EngineListTile extends StatelessWidget {
  const EngineListTile({
    super.key,
    required this.engine,
    required this.onEdit,
    required this.onDelete,
    this.enabled = true,
  });

  final SearchEngine engine;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return CallbackShortcuts(
      bindings: {
        if (enabled) const SingleActivator(LogicalKeyboardKey.delete): onDelete,
      },
      child: GestureDetector(
        // The context menu repeats the row's edit and delete buttons; without
        // this, screen readers see an extra unnamed "tap" around the row.
        excludeFromSemantics: true,
        onSecondaryTapUp: enabled
            ? (details) => _showContextMenu(context, details.globalPosition)
            : null,
        child: ListTile(
          enabled: enabled,
          onTap: onEdit,
          leading: EngineIcon(engine: engine),
          title: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: engine.name),
                const TextSpan(text: '  '),
                TextSpan(
                  text: engine.alias,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            engine.urlTemplate,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              YaruIconButton(
                icon: const Icon(YaruIcons.pen),
                tooltip: l10n.editAction,
                onPressed: enabled ? onEdit : null,
              ),
              YaruIconButton(
                icon: const Icon(YaruIcons.trash),
                tooltip: l10n.deleteAction,
                onPressed: enabled ? onDelete : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showContextMenu(BuildContext context, Offset position) async {
    final l10n = AppLocalizations.of(context);
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final action = await showMenu<VoidCallback>(
      context: context,
      position: RelativeRect.fromRect(
        position & Size.zero,
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem(value: onEdit, child: Text(l10n.editAction)),
        PopupMenuItem(value: onDelete, child: Text(l10n.deleteAction)),
      ],
    );
    action?.call();
  }
}

/// The engine's icon when it is an embedded `data:` image, otherwise its
/// initial. Remote icons are never fetched implicitly: the app works offline
/// unless the user explicitly asks for a network operation.
class EngineIcon extends StatefulWidget {
  const EngineIcon({super.key, required this.engine, this.size = 32});

  final SearchEngine engine;
  final double size;

  @override
  State<EngineIcon> createState() => _EngineIconState();
}

class _EngineIconState extends State<EngineIcon> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _bytes = _decode(widget.engine.iconUrl);
  }

  @override
  void didUpdateWidget(EngineIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.engine.iconUrl != widget.engine.iconUrl) {
      _bytes = _decode(widget.engine.iconUrl);
    }
  }

  static Uint8List? _decode(String? iconUrl) {
    if (iconUrl == null || !iconUrl.startsWith('data:')) return null;
    try {
      return UriData.parse(iconUrl).contentAsBytes();
    } on FormatException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    final fallback = _InitialAvatar(
      name: widget.engine.name,
      size: widget.size,
    );
    if (bytes == null) return fallback;
    return SizedBox.square(
      dimension: widget.size,
      child: Image.memory(
        bytes,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: colors.secondaryContainer,
        foregroundColor: colors.onSecondaryContainer,
        child: Text(initial),
      ),
    );
  }
}
