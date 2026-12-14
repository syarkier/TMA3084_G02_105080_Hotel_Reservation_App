/// Gemini answers in Markdown (### headings, **bold**, * bullets, ---).
/// The Ask AI screen shows plain text, so this turns the symbols into
/// readable text: headings lose their #, bold loses its **, bullets become
/// "•", and divider lines are removed.
String cleanAiAnswer(String text) {
  final lines = <String>[];
  for (var line in text.split('\n')) {
    if (RegExp(r'^\s*(-{3,}|\*{3,}|_{3,})\s*$').hasMatch(line)) continue;
    line = line.replaceFirst(RegExp(r'^\s*#{1,6}\s+'), '');
    line = line.replaceFirstMapped(
      RegExp(r'^(\s*)[*-]\s+'),
      (m) => '${m[1]}• ',
    );
    line = line.replaceAllMapped(RegExp(r'\*\*(.+?)\*\*'), (m) => m[1]!);
    line = line.replaceAllMapped(RegExp(r'__(.+?)__'), (m) => m[1]!);
    lines.add(line);
  }
  return lines.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}
