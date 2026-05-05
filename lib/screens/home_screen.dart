import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'ScanScreen/scan_screen.dart';
import 'history_screen.dart';
import 'Drawer/crop_tips_screen.dart';
import 'profile_screen.dart';
import 'Drawer/help_support_screen.dart';
import 'Drawer/privacy_policy_screen.dart';

// ▶ Get your free key at https://openweathermap.org/api
const String _owmApiKey = 'eacef823714cb11a14beeb07ea146640';

// ── Weather model ─────────────────────────────────────────────────────────────
class WeatherData {
  final double tempC;
  final String condition;
  final String cityName;
  final int humidity;
  final double windKmh;
  final int rainChance;
  final String iconCode;

  const WeatherData({
    required this.tempC,
    required this.condition,
    required this.cityName,
    required this.humidity,
    required this.windKmh,
    required this.rainChance,
    required this.iconCode,
  });
}

// ── HomeScreen ────────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ── colours ──
  static const Color primaryGreen   = Color(0xFF1E5C30);
  static const Color lightBg        = Color(0xFFF4F6F4);
  static const Color cardBorder     = Color(0xFFE4EAE4);
  static const Color pillBg         = Color(0xFFF0F7F0);
  static const Color pillBorder     = Color(0xFFD0E4D0);
  static const Color morePillBg     = Color(0xFFE0F0E4);
  static const Color morePillBorder = Color(0xFFB0D8B8);
  static const Color dividerColor   = Color(0xFFEEF2EE);

  // ── state ──
  String       _firstName      = '';
  String       _fullName       = '';
  String       _email          = '';
  String       _greeting       = '';
  WeatherData? _weather;
  bool         _weatherLoading = true;
  String?      _weatherError;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _setGreeting();
    _loadUserData();
    _loadWeather();
  }

  void _setGreeting() {
    final h = DateTime.now().hour;
    _greeting = h < 12 ? 'Good morning'
        : h < 17 ? 'Good afternoon'
        : 'Good evening';
  }

  // ── Firebase: load name + email (both used in drawer header) ──────────────
  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final fullName = doc.data()?['name'] as String? ?? user.displayName ?? 'Farmer';
      final email    = doc.data()?['email'] as String? ?? user.email ?? '';
      if (mounted) {
        setState(() {
          _fullName  = fullName;
          _firstName = fullName.trim().split(' ').first;
          _email     = email;
        });
      }
    } catch (_) {
      final u = FirebaseAuth.instance.currentUser;
      if (mounted) {
        setState(() {
          _fullName  = u?.displayName ?? 'Farmer';
          _firstName = _fullName.trim().split(' ').first;
          _email     = u?.email ?? '';
        });
      }
    }
  }

  // ── Weather ────────────────────────────────────────────────────────────────
  Future<void> _loadWeather() async {
    setState(() { _weatherLoading = true; _weatherError = null; });
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) {
        throw Exception('Location permission denied. Enable it in device settings.');
      }
      final Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );
      final currentRes = await http.get(Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather'
            '?lat=${pos.latitude}&lon=${pos.longitude}'
            '&units=metric&appid=$_owmApiKey',
      ));
      if (currentRes.statusCode != 200) {
        throw Exception('Weather API error (${currentRes.statusCode}).');
      }
      final cJson = jsonDecode(currentRes.body) as Map<String, dynamic>;

      int rainChance = 0;
      final forecastRes = await http.get(Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast'
            '?lat=${pos.latitude}&lon=${pos.longitude}'
            '&units=metric&cnt=1&appid=$_owmApiKey',
      ));
      if (forecastRes.statusCode == 200) {
        final fJson = jsonDecode(forecastRes.body) as Map<String, dynamic>;
        final pop = (fJson['list']?[0]?['pop'] as num?)?.toDouble() ?? 0.0;
        rainChance = (pop * 100).round();
      }

      final main   = cJson['main']    as Map<String, dynamic>;
      final wind   = cJson['wind']    as Map<String, dynamic>;
      final wEntry = (cJson['weather'] as List)[0] as Map<String, dynamic>;

      if (mounted) {
        setState(() {
          _weather = WeatherData(
            tempC:      (main['temp']     as num).toDouble(),
            humidity:   (main['humidity'] as num).toInt(),
            windKmh:    (wind['speed']    as num).toDouble() * 3.6,
            condition:  _capitalize(wEntry['description'] as String? ?? ''),
            cityName:   cJson['name'] as String? ?? '',
            rainChance: rainChance,
            iconCode:   wEntry['icon'] as String? ?? '01d',
          );
          _weatherLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() {
        _weatherError   = e.toString().replaceFirst('Exception: ', '');
        _weatherLoading = false;
      });
    }
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  IconData _weatherIcon(String code) {
    if (code.startsWith('01')) return Icons.wb_sunny;
    if (code.startsWith('02')) return Icons.wb_cloudy_outlined;
    if (code.startsWith('03') || code.startsWith('04')) return Icons.cloud;
    if (code.startsWith('09') || code.startsWith('10')) return Icons.grain;
    if (code.startsWith('11')) return Icons.flash_on;
    if (code.startsWith('13')) return Icons.ac_unit;
    return Icons.wb_cloudy_outlined;
  }

  Color _weatherIconColor(String code) {
    if (code.startsWith('01')) return const Color(0xFFE8A020);
    if (code.startsWith('09') || code.startsWith('10')) return const Color(0xFF2060A0);
    if (code.startsWith('11')) return const Color(0xFF8040C0);
    return const Color(0xFF607080);
  }

  // ── Navigation ────────────────────────────────────────────────────────────
  void _onScanLeaf() => Navigator.push(context,
      MaterialPageRoute(builder: (_) => const ScanScreen()));

  void _onHistory() => Navigator.push(context,
      MaterialPageRoute(builder: (_) => const HistoryScreen()));

  void _onCropTips() => Navigator.push(context,
      MaterialPageRoute(builder: (_) => const CropTipsScreen()));

  void _onProfile() => Navigator.push(context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()));

  Future<void> _onLogout() async {
    await FirebaseAuth.instance.signOut();
    // TODO: Navigator.pushReplacementNamed(context, '/login');
  }

  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: lightBg,
      drawer: _buildDrawer(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  _buildBody(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── DRAWER ────────────────────────────────────────────────────────────────
  Widget _buildDrawer() {
    return Drawer(
      // Rounded right corners only
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight:    Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        children: [

          // ── Drawer header (green) ──
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: primaryGreen,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(28),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
            child: Row(
              children: [
                // Avatar: circle with first letter
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: Colors.white.withOpacity(0.5), width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      _fullName.isNotEmpty ? _fullName[0].toUpperCase() : 'F',
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _fullName.isEmpty ? 'Farmer' : _fullName,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _email,
                        style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFADD8B8)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Menu items ──
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                children: [
                  _drawerItem(
                    icon: Icons.home_outlined,
                    iconBg: const Color(0xFFE8F5EC),
                    iconColor: primaryGreen,
                    label: 'Home',
                    onTap: () => Navigator.pop(context),
                  ),
                  _drawerDivider(),
                  _drawerItem(
                    icon: Icons.star_outline_rounded,
                    iconBg: const Color(0xFFE8F5EC),
                    iconColor: primaryGreen,
                    label: 'Crop Tips',
                    onTap: () {
                      Navigator.pop(context);
                      _onCropTips();
                    },
                  ),
                  _drawerDivider(),
                  _drawerItem(
                    icon: Icons.help_outline_rounded,
                    iconBg: const Color(0xFFFFF3E0),
                    iconColor: const Color(0xFFE09000),
                    label: 'Help & Support',
                    onTap: () {
                      Navigator.pop(context);
                       Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpSupportScreen()));
                    },
                  ),
                  _drawerDivider(),
                  _drawerItem(
                    icon: Icons.article_outlined,
                    iconBg: const Color(0xFFEDE7F6),
                    iconColor: const Color(0xFF7B5EA7),
                    label: 'Privacy Policy',
                    onTap: () {
                      Navigator.pop(context);
                       Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()));
                    },
                  ),
                ],
              ),
            ),
          ),

          // ── Logout at bottom ──
          const Divider(color: Color(0xFFEEEEEE), thickness: 0.8, height: 0),
          _drawerItem(
            icon: Icons.logout_rounded,
            iconBg: const Color(0xFFFFEBEE),
            iconColor: const Color(0xFFD32F2F),
            label: 'Logout',
            labelColor: const Color(0xFFD32F2F),
            onTap: () {
              Navigator.pop(context);
              _onLogout();
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
    Color? labelColor,
  }) =>
      InkWell(
        onTap: onTap,
        splashColor: primaryGreen.withOpacity(0.06),
        highlightColor: primaryGreen.withOpacity(0.03),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 14),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: labelColor ?? const Color(0xFF1A2E1A),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _drawerDivider() => const Divider(
      color: Color(0xFFF2F2F2),
      thickness: 0.8,
      indent: 20,
      endIndent: 20,
      height: 0);

  // ── HEADER ────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    final greetLine = _firstName.isEmpty
        ? '$_greeting…'
        : '$_greeting, $_firstName';

    return Container(
      color: primaryGreen,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 52, 18, 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: greeting text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(greetLine,
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF8EC9A0))),
                const SizedBox(height: 3),
                const Text('Krishi Bondu',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: Colors.white)),
                const SizedBox(height: 3),
                const Text('Your crop health assistant',
                    style: TextStyle(
                        fontSize: 12, color: Color(0xFF6AAD80))),
              ],
            ),
          ),
          // Right: hamburger button to open drawer
          GestureDetector(
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.menu_rounded,
                  color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  // ── BODY ──────────────────────────────────────────────────────────────────
  Widget _buildBody() {
    return Transform.translate(
      offset: const Offset(0, -10),
      child: Container(
        decoration: const BoxDecoration(
          color: lightBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Weather'),
            _buildWeatherCard(),
            _sectionTitle('Quick actions'),
            _buildQuickActions(),
            _sectionTitle('Supported crops'),
            _buildCropsCard(),
            _buildLegend(),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
    child: Text(text,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF555555),
            letterSpacing: 0.1)),
  );

  // ── WEATHER CARD ──────────────────────────────────────────────────────────
  Widget _buildWeatherCard() {
    if (_weatherLoading) {
      return _card(
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 36),
          child: Center(
              child: CircularProgressIndicator(
                  color: primaryGreen, strokeWidth: 2)),
        ),
      );
    }
    if (_weatherError != null) {
      return _card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            const Icon(Icons.cloud_off_outlined,
                color: Color(0xFF999999), size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(_weatherError!,
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFF888888))),
            ),
            TextButton(
              onPressed: _loadWeather,
              child: const Text('Retry',
                  style: TextStyle(fontSize: 12, color: primaryGreen)),
            ),
          ]),
        ),
      );
    }

    final w = _weather!;
    return _card(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${w.tempC.round()}°C',
                    style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1A2E1A),
                        height: 1)),
                const SizedBox(height: 5),
                Text(w.condition,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF777777))),
                const SizedBox(height: 2),
                Text(w.cityName,
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF999999))),
              ]),
              Column(children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBF0),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                        color: const Color(0xFFF0E8CC), width: 0.5),
                  ),
                  child: Icon(_weatherIcon(w.iconCode),
                      color: _weatherIconColor(w.iconCode), size: 26),
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: _loadWeather,
                  child: const Text('Refresh',
                      style: TextStyle(
                          fontSize: 10, color: primaryGreen)),
                ),
              ]),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 14),
          child:
          Divider(color: dividerColor, thickness: 0.5, height: 0.5),
        ),
        IntrinsicHeight(
          child: Row(children: [
            _weatherStat('${w.humidity}%', 'Humidity'),
            _weatherStat(
                '${w.windKmh.toStringAsFixed(1)} km/h', 'Wind'),
            _weatherStat('${w.rainChance}%', 'Rain'),
          ]),
        ),
      ]),
    );
  }

  Widget _weatherStat(String value, String label) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: const BoxDecoration(
        border:
        Border(left: BorderSide(color: dividerColor, width: 0.5)),
      ),
      child: Column(children: [
        Text(value,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1A2E1A))),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(
                fontSize: 10, color: Color(0xFF999999))),
      ]),
    ),
  );

  // ── QUICK ACTIONS ─────────────────────────────────────────────────────────
  Widget _buildQuickActions() => _card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 9,
        mainAxisSpacing: 9,
        childAspectRatio: 2.8,
        children: [
          _quickButton(
              label: 'Scan leaf',
              icon: Icons.camera_alt_outlined,
              isPrimary: true,
              onTap: _onScanLeaf),
          _quickButton(
              label: 'History',
              icon: Icons.access_time_outlined,
              isPrimary: false,
              onTap: _onHistory),
          _quickButton(
              label: 'Crop tips',
              icon: Icons.shield_outlined,
              isPrimary: false,
              onTap: _onCropTips),
          _quickButton(
              label: 'Profile',
              icon: Icons.person_outline,
              isPrimary: false,
              onTap: _onProfile),
        ],
      ),
    ),
  );

  Widget _quickButton({
    required String label,
    required IconData icon,
    required bool isPrimary,
    required VoidCallback onTap,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: isPrimary ? primaryGreen : const Color(0xFFF4F8F4),
            borderRadius: BorderRadius.circular(10),
            border: isPrimary
                ? null
                : Border.all(color: const Color(0xFFDDEADD), width: 0.5),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: isPrimary
                    ? Colors.white.withOpacity(0.15)
                    : const Color(0xFFDDF0DD),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon,
                  size: 15,
                  color: isPrimary ? Colors.white : primaryGreen),
            ),
            const SizedBox(width: 10),
            Text(label,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: isPrimary
                        ? Colors.white
                        : const Color(0xFF2A3A2A))),
          ]),
        ),
      );

  // ── CROPS CARD ────────────────────────────────────────────────────────────
  Widget _buildCropsCard() => _card(
    child: Column(children: [
      _cropRow(
        iconBg: const Color(0xFFFDF3E3),
        iconColor: const Color(0xFFB87333),
        child: Text('🥔', style: TextStyle(fontSize: 26)), // Potato
        name: 'Potato',
        subtitle: '2 detectable diseases',
        tag: '3 classes',
        pills: const ['Early blight', 'Late blight', 'Healthy'],
      ),
      _cropDivider(),
      _cropRow(
        iconBg: const Color(0xFFEAF3DE),
        iconColor: const Color(0xFF3B6D11),
        child: Text('🌾', style: TextStyle(fontSize: 26)),// Rice
        name: 'Rice',
        subtitle: '5 detectable diseases',
        tag: '6 classes',
        pills: const [
          'Bacterial leaf blight',
          'Brown spot',
          'Leaf blast',
          'Leaf scald',
          'Narrow brown spot',
          'Healthy',
        ],
      ),
      _cropDivider(),
      _cropRow(
        iconBg: const Color(0xFFFCEAE8),
        iconColor: const Color(0xFFC0392B),
        child: Text('🍅', style: TextStyle(fontSize: 26)), // Tomato
        name: 'Tomato',
        subtitle: '10 detectable diseases',
        tag: '11 classes',
        pills: const [
          'Mosaic virus',
          'Early blight',
          'Late blight',
          'Bacterial spot',
          'Leaf mold',
        ],
        morePills: 5,
      ),
    ]),
  );

  Widget _cropRow({
    required Color iconBg,
    required Color iconColor,
    required Widget child,
    required String name,
    required String subtitle,
    required String tag,
    required List<String> pills,
    int morePills = 0,
  }) =>
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        child: Column(children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(10)),
                  child: Center(child: child),
                ),
                const SizedBox(width: 10),
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1A2E1A))),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF888888))),
                    ]),
              ]),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                    color: const Color(0xFFEAF4EC),
                    borderRadius: BorderRadius.circular(20)),
                child: Text(tag,
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF4A7A54))),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...pills.map(_pill),
              if (morePills > 0) _morePill('+$morePills more'),
            ],
          ),
        ]),
      );

  Widget _cropDivider() => const Divider(
      color: dividerColor,
      thickness: 0.5,
      height: 0.5,
      indent: 14,
      endIndent: 14);

  Widget _pill(String l) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
    decoration: BoxDecoration(
        color: pillBg,
        border: Border.all(color: pillBorder, width: 0.5),
        borderRadius: BorderRadius.circular(20)),
    child: Text(l,
        style: const TextStyle(fontSize: 11, color: Color(0xFF4A6A4A))),
  );

  Widget _morePill(String l) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
    decoration: BoxDecoration(
        color: morePillBg,
        border: Border.all(color: morePillBorder, width: 0.5),
        borderRadius: BorderRadius.circular(20)),
    child: Text(l,
        style:
        const TextStyle(fontSize: 11, color: Color(0xFF1E5C30))),
  );

  // ── LEGEND ────────────────────────────────────────────────────────────────
  Widget _buildLegend() => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
    decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardBorder, width: 0.5)),
    child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Severity legend · based on model confidence',
              style:
              TextStyle(fontSize: 12, color: Color(0xFF888888))),
          const SizedBox(height: 10),
          const Wrap(spacing: 18, runSpacing: 8, children: [
            _LegendItem(
                color: Color(0xFFC0392B), label: 'Critical ≥ 90%'),
            _LegendItem(
                color: Color(0xFFC07820), label: 'Warning ≥ 75%'),
            _LegendItem(
                color: Color(0xFF2060A0), label: 'Monitor < 75%'),
            _LegendItem(
                color: Color(0xFF2D8A3E), label: 'Safe · healthy'),
          ]),
        ]),
  );

  // ── shared card ───────────────────────────────────────────────────────────
  Widget _card({required Widget child}) => Container(
    decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cardBorder, width: 0.5)),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

// ── Legend item ───────────────────────────────────────────────────────────────
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
          width: 8,
          height: 8,
          decoration:
          BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(label,
          style: const TextStyle(
              fontSize: 12, color: Color(0xFF555555))),
    ],
  );
}