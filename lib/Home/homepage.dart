// homepage.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:pdf_app/Drawer%20Pages/bookmarkpage.dart';
import 'package:pdf_app/Drawer%20Pages/contactpage.dart';
import 'package:pdf_app/Drawer%20Pages/privacypage.dart';
import 'package:pdf_app/Holy%20Quran/data.dart';
import 'package:pdf_app/Holy%20Quran/quran.dart';
import 'package:pdf_app/Theme/theme_controller.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomepageMain extends StatefulWidget {
  const HomepageMain({super.key});

  @override
  State<HomepageMain> createState() => _HomepageMainState();
}

class _HomepageMainState extends State<HomepageMain> {
  int? _lastPage;
  String _lastSurah = '';

  @override
  void initState() {
    super.initState();
    _loadLastReading();
  }

  Future<void> _loadLastReading() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _lastPage = prefs.getInt('last_page');
      _lastSurah = prefs.getString('last_surah') ?? '';
    });
  }

  Future<void> _resumeReading(BuildContext context) async {
    if (_lastPage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No previous reading found")),
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            QuranPage(name: "Resume Reading", initialPage: _lastPage!),
      ),
    );

    _loadLastReading();
  }

  @override
  Widget build(BuildContext context) {
    final themeController = Provider.of<ThemeController>(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        drawer: Drawer(
          width: double.infinity,
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ListView(
              children: [
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    image: const DecorationImage(
                      image: AssetImage('assets/images/quran_image.jpg'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                _drawerTile(
                  context,
                  Icons.bookmark_outline,
                  'Bookmark Page',
                  () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => Bookmarkpage()),
                    );
                  },
                ),

                _drawerTile(context, Icons.group_outlined, 'Contact Us', () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => Contactpage()),
                  );
                }),

                _drawerTile(
                  context,
                  Icons.privacy_tip_outlined,
                  'Privacy Policy',
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => Privacypage()),
                    );
                  },
                ),

                _drawerTile(
                  context,
                  Icons.close,
                  'Close',
                  () => Navigator.pop(context),
                  showArrow: false,
                ),
              ],
            ),
          ),
        ),

        appBar: AppBar(
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          backgroundColor: Theme.of(context).colorScheme.primary,
          actions: [
            PopupMenuButton<int>(
              icon: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: themeController
                      .primaryColors[themeController.selectedColorIndex],
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onPrimary,
                    width: 2,
                  ),
                ),
              ),
              itemBuilder: (_) => List.generate(
                themeController.primaryColors.length,
                (i) => PopupMenuItem(
                  value: i,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: themeController.primaryColors[i],
                      ),
                      const SizedBox(width: 10),
                      Text('Color ${i + 1}'),
                    ],
                  ),
                ),
              ),
              onSelected: themeController.changePrimaryColor,
            ),

            const SizedBox(width: 8),

            Transform.scale(
              scale: 0.8,
              child: CupertinoSwitch(
                activeTrackColor: Colors.green,
                inactiveThumbColor: Theme.of(context).colorScheme.onPrimary,
                inactiveTrackColor: Colors.grey,
                value: themeController.themeMode == ThemeMode.dark,
                onChanged: themeController.toggleTheme,
              ),
            ),

            const SizedBox(width: 10),
          ],
        ),

        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            children: [
              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Irfan-ul-Quran',
                      style: TextStyle(
                        fontSize: 36,
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.onPrimary,
                        foregroundColor: Theme.of(context).colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow),
                      label: Text(
                        _lastPage == null
                            ? "Resume Reading"
                            : "Continue Reading",
                      ),
                      onPressed: () => _resumeReading(context),
                    ),
                    const SizedBox(height: 6),

                    if (_lastPage != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Text(
                          '$_lastSurah  •  Page $_lastPage',
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(
                              context,
                            ).colorScheme.onPrimary.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              TabBar(
                overlayColor: WidgetStateProperty.all(Colors.transparent),
                indicator: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: Theme.of(context).colorScheme.onPrimary,
                unselectedLabelColor: Theme.of(context).colorScheme.primary,
                labelStyle: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(text: 'Surah'),
                  Tab(text: 'Juz'),
                ],
              ),

              // ✅ Pass _loadLastReading callback to both list pages
              Expanded(
                child: TabBarView(
                  children: [
                    SurahListPage(onReturn: _loadLastReading),
                    JuzListPage(onReturn: _loadLastReading),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _drawerTile(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool showArrow = true,
  }) {
    return ListTile(
      onTap: onTap,
      iconColor: Theme.of(context).colorScheme.onPrimary,
      textColor: Theme.of(context).colorScheme.onPrimary,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, size: 32),
      title: Text(label, style: const TextStyle(fontSize: 24)),
      trailing: showArrow
          ? const Icon(Icons.arrow_forward_ios, size: 20)
          : null,
    );
  }
}

// ── Surah List ─────────────────────────────────────────────────────────────────

class SurahListPage extends StatelessWidget {
  final VoidCallback? onReturn; // ✅ added
  const SurahListPage({super.key, this.onReturn});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: surahs.length,
      itemBuilder: (context, index) {
        final surah = surahs[index];

        return GestureDetector(
          onTap: () async {
            // ✅ async
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    QuranPage(name: surah.name, initialPage: surah.page),
              ),
            );
            onReturn?.call(); // ✅ reload on return
          },
          child: Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).colorScheme.primary),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      surah.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text('${surah.verses} Verses'),
                  ],
                ),

                const Spacer(),

                Text(
                  surah.arabicName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(width: 10),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Juz List ───────────────────────────────────────────────────────────────────

class JuzListPage extends StatelessWidget {
  final VoidCallback? onReturn; // ✅ added
  const JuzListPage({super.key, this.onReturn});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: juzList.length,
      itemBuilder: (context, index) {
        final juz = juzList[index];

        return GestureDetector(
          onTap: () async {
            // ✅ async
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    QuranPage(name: juz.name, initialPage: juz.page),
              ),
            );
            onReturn?.call(); // ✅ reload on return
          },
          child: Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).colorScheme.primary),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      juz.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text('${juz.surahCount} Surahs'),
                  ],
                ),

                const Spacer(),

                Text(
                  juz.arabicName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(width: 10),
              ],
            ),
          ),
        );
      },
    );
  }
}
