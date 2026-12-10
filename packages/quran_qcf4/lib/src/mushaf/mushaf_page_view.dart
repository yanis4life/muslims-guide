import 'dart:async';

import 'package:flutter/material.dart';

import 'mushaf_models.dart';
import 'mushaf_page_repository.dart';
import 'qcf4_font_manager.dart';

class MushafPageView extends StatefulWidget {
  const MushafPageView({
    super.key,
    required this.pageNumber,
    this.showHoverStyling = true,
    this.showHoverTooltips = true,
    this.onWordHover,
    this.onWordHoverExit,
  });

  final int pageNumber;

  final bool showHoverStyling;

  final bool showHoverTooltips;

  final void Function(MushafWord word, Offset globalPosition)? onWordHover;

  final void Function(MushafWord word)? onWordHoverExit;

  @override
  State<MushafPageView> createState() => _MushafPageViewState();
}

class _MushafPageViewState extends State<MushafPageView> {
  final _repository = MushafPageRepository();

  late Future<MushafPage> _future;
  final GlobalKey _renderKey = GlobalKey();
  final ValueNotifier<_WordTooltipState?> _tooltip = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    _future = _loadPage(widget.pageNumber);
  }

  @override
  void didUpdateWidget(MushafPageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageNumber != widget.pageNumber) {
      _future = _loadPage(widget.pageNumber);
    }
  }

  @override
  void dispose() {
    _tooltip.dispose();
    super.dispose();
  }

  Future<MushafPage> _loadPage(int pageNumber) async {
    final page = await _repository.loadPage(pageNumber);

    final fontsNeeded = <String>{'QCF4_QBSML'};
    fontsNeeded.add(page.font);
    for (final line in page.lines) {
      for (final word in line.words) {
        final font = word.font;
        if (font != null && font.isNotEmpty) fontsNeeded.add(font);
      }
    }

    await Qcf4FontManager.instance.ensureFontsLoaded(fontsNeeded);
    return page;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<MushafPage>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _MushafLoading();
        }

        if (snapshot.hasError) {
          return _MushafError(error: snapshot.error);
        }

        if (!snapshot.hasData) {
          return const _MushafLoading();
        }

        final page = snapshot.data!;

        return LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  key: _renderKey,
                  child: MushafPageRenderer(
                    page: page,
                    showHoverStyling: widget.showHoverStyling,
                    onWordHover: (word, globalPos) {
                      if (widget.showHoverTooltips) {
                        final box = _renderKey.currentContext
                            ?.findRenderObject() as RenderBox?;
                        final localPos = box?.globalToLocal(globalPos);
                        if (localPos != null) {
                          _tooltip.value = _WordTooltipState(
                            word: word,
                            localPosition: localPos,
                          );
                        }
                      }
                      widget.onWordHover?.call(word, globalPos);
                    },
                    onWordHoverExit: (word) {
                      _tooltip.value = null;
                      widget.onWordHoverExit?.call(word);
                    },
                  ),
                ),

                ValueListenableBuilder<_WordTooltipState?>(
                  valueListenable: _tooltip,
                  builder: (context, state, _) {
                    if (state == null) return const SizedBox.shrink();

                    const double approxTooltipW = 240;
                    const double approxTooltipH = 42;
                    final dx = (state.localPosition.dx + 12)
                        .clamp(0.0, constraints.maxWidth - approxTooltipW);
                    final dy = (state.localPosition.dy + 12)
                        .clamp(0.0, constraints.maxHeight - approxTooltipH);

                    return Positioned(
                      left: dx,
                      top: dy,
                      child: IgnorePointer(
                        child: _WordTooltip(word: state.word),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class MushafPageRenderer extends StatelessWidget {
  const MushafPageRenderer({
    super.key,
    required this.page,
    required this.showHoverStyling,
    required this.onWordHover,
    required this.onWordHoverExit,
  });

  final MushafPage page;
  final bool showHoverStyling;
  final void Function(MushafWord word, Offset globalPosition)? onWordHover;
  final void Function(MushafWord word)? onWordHoverExit;

  static const Color _text = Color(0xFFE8DFC8);
  static const Color _gold = Color(0xFFC9A84C);
  static const Color _goldDim = Color(0xFF7A6030);
  static const Color _goldGlowBg = Color.fromRGBO(201, 168, 76, 0.15);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double em = 16.0;
        final double vwFont = constraints.maxWidth * 0.05;
        final double wordFontSize = vwFont.clamp(em, em * 1.75);
        final double headerFontSize = vwFont.clamp(em * 1.2, em * 2.0);

        return Container(
          color: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < page.lines.length; i++) ...[
                MushafLineView(
                  availableWidth: constraints.maxWidth,
                  line: page.lines[i],
                  defaultFontFamily: page.font,
                  wordFontSize: wordFontSize,
                  headerFontSize: headerFontSize,
                  textColor: _text,
                  goldColor: _gold,
                  goldDimColor: _goldDim,
                  goldGlowBg: _goldGlowBg,
                  showHoverStyling: showHoverStyling,
                  onWordHover: onWordHover,
                  onWordHoverExit: onWordHoverExit,
                ),
                if (i != page.lines.length - 1)
                  const SizedBox(height: 2),
              ],
            ],
          ),
        );
      },
    );
  }
}

class MushafLineView extends StatelessWidget {
  const MushafLineView({
    super.key,
    required this.availableWidth,
    required this.line,
    required this.defaultFontFamily,
    required this.wordFontSize,
    required this.headerFontSize,
    required this.textColor,
    required this.goldColor,
    required this.goldDimColor,
    required this.goldGlowBg,
    required this.showHoverStyling,
    required this.onWordHover,
    required this.onWordHoverExit,
  });

  final double availableWidth;
  final MushafLine line;
  final String defaultFontFamily;
  final double wordFontSize;
  final double headerFontSize;
  final Color textColor;
  final Color goldColor;
  final Color goldDimColor;
  final Color goldGlowBg;
  final bool showHoverStyling;
  final void Function(MushafWord word, Offset globalPosition)? onWordHover;
  final void Function(MushafWord word)? onWordHoverExit;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        textDirection: TextDirection.rtl,
        children: [
          for (final word in line.words)
            MushafGlyphWord(
              availableWidth: availableWidth,
              word: word,
              defaultFontFamily: defaultFontFamily,
              wordFontSize: wordFontSize,
              headerFontSize: headerFontSize,
              textColor: textColor,
              goldColor: goldColor,
              goldDimColor: goldDimColor,
              goldGlowBg: goldGlowBg,
              showHoverStyling: showHoverStyling,
              onWordHover: onWordHover,
              onWordHoverExit: onWordHoverExit,
            ),
        ],
      ),
    );
  }
}

enum MushafWordType {
  surahHeader,
  bismillah,
  end,
  other;

  bool get isBlock {
    switch (this) {
      case MushafWordType.surahHeader:
      case MushafWordType.bismillah:
        return true;
      case MushafWordType.end:
      case MushafWordType.other:
        return false;
    }
  }

  static MushafWordType of(String type) {
    switch (type) {
      case 'surah_header':
        return MushafWordType.surahHeader;
      case 'bismillah':
        return MushafWordType.bismillah;
      case 'end':
        return MushafWordType.end;
      default:
        return MushafWordType.other;
    }
  }
}

class MushafGlyphWord extends StatefulWidget {
  const MushafGlyphWord({
    super.key,
    required this.availableWidth,
    required this.word,
    required this.defaultFontFamily,
    required this.wordFontSize,
    required this.headerFontSize,
    required this.textColor,
    required this.goldColor,
    required this.goldDimColor,
    required this.goldGlowBg,
    required this.showHoverStyling,
    required this.onWordHover,
    required this.onWordHoverExit,
  });

  final double availableWidth;
  final MushafWord word;
  final String defaultFontFamily;
  final double wordFontSize;
  final double headerFontSize;
  final Color textColor;
  final Color goldColor;
  final Color goldDimColor;
  final Color goldGlowBg;
  final bool showHoverStyling;
  final void Function(MushafWord word, Offset globalPosition)? onWordHover;
  final void Function(MushafWord word)? onWordHoverExit;

  @override
  State<MushafGlyphWord> createState() => _MushafGlyphWordState();
}

class _MushafGlyphWordState extends State<MushafGlyphWord> {
  bool _hovered = false;

  void _setHovered(bool v) {
    if (_hovered == v) return;
    setState(() => _hovered = v);
  }

  @override
  Widget build(BuildContext context) {
    final wordType = MushafWordType.of(widget.word.type);

    final fontFamily = (widget.word.font?.isNotEmpty ?? false)
        ? widget.word.font!
        : widget.defaultFontFamily;
    final Color baseColor;
    switch (wordType) {
      case MushafWordType.surahHeader:
        baseColor = widget.goldColor;
        break;
      case MushafWordType.bismillah:
        baseColor = widget.goldColor;
        break;
      case MushafWordType.end:
        baseColor = widget.goldDimColor;
        break;
      case MushafWordType.other:
        baseColor = widget.textColor;
        break;
    }

    final effectiveColor = (_hovered && widget.showHoverStyling)
        ? widget.goldColor
        : baseColor;

    final double fontSize = wordType == MushafWordType.surahHeader
        ? widget.headerFontSize
        : widget.wordFontSize;

    final bool isBlock = wordType.isBlock;

    final Widget glyph = Text(
      widget.word.char,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: fontFamily,
        fontSize: fontSize,
        color: effectiveColor,
        height: 1.9,
      ),
    );

    final Widget paddedGlyph;
    if (isBlock) {
      final double verticalMargin;
      switch (wordType) {
        case MushafWordType.surahHeader:
          verticalMargin = 8.0;
          break;
        case MushafWordType.bismillah:
          verticalMargin = 6.0;
          break;
        case MushafWordType.end:
        case MushafWordType.other:
          verticalMargin = 0.0;
          break;
      }
      paddedGlyph = Padding(
        padding: EdgeInsets.symmetric(vertical: verticalMargin),
        child: SizedBox(width: widget.availableWidth, child: glyph),
      );
    } else {
      paddedGlyph = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1.0),
        child: glyph,
      );
    }

    return MouseRegion(
      opaque: false,
      cursor: SystemMouseCursors.basic,
      onEnter: (_) {
        _setHovered(true);
        if (widget.onWordHover != null) {
        }
      },
      onHover: (e) {
        if (!widget.showHoverStyling) return;
        _setHovered(true);
        widget.onWordHover?.call(widget.word, e.position);
      },
      onExit: (_) {
        _setHovered(false);
        widget.onWordHoverExit?.call(widget.word);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.zero,
        decoration: BoxDecoration(
          color: (_hovered && widget.showHoverStyling)
              ? widget.goldGlowBg
              : Colors.transparent,
          borderRadius: BorderRadius.circular(3),
        ),
        child: paddedGlyph,
      ),
    );
  }
}

class _MushafLoading extends StatelessWidget {
  const _MushafLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          SizedBox(height: 12),
          Text(
            'Loading page data…',
            style: TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _MushafError extends StatelessWidget {
  const _MushafError({required this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Could not load page data.',
        style: const TextStyle(
          color: Color(0xFFE05C5C),
          fontFamily: 'monospace',
          fontSize: 12,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _WordTooltipState {
  const _WordTooltipState({
    required this.word,
    required this.localPosition,
  });

  final MushafWord word;
  final Offset localPosition;
}

class _WordTooltip extends StatelessWidget {
  const _WordTooltip({required this.word});

  final MushafWord word;

  static const Color _bg = Color(0xFF1E2530);
  static const Color _border = Color(0xFF2A3040);
  static const Color _textDim = Color(0xFF8B7D60);
  static const Color _gold = Color(0xFFC9A84C);

  @override
  Widget build(BuildContext context) {
    final labelStyle = const TextStyle(
      fontFamily: 'monospace',
      fontSize: 11,
      color: _textDim,
      fontWeight: FontWeight.w400,
    );
    final valueStyle = const TextStyle(
      fontFamily: 'monospace',
      fontSize: 11,
      color: _gold,
      fontWeight: FontWeight.w700,
    );

    final spans = <TextSpan>[
      TextSpan(text: 'type: ', style: labelStyle),
      TextSpan(text: word.type, style: valueStyle),
    ];

    if (word.verseKey != null && word.verseKey!.isNotEmpty) {
      spans.addAll([
        TextSpan(text: ' · verse: ', style: labelStyle),
        TextSpan(text: word.verseKey!, style: valueStyle),
      ]);
    }

    if (word.text != null && word.text!.isNotEmpty) {
      spans.addAll([
        TextSpan(text: ' · ', style: labelStyle),
        TextSpan(text: word.text!, style: valueStyle),
      ]);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _bg,
        border: Border.all(color: _border, width: 1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: RichText(
        textDirection: TextDirection.ltr,
        text: TextSpan(children: spans),
      ),
    );
  }
}
