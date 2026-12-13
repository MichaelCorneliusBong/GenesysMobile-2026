import 'package:flutter/material.dart';

import '../utils/text_utils.dart';
import '../theme/app_theme.dart';

class HtmlContent extends StatelessWidget {
  final String? html;
  final TextStyle? style;

  const HtmlContent({super.key, required this.html, this.style});

  @override
  Widget build(BuildContext context) {
    final base = style ??
        TextStyle(
          color: context.colors.textSoft,
          fontSize: 14,
          height: 1.65,
        );
    final blocks = _parseBlocks(html ?? '');

    if (blocks.isEmpty) {
      return Text(
        'Content not available yet.',
        style: base.copyWith(fontStyle: FontStyle.italic),
      );
    }

    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final block in blocks)
            Padding(
              padding: EdgeInsets.only(
                bottom: block.headingLevel > 0 ? 8 : 12,
                top: block.headingLevel > 0 ? 6 : 0,
              ),
              child: Text.rich(
                TextSpan(
                  children: _inlineSpans(
                    context,
                    block.text,
                    _blockStyle(context, base, block.headingLevel),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  TextStyle _blockStyle(
      BuildContext context, TextStyle base, int headingLevel) {
    switch (headingLevel) {
      case 1:
        return base.copyWith(
          color: context.colors.text,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          height: 1.3,
        );
      case 2:
        return base.copyWith(
          color: context.colors.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.35,
        );
      case 3:
      case 4:
      case 5:
      case 6:
        return base.copyWith(
          color: context.colors.text,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        );
      default:
        return base;
    }
  }

  List<TextSpan> _inlineSpans(
      BuildContext context, String raw, TextStyle base) {
    final spans = <TextSpan>[];
    final stack = <TextStyle>[base];
    final regex = RegExp(
      r'<\s*(/?)(b|strong|i|em|u|a|code|mark|small)\b[^>]*>',
      caseSensitive: false,
    );
    var last = 0;

    for (final match in regex.allMatches(raw)) {
      final text = raw.substring(last, match.start);
      if (text.isNotEmpty) {
        spans.add(TextSpan(text: decodeEntities(text), style: stack.last));
      }
      last = match.end;
      final isClosing = match.group(1) == '/';
      final tag = match.group(2)!.toLowerCase();
      if (isClosing) {
        if (stack.length > 1) stack.removeLast();
      } else {
        stack.add(_styleForTag(context, tag, stack.last));
      }
    }

    final tail = raw.substring(last);
    final cleaned = decodeEntities(tail.replaceAll(RegExp(r'<[^>]+>'), ''));
    if (cleaned.isNotEmpty) {
      spans.add(TextSpan(text: cleaned, style: stack.last));
    }
    return spans;
  }

  TextStyle _styleForTag(
      BuildContext context, String tag, TextStyle current) {
    switch (tag) {
      case 'b':
      case 'strong':
        return current.copyWith(fontWeight: FontWeight.bold);
      case 'i':
      case 'em':
        return current.copyWith(fontStyle: FontStyle.italic);
      case 'u':
        return current.copyWith(decoration: TextDecoration.underline);
      case 'a':
        return current.copyWith(
          color: context.colors.accent,
          decoration: TextDecoration.underline,
        );
      case 'code':
        return current.copyWith(
          fontFamily: 'monospace',
          backgroundColor: context.colors.surfaceAlt,
          color: context.colors.gold,
        );
      case 'mark':
        return current.copyWith(color: context.colors.text);
      case 'small':
        return current.copyWith(fontSize: 12);
      default:
        return current;
    }
  }

  List<_HtmlBlock> _parseBlocks(String html) {
    if (html.trim().isEmpty) return const [];

    final blocks = <_HtmlBlock>[];
    final buffer = StringBuffer();
    var headingLevel = 0;

    void flush() {
      final text = buffer.toString().trim();
      if (text.isNotEmpty) blocks.add(_HtmlBlock(text, headingLevel));
      buffer.clear();
    }

    final blockRegex = RegExp(
      r'<\s*(/?)(p|div|h[1-6]|li|ul|ol|blockquote|br|hr|tr)\b[^>]*>',
      caseSensitive: false,
    );

    var last = 0;
    for (final match in blockRegex.allMatches(html)) {
      buffer.write(html.substring(last, match.start));
      last = match.end;

      final isClosing = match.group(1) == '/';
      final tag = match.group(2)!.toLowerCase();

      if (tag == 'br') {
        buffer.write('\n');
        continue;
      }
      if (tag == 'hr') {
        flush();
        continue;
      }
      if (tag == 'li' && !isClosing) {
        flush();
        buffer.write('• ');
        continue;
      }
      if (tag.startsWith('h')) {
        flush();
        headingLevel = isClosing ? 0 : int.tryParse(tag[1]) ?? 0;
        continue;
      }
      flush();
    }

    buffer.write(html.substring(last));
    flush();
    return blocks;
  }
}

class _HtmlBlock {
  final String text;
  final int headingLevel;

  const _HtmlBlock(this.text, this.headingLevel);
}
