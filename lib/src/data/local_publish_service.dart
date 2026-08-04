import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:markdown/markdown.dart' as markdown;

import 'app_database.dart';
import 'reader_projection.dart';

class LocalPublishService {
  const LocalPublishService();

  Future<String?> exportHtml({
    required ReaderProjection projection,
    required List<AttachmentRecord> attachments,
  }) async {
    final safeName = _safeFileName(projection.title);
    final location = await getSaveLocation(suggestedName: '$safeName.html');
    if (location == null) return null;
    final html = buildHtml(projection: projection, attachments: attachments);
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
  }) {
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
    :root{color-scheme:light dark;--paper:#fdfbf6;--ink:#182019;--pine:#24502e;--line:#d8d8d0;--soft:#f1efe8}
    *{box-sizing:border-box}body{margin:0;background:var(--paper);color:var(--ink);font-family:"Microsoft YaHei UI","PingFang SC",sans-serif;line-height:1.78}
    .shell{display:grid;grid-template-columns:260px minmax(0,760px);gap:48px;max-width:1120px;margin:0 auto;padding:48px 24px 96px}
    nav{position:sticky;top:24px;align-self:start;padding:18px;border:1px solid var(--line);border-radius:16px;background:var(--soft)}
    nav a{display:block;color:var(--ink);text-decoration:none;padding:8px 10px;border-radius:8px}nav a:hover{background:#e4e9df;color:var(--pine)}
    h1,h2,h3{font-family:"STZhongsong","Source Han Serif SC",serif;line-height:1.25}h1{font-size:42px;margin:12px 0}h2{font-size:28px;margin-top:0}h3{font-size:21px}
    .eyebrow,.kind{color:var(--pine);font-size:12px;font-weight:800;letter-spacing:.15em;text-transform:uppercase}.lede{font-size:18px;color:#5f665f}
    .section{padding:28px 0;border-top:1px solid var(--line)}blockquote{border-left:3px solid var(--pine);margin-left:0;padding-left:18px;color:#505951}
    img{max-width:100%;height:auto;border-radius:12px}a{color:var(--pine)}
    @media(max-width:760px){.shell{display:block;padding-top:24px}nav{position:static;margin-bottom:32px}h1{font-size:34px}}
    @media(prefers-color-scheme:dark){:root{--paper:#111713;--ink:#e7ebe6;--pine:#a8d5b0;--line:#3e4840;--soft:#1b231d}.lede{color:#bfc8c0}nav a:hover{background:#253128}}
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

String _safeFileName(String value) {
  final cleaned = value
      .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1f]'), '-')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return cleaned.isEmpty ? 'world-weaver-export' : cleaned;
}

String _html(String value) => const HtmlEscape().convert(value);
