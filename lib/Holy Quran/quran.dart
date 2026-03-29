import 'package:flutter/material.dart';
import 'package:pdf_app/Drawer%20Pages/bookmarkpage.dart';
import 'package:pdf_app/Holy%20Quran/data.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';

class QuranPage extends StatefulWidget {
  final String name;
  final int initialPage;

  const QuranPage({super.key, required this.name, required this.initialPage});

  @override
  State<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends State<QuranPage> {
  final int totalPages = 984;

  bool isZoomed = false;
  bool verticalDirection = false;

  late PageController pageController;
  late ScrollController scrollController;

  int currentPage = 1;
  String currentSurahName = "";

  final Map<int, TransformationController> _controllers = {};

  @override
  void initState() {
    super.initState();
    currentPage = widget.initialPage;

    pageController = PageController(initialPage: widget.initialPage - 1);
    scrollController = ScrollController();

    _updateSurahName(currentPage);
    scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    scrollController.removeListener(_onScroll);
    pageController.dispose();
    scrollController.dispose();

    for (var c in _controllers.values) {
      c.dispose();
    }

    super.dispose();
  }

  TransformationController _getController(int index) {
    return _controllers.putIfAbsent(index, () {
      final c = TransformationController();

      c.addListener(() {
        final scale = c.value.getMaxScaleOnAxis();
        final zoomed = scale > 1.01;
        if (zoomed != isZoomed) {
          setState(() => isZoomed = zoomed);
        }
      });

      return c;
    });
  }

  Future<void> _saveLastPage(int page, String surahName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_page', page);
    await prefs.setString('last_surah', surahName);
  }

  void _updateSurahName(int page) {
    for (final surah in surahs.reversed) {
      if (page >= surah.page) {
        currentSurahName = surah.name;
        break;
      }
    }
  }

  void _updateCurrentPage(int page) async {
    if (!mounted) return;

    setState(() {
      currentPage = page;
      _updateSurahName(page);
    });

    await _saveLastPage(page, currentSurahName);
  }

  void _resetZoom(int index) {
    if (_controllers.containsKey(index)) {
      _controllers[index]!.value = Matrix4.identity();
    }
  }

  // 🔹 Horizontal page change
  void _onPageChanged(int index) {
    _resetZoom(index - 1);
    _resetZoom(index + 1);
    _updateCurrentPage(index + 1);
  }

  // 🔹 Vertical scroll tracking
  void _onScroll() {
    if (!verticalDirection || !scrollController.hasClients) return;

    final screenW = MediaQuery.of(context).size.width;
    final pageH = screenW * 1.41;

    final page = (scrollController.offset / pageH).round() + 1;

    if (page != currentPage && page >= 1 && page <= totalPages) {
      _resetZoom(currentPage - 1);
      _updateCurrentPage(page);
    }
  }

  // 🔹 Switch mode
  void _switchDirection() {
    final screenW = MediaQuery.of(context).size.width;
    final pageH = screenW * 1.41;

    if (verticalDirection) {
      // vertical → horizontal
      // ✅ Purana pageController dispose karo, naya banao current page ke saath
      pageController.dispose();
      pageController = PageController(initialPage: currentPage - 1);

      setState(() {
        verticalDirection = false;
        _updateSurahName(currentPage);
      });
    } else {
      // horizontal → vertical
      if (pageController.hasClients) {
        currentPage = pageController.page!.round() + 1;
      }

      setState(() {
        verticalDirection = true;
        _updateSurahName(currentPage);
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scrollController.hasClients) {
          scrollController.jumpTo((currentPage - 1) * pageH);
        }
      });
    }
  }

  // 🔹 Horizontal View
  Widget _buildHorizontalView() {
    return PageView.builder(
      controller: pageController,
      physics: isZoomed
          ? const NeverScrollableScrollPhysics()
          : const PageScrollPhysics(),
      onPageChanged: _onPageChanged,
      itemCount: totalPages,
      itemBuilder: (context, index) {
        final controller = _getController(index);
        final n = (index + 1).toString().padLeft(3, '0');

        return InteractiveViewer(
          transformationController: controller,
          minScale: 1.0,
          maxScale: 4.0,
          panEnabled: true,
          scaleEnabled: true,
          clipBehavior: Clip.hardEdge,
          child: CachedNetworkImage(
            imageUrl:
                "https://softfingersofficial.site/output_images/page_$n.png",
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
            errorWidget: (_, __, ___) => const Center(child: Icon(Icons.error)),
          ),
        );
      },
    );
  }

  // 🔹 Vertical View
  Widget _buildVerticalView() {
    final screenW = MediaQuery.of(context).size.width;
    final pageH = screenW * 1.41;

    return ListView.builder(
      controller: scrollController,
      physics: isZoomed
          ? const NeverScrollableScrollPhysics()
          : const ClampingScrollPhysics(),
      itemCount: totalPages,
      itemExtent: pageH,
      itemBuilder: (context, index) {
        final controller = _getController(index);
        final n = (index + 1).toString().padLeft(3, '0');

        return InteractiveViewer(
          transformationController: controller,
          minScale: 1.0,
          maxScale: 4.0,
          panEnabled: true,
          scaleEnabled: true,
          child: CachedNetworkImage(
            imageUrl:
                "https://softfingersofficial.site/output_images/page_$n.png",
            fit: BoxFit.fill,
            width: double.infinity,
            height: pageH,
            errorWidget: (_, __, ___) => const Center(child: Icon(Icons.error)),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).canvasColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Holy Quran",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            Text(currentSurahName, style: const TextStyle(fontSize: 11)),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_add_outlined),
            onPressed: () async {
              await BookmarkService.saveBookmark(
                BookmarkModel(
                  name: currentSurahName,
                  page: currentPage,
                  createdAt: DateTime.now(),
                ),
              );

              if (!context.mounted) return;

              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("Bookmark saved")));
            },
          ),
          IconButton(
            icon: Icon(verticalDirection ? Icons.swap_vert : Icons.swap_horiz),
            onPressed: _switchDirection,
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: verticalDirection
            ? _buildVerticalView()
            : _buildHorizontalView(),
      ),
    );
  }
}
