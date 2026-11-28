import 'package:flutter/material.dart';
import 'package:page_flip/page_flip.dart';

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
      home: const BookReaderPage(),
    );
  }
}

class BookReaderPage extends StatefulWidget {
  const BookReaderPage({super.key});

  @override
  State<BookReaderPage> createState() => _BookReaderPageState();
}

class _BookReaderPageState extends State<BookReaderPage> {
  final _controller = GlobalKey<PageFlipWidgetState>();

  final List<String> _pages = [
    'الفصل الأول\n\nمرحباً بك في تجربة تقليب صفحات الكتاب على الجوال عبر GitHub Actions.',
    'الصفحة الثانية\n\nاسحب الصفحة بإصبعك لمشاهدة حركة التقليب وتجربة شكل الورقة.',
    'الصفحة الثالثة\n\nيمكنك إضافة صفحات أكثر أو تعديل الخط والألوان في lib/main.dart ثم عمل Commit.',
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF1E1E1E),
        body: SafeArea(
          child: PageFlipWidget(
            key: _controller,
            backgroundColor: const Color(0xFF1E1E1E),
            lastPage: _buildPageCard('النهاية\n\nانتهت الصفحات التجريبية.', _pages.length + 1),
            children: List.generate(
              _pages.length,
              (index) => _buildPageCard(_pages[index], index + 1),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPageCard(String text, int pageNumber) {
    return Container(
      margin: const EdgeInsets.all(14),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF7EA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 22,
              height: 1.75,
              color: Colors.black87,
            ),
          ),
          const Spacer(),
          Center(
            child: Text(
              '- $pageNumber -',
              style: const TextStyle(color: Colors.black54, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
