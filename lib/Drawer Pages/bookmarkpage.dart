import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pdf_app/Holy%20Quran/quran.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Bookmarkpage extends StatefulWidget {
  const Bookmarkpage({super.key});

  @override
  State<Bookmarkpage> createState() => _BookmarkpageState();
}

class _BookmarkpageState extends State<Bookmarkpage> {
  List<BookmarkModel> bookmarks = [];

  @override
  void initState() {
    super.initState();
    loadBookmarks();
  }

  Future<void> loadBookmarks() async {
    final data = await BookmarkService.getBookmarks();
    setState(() {
      bookmarks = data.reversed.toList();
    });
  }

  // ✅ Relative time logic
  String timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} minute${diff.inMinutes == 1 ? '' : 's'} ago';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} ago';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
    }
    if (diff.inDays < 30) {
      final weeks = (diff.inDays / 7).floor();
      return '$weeks week${weeks == 1 ? '' : 's'} ago';
    }
    if (diff.inDays < 365) {
      final months = (diff.inDays / 30).floor();
      return '$months month${months == 1 ? '' : 's'} ago';
    }
    final years = (diff.inDays / 365).floor();
    return '$years year${years == 1 ? '' : 's'} ago';
  }

  // ✅ Clear all bookmarks with confirm dialog
  Future<void> _clearAllBookmarks() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Bookmarks'),
        content: const Text('Are you sure you want to delete all bookmarks?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await BookmarkService.clearAllBookmarks();
      loadBookmarks();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios),
        ),
        title: const Text('Bookmarks'),
        centerTitle: true,
        // ✅ Clear all icon in AppBar
        actions: [
          if (bookmarks.isNotEmpty)
            IconButton(
              onPressed: _clearAllBookmarks,
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Clear all bookmarks',
            ),
        ],
      ),

      body: bookmarks.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_border,
                    size: 64,
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No bookmarks yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 24),
              itemCount: bookmarks.length,
              itemBuilder: (context, index) {
                final bookmark = bookmarks[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuranPage(
                          name: bookmark.name,
                          initialPage: bookmark.page,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    margin: const EdgeInsets.only(top: 10, left: 10, right: 10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        // Left
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bookmark.name,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 13,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimary
                                        .withValues(alpha: 0.65),
                                  ),
                                  const SizedBox(width: 4),
                                  // ✅ Real relative time
                                  Text(
                                    timeAgo(bookmark.createdAt),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onPrimary
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Page badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            border: Border.all(
                              color: Theme.of(
                                context,
                              ).colorScheme.onPrimary.withValues(alpha: 0.5),
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.bookmark,
                                size: 15,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Page ${bookmark.page}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Delete icon
                        IconButton(
                          onPressed: () async {
                            await BookmarkService.deleteBookmark(bookmark.page);
                            loadBookmarks();
                          },
                          icon: Icon(
                            Icons.delete_outline,
                            color: Theme.of(
                              context,
                            ).colorScheme.onPrimary.withValues(alpha: 0.7),
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ── Model ──────────────────────────────────────────────────────────────────────

class BookmarkModel {
  final String name;
  final int page;
  final DateTime createdAt;

  BookmarkModel({
    required this.name,
    required this.page,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'page': page,
    'createdAt': createdAt.toIso8601String(),
  };

  factory BookmarkModel.fromJson(Map<String, dynamic> json) {
    return BookmarkModel(
      name: json['name'],
      page: json['page'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

// ── Service ────────────────────────────────────────────────────────────────────

class BookmarkService {
  static const String _key = "bookmarks";

  static Future<List<BookmarkModel>> getBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];
    return data.map((e) => BookmarkModel.fromJson(jsonDecode(e))).toList();
  }

  static Future<void> saveBookmark(BookmarkModel bookmark) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];
    final bookmarks = data
        .map((e) => BookmarkModel.fromJson(jsonDecode(e)))
        .toList();

    bookmarks.removeWhere((b) => b.page == bookmark.page);
    bookmarks.add(bookmark);

    await prefs.setStringList(
      _key,
      bookmarks.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  static Future<void> deleteBookmark(int page) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];
    final bookmarks = data
        .map((e) => BookmarkModel.fromJson(jsonDecode(e)))
        .toList();

    bookmarks.removeWhere((b) => b.page == page);

    await prefs.setStringList(
      _key,
      bookmarks.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  // ✅ New: clear all
  static Future<void> clearAllBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
