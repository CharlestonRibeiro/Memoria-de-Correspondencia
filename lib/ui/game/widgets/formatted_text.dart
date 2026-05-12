import 'package:flutter/material.dart';

/// Renderiza texto com formatação simples:
/// **texto** → negrito
/// - item   → marcador (•)
/// \n       → quebra de linha
class FormattedText extends StatelessWidget {
  final String text;
  final TextStyle baseStyle;
  final TextAlign textAlign;

  const FormattedText(
    this.text, {
    super.key,
    this.baseStyle = const TextStyle(color: Colors.white, fontSize: 13),
    this.textAlign = TextAlign.center,
  });

  @override
  Widget build(BuildContext context) {
    final lines = text.split('\n');
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: textAlign == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: lines.map((line) => _buildLine(line)).toList(),
    );
  }

  Widget _buildLine(String line) {
    final isBullet = line.startsWith('- ');
    final raw = isBullet ? line.substring(2) : line;
    final spans = _parseInline(raw);

    final richText = RichText(
      textAlign: textAlign,
      text: TextSpan(children: spans),
    );

    if (!isBullet) return richText;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('• ', style: baseStyle),
        Flexible(child: richText),
      ],
    );
  }

  List<TextSpan> _parseInline(String text) {
    final spans = <TextSpan>[];
    final pattern = RegExp(r'\*\*(.+?)\*\*');
    int last = 0;

    for (final match in pattern.allMatches(text)) {
      if (match.start > last) {
        spans.add(TextSpan(text: text.substring(last, match.start), style: baseStyle));
      }
      spans.add(TextSpan(
        text: match.group(1),
        style: baseStyle.copyWith(fontWeight: FontWeight.bold),
      ));
      last = match.end;
    }

    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last), style: baseStyle));
    }

    return spans.isEmpty ? [TextSpan(text: text, style: baseStyle)] : spans;
  }
}
