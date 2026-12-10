class MushafPage {
  final int page;
  final String font;
  final List<MushafSurah> surahs;
  final List<MushafLine> lines;

  const MushafPage({
    required this.page,
    required this.font,
    required this.surahs,
    required this.lines,
  });

  factory MushafPage.fromJson(Map<String, dynamic> json) {
    return MushafPage(
      page: (json['page'] as num).toInt(),
      font: json['font'] as String,
      surahs: (json['surahs'] as List<dynamic>? ?? const [])
          .map((e) => MushafSurah.fromJson(e as Map<String, dynamic>))
          .toList(),
      lines: (json['lines'] as List<dynamic>? ?? const [])
          .map((e) => MushafLine.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MushafSurah {
  final int id;
  final String name;
  final String nameArabic;
  final int verseStart;
  final int verseEnd;

  const MushafSurah({
    required this.id,
    required this.name,
    required this.nameArabic,
    required this.verseStart,
    required this.verseEnd,
  });

  factory MushafSurah.fromJson(Map<String, dynamic> json) {
    return MushafSurah(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      nameArabic: json['name_arabic'] as String,
      verseStart: (json['verse_start'] as num).toInt(),
      verseEnd: (json['verse_end'] as num).toInt(),
    );
  }
}

class MushafLine {
  final int line;
  final List<MushafWord> words;

  const MushafLine({
    required this.line,
    required this.words,
  });

  factory MushafLine.fromJson(Map<String, dynamic> json) {
    return MushafLine(
      line: (json['line'] as num).toInt(),
      words: (json['words'] as List<dynamic>? ?? const [])
          .map((e) => MushafWord.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MushafWord {
  final int code;
  final String char;
  final String type;

  final String? font;

  final String? text;

  final String? verseKey;

  final int? position;

  final int? sura;

  const MushafWord({
    required this.code,
    required this.char,
    required this.type,
    required this.font,
    required this.text,
    required this.verseKey,
    required this.position,
    required this.sura,
  });

  factory MushafWord.fromJson(Map<String, dynamic> json) {
    final rawPosition = json['position'];
    final int? position =
        rawPosition == null ? null : (rawPosition as num).toInt();

    final rawCode = json['code'] as num;
    final font = json['font'] as String?;
    final text = json['text'] as String?;

    final verseKey = json['verse_key'] as String?;

    final sura = json['sura'] == null ? null : (json['sura'] as num).toInt();

    return MushafWord(
      code: rawCode.toInt(),
      char: json['char'] as String,
      type: json['type'] as String,
      font: font,
      text: text,
      verseKey: verseKey,
      position: position,
      sura: sura,
    );
  }
}
