import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const BookCurlApp());
}

class BookCurlApp extends StatelessWidget {
  const BookCurlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const BookBackContentCurlPage(),
    );
  }
}

class BookBackContentCurlPage extends StatefulWidget {
  const BookBackContentCurlPage({super.key});

  @override
  State<BookBackContentCurlPage> createState() => _BookBackContentCurlPageState();
}

class _BookBackContentCurlPageState extends State<BookBackContentCurlPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  int _currentIndex = 0;
  bool _showControls = true;

  /// true = تقديم من الزاوية العلوية اليسرى
  /// false = رجوع من الزاوية العلوية اليمنى
  bool _isForwardCurl = true;
  bool _isDragging = false;
  double _curlProgress = 0.0;

  final List> _pages = [
    {
      'title': 'الفصل الأول: ظهر الورقة ومحتواها',
      'body':
          'اسحب من الزاوية العلوية اليسرى للانتقال إلى الصفحة التالية؛ ستنكشف الصفحة التي تحتها ويظهر الجزء الخلفي للصفحة الحالية بما فيه من محتوى مع تظليل الطية.',
    },
    {
      'title': 'الفصل الثاني: الرجوع من الأعلى اليمين',
      'body':
          'اسحب من الزاوية العلوية اليمنى للرجوع إلى الصفحة السابقة، أو اضغط في منتصف الصفحة لإظهار وإخفاء شريط التحكم العائم دون تحريك النص.',
    },
    {
      'title': 'الفصل الثالث: وضوح الطبقات',
      'body':
          'يظهر وجه الصفحة الحالية، وخلفه ظهر الورقة المنثني بمحتواه المعكوس وظله، وتحتهما الصفحة التالية أو السابقة.',
    },
    {
      'title': 'النهاية',
      'body':
          'وصلت إلى نهاية الصفحات التجريبية. اسحب من الزاوية العلوية اليمنى للرجوع للخلف.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..addListener(() {
        setState(() {
          _curlProgress = _animController.value;
        });
      });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  bool get _canGoNext => _currentIndex < _pages.length - 1;
  bool get _canGoPrev => _currentIndex > 0;

  void _onPanStart(DragStartDetails details, Size size) {
    if (_animController.isAnimating) {
      _animController.stop();
    }

    final pos = details.localPosition;
    final inTopLeft = pos.dx <= size.width * 0.45 && pos.dy <= size.height * 0.35;
    final inTopRight = pos.dx >= size.width * 0.55 && pos.dy <= size.height * 0.35;

    if (inTopLeft && _canGoNext) {
      _isForwardCurl = true;
      _isDragging = true;
      _curlProgress = 0.08;
      setState(() {});
    } else if (inTopRight && _canGoPrev) {
      _isForwardCurl = false;
      _isDragging = true;
      _curlProgress = 0.08;
      setState(() {});
    } else {
      _isDragging = false;
    }
  }

  void _onPanUpdate(DragUpdateDetails details, Size size) {
    if (!_isDragging) return;

    final delta = details.delta;
    double step = 0.0;

    if (_isForwardCurl) {
      step = (delta.dx - delta.dy * 0.35) / (size.width * 0.65);
    } else {
      step = (-delta.dx - delta.dy * 0.35) / (size.width * 0.65);
    }

    setState(() {
      _curlProgress = (_curlProgress + step).clamp(0.0, 1.0);
    });
  }

  Future<void> _onPanEnd(DragEndDetails details) async {
    if (!_isDragging) return;
    _isDragging = false;

    final shouldComplete = _curlProgress >= 0.38;
    if (shouldComplete) {
      _animController.value = _curlProgress;
      await _animController.animateTo(1.0, curve: Curves.easeOutCubic);
      setState(() {
        if (_isForwardCurl && _canGoNext) {
          _currentIndex++;
        } else if (!_isForwardCurl && _canGoPrev) {
          _currentIndex--;
        }
        _curlProgress = 0.0;
      });
      _animController.value = 0.0;
    } else {
      _animController.value = _curlProgress;
      await _animController.animateTo(0.0, curve: Curves.easeInCubic);
      setState(() {
        _curlProgress = 0.0;
      });
      _animController.value = 0.0;
    }
  }

  Future<void> _animateToPage(int targetIndex, {required bool forward}) async {
    if (targetIndex < 0 || targetIndex >= _pages.length) return;
    if (_animController.isAnimating) return;

    _isForwardCurl = forward;
    _animController.value = 0.0;
    await _animController.animateTo(1.0, curve: Curves.easeInOutCubic);
    setState(() {
      _currentIndex = targetIndex;
      _curlProgress = 0.0;
    });
    _animController.value = 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = _pages.length;
    final progress = totalPages <= 1 ? 1.0 : (_currentIndex + 1) / totalPages;

    int? underPageIndex;
    if (_curlProgress > 0.0) {
      if (_isForwardCurl && _canGoNext) {
        underPageIndex = _currentIndex + 1;
      } else if (!_isForwardCurl && _canGoPrev) {
        underPageIndex = _currentIndex - 1;
      }
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF141414),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              final currentPageWidget = _buildPageCard(
                title: _pages[_currentIndex]['title']!,
                body: _pages[_currentIndex]['body']!,
                pageNumber: _currentIndex + 1,
                totalPages: totalPages,
              );

              return Stack(
                children: [
                  if (underPageIndex != null)
                    Positioned.fill(
                      child: _buildPageCard(
                        title: _pages[underPageIndex]['title']!,
                        body: _pages[underPageIndex]['body']!,
                        pageNumber: underPageIndex + 1,
                        totalPages: totalPages,
                      ),
                    ),
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        setState(() {
                          _showControls = !_showControls;
                        });
                      },
                      onPanStart: (d) => _onPanStart(d, size),
                      onPanUpdate: (d) => _onPanUpdate(d, size),
                      onPanEnd: _onPanEnd,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: ClipPath(
                              clipper: _RemainingFrontClipper(
                                progress: _curlProgress,
                                fromTopLeft: _isForwardCurl,
                              ),
                              child: currentPageWidget,
                            ),
                          ),
                          if (_curlProgress > 0.005)
                            Positioned.fill(
                              child: ClipPath(
                                clipper: _CurledBackClipper(
                                  progress: _curlProgress,
                                  fromTopLeft: _isForwardCurl,
                                ),
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..scale(-1.0, 1.0, 1.0),
                                  child: ColorFiltered(
                                    colorFilter: ColorFilter.mode(
                                      const Color(0xFF3E2E1E).withValues(
                                        alpha: (0.22 + 0.14 * _curlProgress)
                                            .clamp(0.0, 0.4),
                                      ),
                                      BlendMode.srcATop,
                                    ),
                                    child: currentPageWidget,
                                  ),
                                ),
                              ),
                            ),
                          if (_curlProgress > 0.005)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: _FoldCreasePainter(
                                    progress: _curlProgress,
                                    fromTopLeft: _isForwardCurl,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 18,
                    left: 18,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: _canGoNext ? 0.65 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: const _CornerHintBadge(
                          icon: Icons.north_west,
                          label: 'اسحب للتالي',
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 18,
                    right: 18,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: _canGoPrev ? 0.65 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: const _CornerHintBadge(
                          icon: Icons.north_east,
                          label: 'اسحب للرجوع',
                        ),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    ignoring: !_showControls,
                    child: AnimatedOpacity(
                      opacity: _showControls ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          margin: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xD9222222),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    onPressed: _canGoPrev
                                        ? () => _animateToPage(
                                              _currentIndex - 1,
                                              forward: false,
                                            )
                                        : null,
                                    icon: const Icon(Icons.chevron_right),
                                    color: Colors.white,
                                    disabledColor: Colors.white24,
                                  ),
                                  Text(
                                    'صفحة ${_currentIndex + 1} من $totalPages',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: _canGoNext
                                        ? () => _animateToPage(
                                              _currentIndex + 1,
                                              forward: true,
                                            )
                                        : null,
                                    icon: const Icon(Icons.chevron_left),
                                    color: Colors.white,
                                    disabledColor: Colors.white24,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 4,
                                  backgroundColor: Colors.white12,
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    Color(0xFFE5B567),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPageCard({
    required String title,
    required String body,
    required int pageNumber,
    required int totalPages,
  }) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFFFFFCF5),
            Color(0xFFF7EED9),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTR
