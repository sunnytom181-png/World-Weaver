import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:markdown/markdown.dart' as markdown;

import '../domain/appearance.dart';
import 'app_database.dart';
import 'reader_projection.dart';

class LocalPublishService {
  const LocalPublishService();

  Future<String?> exportHtml({
    required ReaderProjection projection,
    required List<AttachmentRecord> attachments,
    AppearanceProfile appearance = AppearanceProfile.defaults,
  }) async {
    final safeName = _safeFileName(projection.title);
    final location = await getSaveLocation(suggestedName: '$safeName.html');
    if (location == null) return null;
    final html = buildHtml(
      projection: projection,
      attachments: attachments,
      appearance: appearance,
    );
    final file = XFile.fromData(
      Uint8List.fromList(utf8.encode(html)),
      mimeType: 'text/html',
      name: '$safeName.html',
    );
    await file.saveTo(location.path);
    return location.path;
  }

  Future<String?> exportMarkdownFolder({
    required ReaderProjection projection,
  }) async {
    final rootPath = await getDirectoryPath(confirmButtonText: '导出到这里');
    if (rootPath == null) return null;
    final root = Directory(
      '$rootPath${Platform.pathSeparator}${_safeFileName(projection.title)}',
    );
    await root.create(recursive: true);
    final index = StringBuffer()
      ..writeln('# ${projection.title}')
      ..writeln()
      ..writeln(projection.description)
      ..writeln()
      ..writeln('## 目录');
    for (
      var indexValue = 0;
      indexValue < projection.sections.length;
      indexValue++
    ) {
      final section = projection.sections[indexValue];
      final fileName =
          '${(indexValue + 1).toString().padLeft(2, '0')}-${_safeFileName(section.title)}.md';
      index.writeln('- [${section.title}]($fileName)');
      await File(
        '${root.path}${Platform.pathSeparator}$fileName',
      ).writeAsString(
        '# ${section.title}\n\n${section.markdown}\n',
        encoding: utf8,
      );
    }
    await File(
      '${root.path}${Platform.pathSeparator}README.md',
    ).writeAsString(index.toString(), encoding: utf8);
    return root.path;
  }

  String buildHtml({
    required ReaderProjection projection,
    required List<AttachmentRecord> attachments,
    AppearanceProfile appearance = AppearanceProfile.defaults,
  }) {
    final exportTheme = _ExportTheme.fromAppearance(appearance);
    final attachmentUris = {
      for (final attachment in attachments.where(
        (item) => item.mediaType.startsWith('image/'),
      ))
        attachment.id:
            'data:${attachment.mediaType};base64,${base64Encode(attachment.content)}',
    };
    String resolveImages(String value) {
      var result = value;
      for (final entry in attachmentUris.entries) {
        result = result.replaceAll('attachment://${entry.key}', entry.value);
      }
      return result;
    }

    final sections = projection.sections
        .map((section) {
          final body = markdown.markdownToHtml(
            resolveImages(section.markdown),
            extensionSet: markdown.ExtensionSet.gitHubWeb,
          );
          return '''
        <article id="${_html(section.id)}" class="section">
          <p class="kind">${_html(section.kind)}</p>
          <h2>${_html(section.title)}</h2>
          $body
        </article>
      ''';
        })
        .join('\n');
    final navigation = projection.sections
        .map(
          (section) =>
              '<a href="#${_html(section.id)}">${_html(section.title)}</a>',
        )
        .join('\n');
    final lensLabel = switch (projection.lens.kind) {
      ReaderLensKind.public => '公开视角',
      ReaderLensKind.omniscient => '全知视角',
      ReaderLensKind.actor => '角色视角',
    };
    return '''<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <title>${_html(projection.title)}</title>
  <style>
    :root{color-scheme:${exportTheme.colorScheme};--paper:${exportTheme.paper};--ink:${exportTheme.ink};--accent:${exportTheme.accent};--danger:${exportTheme.danger};--line:${exportTheme.line};--soft:${exportTheme.soft};--display:${exportTheme.displayFont}}
    *{box-sizing:border-box}body{margin:0;background:var(--paper);color:var(--ink);font-family:"Microsoft YaHei UI","PingFang SC",sans-serif;line-height:1.78}
    body:before{content:"";position:fixed;inset:0;pointer-events:none;opacity:${appearance.textureStrength.clamp(0, 1)};background:${exportTheme.texture}}
    .shell{position:relative;display:grid;grid-template-columns:260px minmax(0,760px);gap:48px;max-width:1120px;margin:0 auto;padding:48px 24px 96px}
    nav{position:sticky;top:24px;align-self:start;padding:18px;border:1px solid var(--line);border-radius:16px;background:var(--soft)}
    nav a{display:block;color:var(--ink);text-decoration:none;padding:8px 10px;border-radius:8px}nav a:hover{background:var(--line);color:var(--accent)}
    h1,h2,h3{font-family:var(--display);line-height:1.2}h1{font-size:42px;margin:12px 0;letter-spacing:${exportTheme.titleSpacing}}h2{font-size:28px;margin-top:0}h3{font-size:21px}
    .eyebrow,.kind{color:var(--accent);font-size:12px;font-weight:800;letter-spacing:.15em;text-transform:uppercase}.lede{font-size:18px;opacity:.72}
    header{padding:24px 0 34px;border-top:4px solid var(--accent)}
    .section{padding:28px 0;border-top:1px solid var(--line);animation:reveal .34s ease both}.section:nth-child(2n){animation-delay:.04s}
    blockquote{border-left:3px solid var(--accent);margin-left:0;padding-left:18px;opacity:.82}
    img{max-width:100%;height:auto;border-radius:${exportTheme.imageRadius};filter:${exportTheme.imageFilter}}a{color:var(--accent)}
    @keyframes reveal{from{opacity:0;transform:translateY(8px)}to{opacity:1;transform:none}}
    @media(max-width:760px){.shell{display:block;padding-top:24px}nav{position:static;margin-bottom:32px}h1{font-size:34px}}
    @media(prefers-reduced-motion:reduce){*{scroll-behavior:auto!important;animation:none!important;transition:none!important}}
    ${appearance.motionLevel == MotionLevel.off ? '*{animation:none!important;transition:none!important}' : ''}
  </style>
</head>
<body>
  <div class="shell">
    <nav><p class="eyebrow">WORLD WEAVER</p>$navigation</nav>
    <main>
      <header><p class="eyebrow">$lensLabel · 离线版本</p><h1>${_html(projection.title)}</h1><p class="lede">${_html(projection.description)}</p></header>
      $sections
    </main>
  </div>
</body>
</html>''';
  }
}

class _ExportTheme {
  const _ExportTheme({
    required this.paper,
    required this.ink,
    required this.accent,
    required this.danger,
    required this.line,
    required this.soft,
    required this.colorScheme,
    required this.displayFont,
    required this.texture,
    required this.titleSpacing,
    required this.imageRadius,
    required this.imageFilter,
  });

  factory _ExportTheme.fromAppearance(AppearanceProfile appearance) {
    return switch (appearance.themeId) {
      WorldWeaverThemeId.atlasParchment => const _ExportTheme(
        paper: '#f3eee2',
        ink: '#1c2b20',
        accent: '#315b3d',
        danger: '#9f4030',
        line: '#c9bfa8',
        soft: '#e7e0d2',
        colorScheme: 'light',
        displayFont: '"STZhongsong","Source Han Serif SC",serif',
        texture:
            'repeating-linear-gradient(0deg,transparent 0 4px,rgba(63,72,56,.025) 5px)',
        titleSpacing: '.02em',
        imageRadius: '6px',
        imageFilter: 'sepia(.12) saturate(.86)',
      ),
      WorldWeaverThemeId.midnightChronicle => const _ExportTheme(
        paper: '#07131b',
        ink: '#e6edf0',
        accent: '#4bc3c1',
        danger: '#db6458',
        line: '#26424c',
        soft: '#10242e',
        colorScheme: 'dark',
        displayFont: '"STZhongsong","Source Han Serif SC",serif',
        texture:
            'radial-gradient(circle at 80% 10%,rgba(43,111,128,.18),transparent 34%)',
        titleSpacing: '.015em',
        imageRadius: '2px',
        imageFilter: 'contrast(1.04) saturate(.82)',
      ),
      WorldWeaverThemeId.kineticEditorial => const _ExportTheme(
        paper: '#f2f0e8',
        ink: '#111313',
        accent: '#173ee8',
        danger: '#ef3b26',
        line: '#252829',
        soft: '#deddd6',
        colorScheme: 'light',
        displayFont: 'Impact,"Microsoft YaHei UI",sans-serif',
        texture: 'radial-gradient(circle,rgba(0,0,0,.08) 1px,transparent 1px)',
        titleSpacing: '-.045em',
        imageRadius: '0',
        imageFilter: 'grayscale(.35) contrast(1.14)',
      ),
      WorldWeaverThemeId.illuminatedCodex => const _ExportTheme(
        paper: '#eadbb9',
        ink: '#302315',
        accent: '#1e4771',
        danger: '#8e211b',
        line: '#a8884e',
        soft: '#dfcda4',
        colorScheme: 'light',
        displayFont: '"STKaiti","KaiTi",serif',
        texture:
            'repeating-radial-gradient(circle at 20% 10%,rgba(89,54,20,.04) 0 1px,transparent 2px 7px)',
        titleSpacing: '.04em',
        imageRadius: '0',
        imageFilter: 'sepia(.45) contrast(1.1)',
      ),
    };
  }

  final String paper;
  final String ink;
  final String accent;
  final String danger;
  final String line;
  final String soft;
  final String colorScheme;
  final String displayFont;
  final String texture;
  final String titleSpacing;
  final String imageRadius;
  final String imageFilter;
}

String _safeFileName(String value) {
  final cleaned = value
      .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1f]'), '-')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return cleaned.isEmpty ? 'world-weaver-export' : cleaned;
}

String _html(String value) => const HtmlEscape().convert(value);
