import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phototree/media/media_source.dart';
import 'package:phototree/ui/interface_strings.dart';

void main() {
  for (final code in ['zh', 'en']) {
    testWidgets('media counts, permissions and selection summaries in $code', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(code),
          supportedLocales: const [Locale('zh'), Locale('en')],
          localizationsDelegates: const [
            InterfaceStrings(),
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const Scaffold(),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(Scaffold));
      final english = code == 'en';
      expect(context.mediaCountText(0), english ? '0 items' : '0 项');
      expect(context.mediaCountText(1), english ? '1 item' : '1 项');
      expect(
        context.mediaCountText(1234567, limited: true),
        english ? '1,234,567 items · Limited' : '1,234,567 项 · 部分访问',
      );
      const image = Photo(id: 1, directory: 'Pictures/A/');
      const video = Photo(
        id: 2,
        directory: 'Pictures/A/',
        kind: MediaKind.video,
      );
      expect(context.selectionSummary([]), isEmpty);
      expect(context.selectionSummary([video], mixedOnly: true), isEmpty);
      expect(
        context.selectionSummary([image, video], mixedOnly: true),
        english ? '1 photo · 1 video' : '1 张图片 · 1 个视频',
      );
      expect(
        context.selectionSummary(List.filled(1000, image)),
        english ? '1,000 photos' : '1,000 张图片',
      );
      expect(
        context.accessDescription(
          const MediaPermissions(
            images: PhotoAccess.limited,
            videos: PhotoAccess.limited,
          ),
        ),
        english ? 'Selected media only' : '仅访问已选媒体',
      );
      expect(
        context.accessDescription(
          const MediaPermissions(
            images: PhotoAccess.full,
            videos: PhotoAccess.denied,
          ),
        ),
        english ? 'Photos (Full) · Videos (Off)' : '图片（全部）· 视频（未授权）',
      );
    });
  }
}
