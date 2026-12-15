import 'interface_strings.dart';
import 'visual_style.dart';

import 'package:flutter/material.dart';

/// Shared presentation for backup summaries, results and bounded record lists.
class BackupSummary extends StatelessWidget {
  const BackupSummary(this.rows, {super.key, this.embedded = false});
  final bool embedded;
  final List<(String, String)> rows;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, (label, value)) in rows.indexed) ...[
          if (!embedded && index > 0)
            const Divider(height: .5, thickness: .5, indent: 16),
          Padding(
            padding: embedded
                ? const EdgeInsets.symmetric(vertical: 4)
                : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: LayoutBuilder(
              builder: (context, box) {
                final large =
                    MediaQuery.textScalerOf(context).scale(16) > 20 ||
                    box.maxWidth < 280;
                final title = Text(
                  label,
                  style: TextStyle(
                    fontSize: embedded ? 13 : 15,
                    fontWeight: FontWeight.w400,
                    color: embedded
                        ? colors.onSurfaceVariant
                        : colors.onSurface,
                  ),
                );
                final detail = Text(
                  value,
                  style: TextStyle(
                    fontSize: embedded ? 13 : 15,
                    fontWeight: FontWeight.w500,
                    color: embedded
                        ? colors.onSurface
                        : colors.onSurfaceVariant,
                    fontFeatures: PhotoTreeStyle.tabularFigures,
                  ),
                );
                return large
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [title, const SizedBox(height: 4), detail],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: title),
                          const SizedBox(width: 16),
                          Flexible(child: detail),
                        ],
                      );
              },
            ),
          ),
        ],
      ],
    );
    return embedded
        ? Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: content,
          )
        : Card(child: content);
  }
}

class BackupNotice extends StatelessWidget {
  const BackupNotice(this.message, {super.key, this.warning = false});
  final String message;
  final bool warning;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    return Semantics(
      liveRegion: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: warning
              ? colors.error.withValues(alpha: dark ? .14 : .08)
              : colors.onSurface.withValues(alpha: dark ? .07 : .045),
          border: warning
              ? Border.all(
                  width: .5,
                  color: colors.error.withValues(alpha: .22),
                )
              : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              warning
                  ? Icons.error_outline_rounded
                  : Icons.info_outline_rounded,
              size: 20,
              color: warning ? colors.error : colors.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.domainText(message),
                style: TextStyle(
                  fontSize: 13,
                  height: 18 / 13,
                  color: warning ? colors.onSurface : colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BackupRecords<T> extends StatefulWidget {
  const BackupRecords({
    super.key,
    required this.items,
    required this.label,
    required this.builder,
    this.searchLabel = '搜索记录',
  });
  final List<T> items;
  final String Function(T) label;
  final Widget Function(T) builder;
  final String searchLabel;
  @override
  State<BackupRecords<T>> createState() => _BackupRecordsState<T>();
}

class _BackupRecordsState<T> extends State<BackupRecords<T>> {
  String _query = '';
  int _page = 0;
  @override
  Widget build(BuildContext context) {
    final items = widget.items
        .where(
          (x) => widget.label(x).toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
    final pages = (items.length / 8).ceil().clamp(1, 1 << 30);
    final page = _page.clamp(0, pages - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.items.length > 8)
          TextField(
            key: const PageStorageKey('backup-records-search'),
            decoration: InputDecoration(
              labelText: context.tr(widget.searchLabel),
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (v) => setState(() {
              _query = v;
              _page = 0;
            }),
          ),
        if (items.isEmpty)
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(context.tr('没有符合条件的记录')),
          ),
        ...items.skip(page * 8).take(8).map(widget.builder),
        if (pages > 1)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(
                onPressed: page == 0
                    ? null
                    : () => setState(() => _page = page - 1),
                child: Text(context.tr('上一页')),
              ),
              Text(
                context.tr('{0} / {1} · 共 {2} 条', [
                  page + 1,
                  pages,
                  items.length,
                ]),
              ),
              TextButton(
                onPressed: page == pages - 1
                    ? null
                    : () => setState(() => _page = page + 1),
                child: Text(context.tr('下一页')),
              ),
            ],
          ),
      ],
    );
  }
}
