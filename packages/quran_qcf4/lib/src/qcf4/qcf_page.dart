import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../mushaf/mushaf_models.dart';
import '../mushaf/mushaf_page_repository.dart';
import '../mushaf/qcf4_font_manager.dart';

class QcfThemeData {
  const QcfThemeData({
    this.showHeader = true,
    this.showBasmala = true,
    this.verseTextColor = const Color(0xFFE8DFC8),
    this.headerColor = const Color(0xFFC9A84C),
    this.endColor = const Color(0xFF7A6030),
    this.basmalaColor = const Color(0xFFC9A84C),
    this.verseHeight = 1.9,
    this.letterSpacing = 0.0,
    this.wordSpacing = 0.0,
    this.verseBackgroundColor,
    this.basmalaBuilder,
  });

  final bool showHeader;
  final bool showBasmala;

  final Color verseTextColor;
  final Color headerColor;
  final Color basmalaColor;
  final Color endColor;

  final double verseHeight;
  final double letterSpacing;
  final double wordSpacing;

  final Color? Function(int surahNumber, int verseNumber)? verseBackgroundColor;

  final Widget Function(int surahNumber)? basmalaBuilder;
}

class Qcf4Page extends StatefulWidget {
  const Qcf4Page({
    super.key,
    required this.pageNumber,
    this.theme = const QcfThemeData(),
    this.fontSize,
    this.sp = 1.0,
    this.h = 1.0,
    this.renderByWord = false,
    this.onTap,
    this.onLongPress,
    this.onLongPressUp,
    this.onLongPressCancel,
    this.onLongPressDown,
    this.onWordTap,
    this.onWordLongPress,
    this.onWordLongPressUp,
    this.onWordLongPressCancel,
    this.onWordLongPressDown,
    this.highlightedSurah,
    this.highlightedAyah,
    this.highlightedWordNumber,
    this.highlightedWordEndNumber,
    this.wordHighlightColor,
    this.highlightedBasmalaSurah,
    this.basmalaHighlightColor,
    this.verseBackgroundColor,
    this.onEmptyAreaTap,
    this.onBasmalaTap,
    this.landscapeModeTopWidget,
    this.landscapeModeBottomWidget,
    this.showHoverStyling = true,
    this.showHoverTooltips = false,
  });

  final int pageNumber;

  final QcfThemeData theme;

  final double? fontSize;

  final double sp;

  final double h;

  final bool renderByWord;

  final void Function(int surahNumber, int verseNumber)? onTap;

  final void Function(int surahNumber, int verseNumber)? onLongPress;
  final void Function(int surahNumber, int verseNumber)? onLongPressUp;
  final void Function(int surahNumber, int verseNumber)? onLongPressCancel;
  final void Function(int surahNumber, int verseNumber, LongPressStartDetails details)? onLongPressDown;

  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordTap;

  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordLongPress;
  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordLongPressUp;
  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordLongPressCancel;
  final void Function(
    int surahNumber,
    int verseNumber,
    int wordNumber,
    LongPressStartDetails details,
  )? onWordLongPressDown;

  final int? highlightedSurah;
  final int? highlightedAyah;
  final int? highlightedWordNumber;
  final int? highlightedWordEndNumber;
  final Color? wordHighlightColor;

  final int? highlightedBasmalaSurah;
  final Color? basmalaHighlightColor;

  final Color? Function(int surahNumber, int verseNumber)? verseBackgroundColor;

  final VoidCallback? onEmptyAreaTap;

  final void Function(int surahNumber)? onBasmalaTap;

  final Widget? landscapeModeTopWidget;
  final Widget? landscapeModeBottomWidget;

  final bool showHoverStyling;
  final bool showHoverTooltips;

  @override
  State<Qcf4Page> createState() => _Qcf4PageState();
}

class _Qcf4PageState extends State<Qcf4Page> {
  final _repository = MushafPageRepository();

  late Future<MushafPage> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadPage(widget.pageNumber);
  }

  @override
  void didUpdateWidget(Qcf4Page oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageNumber != widget.pageNumber) {
      _future = _loadPage(widget.pageNumber);
    }
  }

  Future<MushafPage> _loadPage(int pageNumber) async {
    final page = await _repository.loadPage(pageNumber);

    final fontsNeeded = <String>{'QCF4_QBSML', page.font};
    for (final line in page.lines) {
      for (final word in line.words) {
        if (word.font != null && word.font!.isNotEmpty) {
          fontsNeeded.add(word.font!);
        }
      }
    }

    await Qcf4FontManager.instance.ensureFontsLoaded(fontsNeeded);
    return page;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.pageNumber < 1 || widget.pageNumber > 604) {
      return Center(child: Text('Invalid page number: ${widget.pageNumber}'));
    }

    return FutureBuilder<MushafPage>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFC9A84C)),
            ),
          );
        }
        if (snapshot.hasError || !snapshot.hasData) {
          final err = snapshot.error;
          return Center(
            child: Text(
              err == null
                  ? 'Could not load page data.'
                  : 'Could not load page data: $err',
              style: const TextStyle(
                color: Color(0xFFE8DFC8),
                fontFamily: 'monospace',
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final content = _Qcf4PageRenderer(
              page: snapshot.data!,
              renderByWord: widget.renderByWord,
              theme: widget.theme,
              fontSize: widget.fontSize,
              sp: widget.sp,
              h: widget.h,
              highlightedSurah: widget.highlightedSurah,
              highlightedAyah: widget.highlightedAyah,
              highlightedWordNumber: widget.highlightedWordNumber,
              highlightedWordEndNumber: widget.highlightedWordEndNumber,
              wordHighlightColor: widget.wordHighlightColor,
              highlightedBasmalaSurah: widget.highlightedBasmalaSurah,
              basmalaHighlightColor: widget.basmalaHighlightColor,
              verseBackgroundColor: widget.verseBackgroundColor,
              onTap: widget.onTap,
              onLongPress: widget.onLongPress,
              onLongPressUp: widget.onLongPressUp,
              onLongPressCancel: widget.onLongPressCancel,
              onLongPressDown: widget.onLongPressDown,
              onWordTap: widget.onWordTap,
              onWordLongPress: widget.onWordLongPress,
              onWordLongPressUp: widget.onWordLongPressUp,
              onWordLongPressCancel: widget.onWordLongPressCancel,
              onWordLongPressDown: widget.onWordLongPressDown,
              onBasmalaTap: widget.onBasmalaTap,
              showHoverStyling: widget.showHoverStyling,
              showHoverTooltips: widget.showHoverTooltips,
            );

            final scrollChild = Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                child: content,
              ),
            );

            return Scrollbar(
              child: GestureDetector(
                behavior: HitTestBehavior.deferToChild,
                onTap: widget.onEmptyAreaTap,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 200, top: 24),
                  child: scrollChild,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _Qcf4PageRenderer extends StatelessWidget {
  const _Qcf4PageRenderer({
    required this.page,
    required this.renderByWord,
    required this.theme,
    required this.fontSize,
    required this.sp,
    required this.h,
    required this.highlightedSurah,
    required this.highlightedAyah,
    required this.highlightedWordNumber,
    required this.highlightedWordEndNumber,
    required this.wordHighlightColor,
    required this.highlightedBasmalaSurah,
    required this.basmalaHighlightColor,
    required this.verseBackgroundColor,
    required this.onTap,
    required this.onLongPress,
    required this.onLongPressUp,
    required this.onLongPressCancel,
    required this.onLongPressDown,
    required this.onWordTap,
    required this.onWordLongPress,
    required this.onWordLongPressUp,
    required this.onWordLongPressCancel,
    required this.onWordLongPressDown,
    required this.onBasmalaTap,
    required this.showHoverStyling,
    required this.showHoverTooltips,
  });

  final MushafPage page;
  final bool renderByWord;
  final QcfThemeData theme;
  final double? fontSize;
  final double sp;
  final double h;

  final int? highlightedSurah;
  final int? highlightedAyah;
  final int? highlightedWordNumber;
  final int? highlightedWordEndNumber;
  final Color? wordHighlightColor;
  final int? highlightedBasmalaSurah;
  final Color? basmalaHighlightColor;
  final Color? Function(int surahNumber, int verseNumber)? verseBackgroundColor;

  final void Function(int surahNumber, int verseNumber)? onTap;
  final void Function(int surahNumber, int verseNumber)? onLongPress;
  final void Function(int surahNumber, int verseNumber)? onLongPressUp;
  final void Function(int surahNumber, int verseNumber)? onLongPressCancel;
  final void Function(int surahNumber, int verseNumber, LongPressStartDetails details)? onLongPressDown;

  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordTap;
  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordLongPress;
  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordLongPressUp;
  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordLongPressCancel;
  final void Function(int surahNumber, int verseNumber, int wordNumber, LongPressStartDetails details)? onWordLongPressDown;

  final void Function(int surahNumber)? onBasmalaTap;

  final bool showHoverStyling;
  final bool showHoverTooltips;

  static const Color _goldGlowBg = Color.fromRGBO(201, 168, 76, 0.15);
  static const Color _gold = Color(0xFFC9A84C);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double em = 16.0;
        final double vwFont = constraints.maxWidth * 0.05;
        final double computedWordFontSize = vwFont.clamp(em, em * 1.75);

        final double wordFontSize = (fontSize ?? computedWordFontSize) * sp;
        final double headerFontSize = vwFont.clamp(em * 1.2, em * 2.0);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < page.lines.length; i++) ...[
                _Qcf4LineView(
                  line: page.lines[i],
                  defaultFontFamily: page.font,
                  renderByWord: renderByWord,
                  theme: theme,
                  wordFontSize: wordFontSize,
                  headerFontSize: headerFontSize,
                  h: h,
                  highlightedSurah: highlightedSurah,
                  highlightedAyah: highlightedAyah,
                  highlightedWordNumber: highlightedWordNumber,
                  highlightedWordEndNumber: highlightedWordEndNumber,
                  wordHighlightColor: wordHighlightColor,
                  highlightedBasmalaSurah: highlightedBasmalaSurah,
                  basmalaHighlightColor: basmalaHighlightColor,
                  verseBackgroundColor: verseBackgroundColor,
                  onTap: onTap,
                  onLongPress: onLongPress,
                  onLongPressUp: onLongPressUp,
                  onLongPressCancel: onLongPressCancel,
                  onLongPressDown: onLongPressDown,
                  onWordTap: onWordTap,
                  onWordLongPress: onWordLongPress,
                  onWordLongPressUp: onWordLongPressUp,
                  onWordLongPressCancel: onWordLongPressCancel,
                  onWordLongPressDown: onWordLongPressDown,
                  onBasmalaTap: onBasmalaTap,
                  showHoverStyling: showHoverStyling,
                  showHoverTooltips: showHoverTooltips,
                  showHeader: theme.showHeader,
                  showBasmala: theme.showBasmala,
                ),
                if (i != page.lines.length - 1) const SizedBox(height: 2),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Qcf4LineView extends StatelessWidget {
  const _Qcf4LineView({
    required this.line,
    required this.defaultFontFamily,
    required this.renderByWord,
    required this.theme,
    required this.wordFontSize,
    required this.headerFontSize,
    required this.h,
    required this.highlightedSurah,
    required this.highlightedAyah,
    required this.highlightedWordNumber,
    required this.highlightedWordEndNumber,
    required this.wordHighlightColor,
    required this.highlightedBasmalaSurah,
    required this.basmalaHighlightColor,
    required this.verseBackgroundColor,
    required this.onTap,
    required this.onLongPress,
    required this.onLongPressUp,
    required this.onLongPressCancel,
    required this.onLongPressDown,
    required this.onWordTap,
    required this.onWordLongPress,
    required this.onWordLongPressUp,
    required this.onWordLongPressCancel,
    required this.onWordLongPressDown,
    required this.onBasmalaTap,
    required this.showHoverStyling,
    required this.showHoverTooltips,
    required this.showHeader,
    required this.showBasmala,
  });

  final MushafLine line;
  final String defaultFontFamily;
  final bool renderByWord;
  final QcfThemeData theme;
  final double wordFontSize;
  final double headerFontSize;
  final double h;

  final int? highlightedSurah;
  final int? highlightedAyah;
  final int? highlightedWordNumber;
  final int? highlightedWordEndNumber;
  final Color? wordHighlightColor;

  final int? highlightedBasmalaSurah;
  final Color? basmalaHighlightColor;

  final Color? Function(int surahNumber, int verseNumber)? verseBackgroundColor;

  final void Function(int surahNumber, int verseNumber)? onTap;
  final void Function(int surahNumber, int verseNumber)? onLongPress;
  final void Function(int surahNumber, int verseNumber)? onLongPressUp;
  final void Function(int surahNumber, int verseNumber)? onLongPressCancel;
  final void Function(int surahNumber, int verseNumber, LongPressStartDetails details)? onLongPressDown;

  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordTap;
  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordLongPress;
  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordLongPressUp;
  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordLongPressCancel;
  final void Function(int surahNumber, int verseNumber, int wordNumber, LongPressStartDetails details)? onWordLongPressDown;

  final void Function(int surahNumber)? onBasmalaTap;

  final bool showHoverStyling;
  final bool showHoverTooltips;

  final bool showHeader;
  final bool showBasmala;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (int idx = 0; idx < line.words.length; idx++)
            _Qcf4GlyphWord(
              word: line.words[idx],
              isFirstBismillahInRun: idx == 0 || line.words[idx - 1].type != 'bismillah',
              isBismillahRun: idx > 0 && line.words[idx - 1].type == 'bismillah',
              renderByWord: renderByWord,
              theme: theme,
              defaultFontFamily: defaultFontFamily,
              wordFontSize: wordFontSize,
              headerFontSize: headerFontSize,
              h: h,
              highlightedSurah: highlightedSurah,
              highlightedAyah: highlightedAyah,
              highlightedWordNumber: highlightedWordNumber,
              highlightedWordEndNumber: highlightedWordEndNumber,
              wordHighlightColor: wordHighlightColor,
              highlightedBasmalaSurah: highlightedBasmalaSurah,
              basmalaHighlightColor: basmalaHighlightColor,
              verseBackgroundColor: verseBackgroundColor,
              onTap: onTap,
              onLongPress: onLongPress,
              onLongPressUp: onLongPressUp,
              onLongPressCancel: onLongPressCancel,
              onLongPressDown: onLongPressDown,
              onWordTap: onWordTap,
              onWordLongPress: onWordLongPress,
              onWordLongPressUp: onWordLongPressUp,
              onWordLongPressCancel: onWordLongPressCancel,
              onWordLongPressDown: onWordLongPressDown,
              onBasmalaTap: onBasmalaTap,
              showHoverStyling: showHoverStyling,
              showHoverTooltips: showHoverTooltips,
              showHeader: showHeader,
              showBasmala: showBasmala,
            ),
        ],
      ),
    );
  }
}

class _Qcf4GlyphWord extends StatelessWidget {
  const _Qcf4GlyphWord({
    required this.word,
    required this.isFirstBismillahInRun,
    required this.isBismillahRun,
    required this.renderByWord,
    required this.theme,
    required this.defaultFontFamily,
    required this.wordFontSize,
    required this.headerFontSize,
    required this.h,
    required this.highlightedSurah,
    required this.highlightedAyah,
    required this.highlightedWordNumber,
    required this.highlightedWordEndNumber,
    required this.wordHighlightColor,
    required this.highlightedBasmalaSurah,
    required this.basmalaHighlightColor,
    required this.verseBackgroundColor,
    required this.onTap,
    required this.onLongPress,
    required this.onLongPressUp,
    required this.onLongPressCancel,
    required this.onLongPressDown,
    required this.onWordTap,
    required this.onWordLongPress,
    required this.onWordLongPressUp,
    required this.onWordLongPressCancel,
    required this.onWordLongPressDown,
    required this.onBasmalaTap,
    required this.showHoverStyling,
    required this.showHoverTooltips,
    required this.showHeader,
    required this.showBasmala,
  });

  final MushafWord word;
  final bool isFirstBismillahInRun;
  final bool isBismillahRun;

  final bool renderByWord;
  final QcfThemeData theme;
  final String defaultFontFamily;

  final double wordFontSize;
  final double headerFontSize;
  final double h;

  final int? highlightedSurah;
  final int? highlightedAyah;
  final int? highlightedWordNumber;
  final int? highlightedWordEndNumber;
  final Color? wordHighlightColor;

  final int? highlightedBasmalaSurah;
  final Color? basmalaHighlightColor;
  final Color? Function(int surahNumber, int verseNumber)? verseBackgroundColor;

  final void Function(int surahNumber, int verseNumber)? onTap;
  final void Function(int surahNumber, int verseNumber)? onLongPress;
  final void Function(int surahNumber, int verseNumber)? onLongPressUp;
  final void Function(int surahNumber, int verseNumber)? onLongPressCancel;
  final void Function(int surahNumber, int verseNumber, LongPressStartDetails details)? onLongPressDown;

  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordTap;
  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordLongPress;
  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordLongPressUp;
  final void Function(int surahNumber, int verseNumber, int wordNumber)? onWordLongPressCancel;
  final void Function(int surahNumber, int verseNumber, int wordNumber, LongPressStartDetails details)? onWordLongPressDown;

  final void Function(int surahNumber)? onBasmalaTap;

  final bool showHoverStyling;
  final bool showHoverTooltips;

  final bool showHeader;
  final bool showBasmala;

  static const Color _goldGlowBg = Color.fromRGBO(201, 168, 76, 0.15);
  static const Color _gold = Color(0xFFC9A84C);

  @override
  Widget build(BuildContext context) {
    if (word.type == 'surah_header' && !showHeader) return const SizedBox.shrink();
    if (word.type == 'bismillah' && !showBasmala) return const SizedBox.shrink();

    if (word.type == 'bismillah' && theme.basmalaBuilder != null) {
      if (!isFirstBismillahInRun) return const SizedBox.shrink();
      final surahNumber = word.sura;
      if (surahNumber == null) return const SizedBox.shrink();

      final isHighlighted = highlightedBasmalaSurah == surahNumber;
      final bg = isHighlighted
          ? (basmalaHighlightColor ?? Colors.grey.shade300)
          : null;

      final child = theme.basmalaBuilder!(surahNumber);
      final wrapped = bg == null ? child : Container(color: bg, child: child);

      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onBasmalaTap == null ? null : () => onBasmalaTap!(surahNumber),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: wrapped,
        ),
      );
    }

    final fontFamily = word.font?.isNotEmpty == true ? word.font! : defaultFontFamily;

    final (int? surahNumber, int? verseNumber) = _parseVerseKey(word.verseKey);

    Color? backgroundColor;

    if (word.type == 'bismillah' && highlightedBasmalaSurah != null && word.sura == highlightedBasmalaSurah) {
      backgroundColor = basmalaHighlightColor ?? Colors.grey.shade300;
    }

    if (backgroundColor == null && renderByWord && surahNumber != null && verseNumber != null) {
      if (highlightedSurah == surahNumber && highlightedAyah == verseNumber) {
        final wordNumber = word.position;
        if (wordNumber != null &&
            highlightedWordNumber != null &&
            (highlightedWordEndNumber == null
                ? wordNumber == highlightedWordNumber
                : wordNumber >= highlightedWordNumber! &&
                    wordNumber <= highlightedWordEndNumber!)) {
          backgroundColor = wordHighlightColor ?? Colors.grey.shade300;
        }
      }
    }

    if (!renderByWord && backgroundColor == null && surahNumber != null && verseNumber != null) {
      backgroundColor = theme.verseBackgroundColor?.call(surahNumber, verseNumber) ??
          verseBackgroundColor?.call(surahNumber, verseNumber);
    }

    final bool isBlock = word.type == 'surah_header' || word.type == 'bismillah';

    final Color baseTextColor = switch (word.type) {
      'surah_header' => theme.headerColor,
      'bismillah' => theme.basmalaColor,
      'end' => theme.endColor,
      _ => theme.verseTextColor,
    };

    final double fontSize =
        (word.type == 'surah_header' || word.type == 'bismillah') ? headerFontSize : wordFontSize;

    GestureRecognizer? gesture;
    final bool wordHasVerse = surahNumber != null && verseNumber != null;

    if (word.type == 'bismillah') {
      if (onBasmalaTap != null && word.sura != null) {
        gesture = TapGestureRecognizer()
          ..onTap = () => onBasmalaTap!(word.sura!);
      }
    } else if (wordHasVerse) {
      final wordNumber = word.position;

      final needWordLongPress = renderByWord && (
          onWordLongPress != null ||
          onWordLongPressDown != null ||
          onWordLongPressUp != null ||
          onWordLongPressCancel != null
      );

      final needVerseLongPressFromWord = renderByWord && (
          onLongPress != null ||
          onLongPressDown != null ||
          onLongPressUp != null ||
          onLongPressCancel != null
      );

      final needLongPress = (!renderByWord)
          ? (onLongPress != null || onLongPressDown != null || onLongPressUp != null || onLongPressCancel != null)
          : (needWordLongPress || needVerseLongPressFromWord);

      if (needLongPress) {
        gesture = LongPressGestureRecognizer();

        (gesture as LongPressGestureRecognizer)
          ..onLongPress = () {
            if (!renderByWord) {
              onLongPress?.call(surahNumber!, verseNumber!);
            } else {
              if (wordNumber != null) {
                onWordLongPress?.call(surahNumber!, verseNumber!, wordNumber);
              }
              onLongPress?.call(surahNumber!, verseNumber!);
            }
          }
          ..onLongPressStart = (details) {
            if (!renderByWord) {
              onLongPressDown?.call(surahNumber!, verseNumber!, details);
            } else {
              if (wordNumber != null) {
                onWordLongPressDown?.call(surahNumber!, verseNumber!, wordNumber, details);
              }
              onLongPressDown?.call(surahNumber!, verseNumber!, details);
            }
          }
          ..onLongPressUp = () {
            if (!renderByWord) {
              onLongPressUp?.call(surahNumber!, verseNumber!);
            } else {
              if (wordNumber != null) {
                onWordLongPressUp?.call(surahNumber!, verseNumber!, wordNumber);
              }
              onLongPressUp?.call(surahNumber!, verseNumber!);
            }
          }
          ..onLongPressEnd = (_) {
            if (!renderByWord) {
              onLongPressCancel?.call(surahNumber!, verseNumber!);
            } else {
              if (wordNumber != null) {
                onWordLongPressCancel?.call(surahNumber!, verseNumber!, wordNumber);
              }
              onLongPressCancel?.call(surahNumber!, verseNumber!);
            }
          }
          ..onLongPressCancel = () {
            if (!renderByWord) {
              onTap?.call(surahNumber!, verseNumber!);
            } else {
              if (wordNumber != null) {
                onWordTap?.call(surahNumber!, verseNumber!, wordNumber);
              }
            }
          };
      } else if (renderByWord) {
        if (wordNumber != null && onWordTap != null) {
          gesture = TapGestureRecognizer()
            ..onTap = () => onWordTap!(surahNumber!, verseNumber!, wordNumber);
        }
      } else {
        if (onTap != null) {
          gesture = TapGestureRecognizer()
            ..onTap = () => onTap!(surahNumber!, verseNumber!);
        }
      }
    }

    final textWidget = Text.rich(
      TextSpan(
        text: word.char,
        recognizer: gesture,
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: fontSize,
          letterSpacing: theme.letterSpacing,
          wordSpacing: theme.wordSpacing,
          height: theme.verseHeight * h,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
    );

    if (isBlock) {
      final double verticalPadding = word.type == 'surah_header' ? 8.0 : 6.0;
      final wrapped = backgroundColor == null
          ? textWidget
          : Container(color: backgroundColor, child: textWidget);

      return DefaultTextStyle(
        style: TextStyle(color: baseTextColor),
        child: Padding(
          padding:
              EdgeInsets.symmetric(vertical: verticalPadding, horizontal: 0),
          child: wrapped,
        ),
      );
    }

    return _HoverableGlyph(
      showHoverStyling: showHoverStyling,
      goldGlowBg: _goldGlowBg,
      baseTextColor: baseTextColor,
      hoverTextColor: _gold,
      baseBackgroundColor: backgroundColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1.0),
        child: textWidget,
      ),
    );
  }

  (int?, int?) _parseVerseKey(String? verseKey) {
    if (verseKey == null || verseKey.isEmpty) return (null, null);
    final parts = verseKey.split(':');
    if (parts.length != 2) return (null, null);
    final surah = int.tryParse(parts[0]);
    final verse = int.tryParse(parts[1]);
    return (surah, verse);
  }
}

class _HoverableGlyph extends StatefulWidget {
  const _HoverableGlyph({
    required this.showHoverStyling,
    required this.goldGlowBg,
    required this.baseTextColor,
    required this.hoverTextColor,
    required this.baseBackgroundColor,
    required this.child,
  });

  final bool showHoverStyling;
  final Color goldGlowBg;
  final Color baseTextColor;
  final Color hoverTextColor;
  final Color? baseBackgroundColor;
  final Widget child;

  @override
  State<_HoverableGlyph> createState() => _HoverableGlyphState();
}

class _HoverableGlyphState extends State<_HoverableGlyph> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bg = _hovered && widget.showHoverStyling
        ? (widget.baseBackgroundColor ?? widget.goldGlowBg)
        : widget.baseBackgroundColor;

    final color = _hovered && widget.showHoverStyling ? widget.hoverTextColor : widget.baseTextColor;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.zero,
        decoration: bg == null ? null : BoxDecoration(color: bg, borderRadius: BorderRadius.circular(3)),
        child: DefaultTextStyle(
          style: TextStyle(color: color),
          child: widget.child,
        ),
      ),
    );
  }
}
