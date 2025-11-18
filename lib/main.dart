import 'dart:convert';
import 'dart:io';
import 'firebase_options.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'services/location_service.dart';
import 'screens/auth/login_screen.dart';
import 'services/community_service.dart';
import 'services/auth_service.dart';
import 'services/report_service.dart';
import 'models/community_models.dart';
import 'widgets/post_card.dart';
import 'l10n/app_localizations.dart';
import 'providers/locale_provider.dart';
import 'providers/theme_provider.dart';

String? fcmToken;
final _firebaseMessaging = FirebaseMessaging.instance;
Future<String?> initNotifications() async {
  try {
    await _firebaseMessaging.requestPermission();
    // Notification
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got a message whilst in the foreground!');
      print('Message data: ${message.data}');

      if (message.notification != null) {
        print('Message also contained a notification: ${message.notification}');

        ProximityService.instance.showForegroundNotification(
          title: message.notification!.title ?? 'New Notification',
          body: message.notification!.body ?? '',
        );
      }
    });
    final token = await _firebaseMessaging.getToken();
    print('======================================');
    print('FCM Token: $token');
    print('======================================');
    return token;
  } catch (e) {
    print('Failed to initialize notifications: $e');
    return null;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // FUN Token
    fcmToken = await initNotifications();

    await ProximityService.instance.init();
    ProximityService.instance.startMonitoring();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => LocaleProvider()),
      ],
      child: const SafeZoneApp(),
    ),
  );
}

class SafeZoneApp extends StatelessWidget {
  const SafeZoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);

    return MaterialApp(
      title: 'SafeZone',
      debugShowCheckedModeBanner: false,

      // Lang
      locale: localeProvider.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,

      // Theme
      themeMode: themeProvider.themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.red,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.red,
        brightness: Brightness.dark,
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 1));
    final isLoggedIn = await AuthService.instance.tryAutoLogin();

    if (!mounted) return;

    if (isLoggedIn) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeShell()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Splash Screen
    return Scaffold(
      body: Center(
        child: Image.asset(
          'assets/images/icon.png',
          width: 150,
          height: 150,
        ),
      ),
    );
  }
}

class ReportModel {
  final String id;
  final String type;
  final String locationDesc;
  final double? lat;
  final double? lng;
  final String description;
  final String urgency; // critical, high, medium, low
  final DateTime timestamp;
  final List<String> photos;
  final String status;

  ReportModel({
    required this.id,
    required this.type,
    required this.locationDesc,
    required this.lat,
    required this.lng,
    required this.description,
    required this.urgency,
    required this.timestamp,
    required this.photos,
    required this.status,
  });
  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'].toString(),
      type: json['type'],
      locationDesc: json['location_desc'],
      // Lang value
      lat: json['lat'] != null ? double.tryParse(json['lat'].toString()) : null,
      lng: json['lng'] != null ? double.tryParse(json['lng'].toString()) : null,
      description: json['description'],
      urgency: json['urgency'],
      timestamp: DateTime.parse(json['created_at']),
      photos: List<String>.from(json['photos'] ?? []),
      status: json['status'] ?? 'new',
    );
  }
}

/* ============== Bottom row ============== */

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final _pages = [
    ReportPage(),
    MapPage(),
    CommunityPage(),
    SettingsPage(),
  ];
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.report_gmailerrorred_outlined),
            selectedIcon: Icon(Icons.report),
            label: localizations.report,
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: localizations.map,
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: localizations.community,
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: localizations.settings,
          ),
        ],
      ),
    );
  }
}

/* ============== Report Page ============== */
class ReportPage extends StatefulWidget {
  const ReportPage({super.key});
  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final _formKey = GlobalKey<FormState>();
  final _locationCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _coordCtrl = TextEditingController();

  String? _type;
  String? _selectedThreat;
  double? _lat;
  double? _lng;
  bool _sending = false;

  bool _isNearPeople = false;
  bool _isNearSchool = false;
  bool _isVisible = false;
  bool _isMultipleDevices = false;
  bool _hasSuspiciousComponents = false;

  final ImagePicker _picker = ImagePicker();
  final List<XFile> _images = [];

  final String baseUrl = 'http://192.168.1.133/safezone';

  @override
  void dispose() {
    _locationCtrl.dispose();
    _descCtrl.dispose();
    _coordCtrl.dispose();
    super.dispose();
  }

  Future<void> _getLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw 'Location services are disabled';

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw 'Location permission denied';
      }
      if (permission == LocationPermission.deniedForever) {
        throw 'Permission permanently denied. Enable from settings.';
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;

        _coordCtrl.text =
            '${_lat!.toStringAsFixed(6)}, ${_lng!.toStringAsFixed(6)}';
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to get location: $e')),
      );
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final pics = await _picker.pickMultiImage(imageQuality: 85);
      if (pics.isNotEmpty) {
        setState(() {
          for (final x in pics) {
            if (_images.length < 5) _images.add(x);
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick images: $e')),
      );
    }
  }

  Future<void> _takePhoto() async {
    try {
      if (_images.length >= 5) return;
      final x = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (x != null) setState(() => _images.add(x));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Camera error: $e')),
      );
    }
  }

  String _calculateUrgencyLevel() {
    int score = 0;
    switch (_type) {
      case 'abandoned_military_equipment':
        score += 60;
        break;
      case 'human_remains':
        score += 90;
        break;
      case 'landmine':
        score += 80;
        break;
      case 'unexploded_ordnance':
        score += 80;
        break;
      case 'damaged_infrastructure':
        score += 50;
        break;
      default:
        score += 30;
        break;
    }
    if (_isNearPeople) score += 20;
    if (_isNearSchool) score += 10;
    if (_isVisible) score += 5;
    if (_isMultipleDevices) score += 10;
    if (_hasSuspiciousComponents) score += 5;
    if (score >= 90) return 'critical';
    if (score >= 70) return 'high';
    if (score >= 40) return 'medium';
    return 'low';
  }

  Future<void> _submit(BuildContext context) async {
    final localizations = AppLocalizations.of(context)!;
    if (_selectedThreat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a threat type')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);

    try {
      final urgency = _calculateUrgencyLevel();
      final createReportUri =
          Uri.parse('${ReportService.baseUrl}/reports_create.php');
      final response = await http.post(
        createReportUri,
        body: {
          'type': _type!,
          'locationDesc': _locationCtrl.text.trim(),
          'lat': _lat?.toString() ?? '',
          'lng': _lng?.toString() ?? '',
          'description': _descCtrl.text.trim(),
          'urgency': urgency,
          'isNearPeople': _isNearPeople.toString(),
          'isNearSchool': _isNearSchool.toString(),
          'isVisible': _isVisible.toString(),
          'isMultipleDevices': _isMultipleDevices.toString(),
          'hasSuspiciousComponents': _hasSuspiciousComponents.toString(),
          'app_user_id': AuthService.instance.currentUser?.id.toString() ?? '0',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Server error: ${response.statusCode}');
      }
      final responseData = jsonDecode(response.body);
      if (responseData['ok'] != true) {
        throw Exception('Server error: ${responseData['error'] ?? 'Unknown'}');
      }

      final reportId = responseData['report_id'].toString();
      if (_images.isNotEmpty) {
        final uploadPhotosUri =
            Uri.parse('$baseUrl/api/reports_upload_photos.php');
        var request = http.MultipartRequest('POST', uploadPhotosUri)
          ..fields['report_id'] = reportId;
        for (var imageFile in _images) {
          request.files.add(http.MultipartFile.fromBytes(
              'photos[]', await imageFile.readAsBytes(),
              filename: imageFile.name));
        }
        var uploadResponse = await request.send();
        if (uploadResponse.statusCode != 200) {
          throw Exception('Photo upload failed: ${uploadResponse.statusCode}');
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizations.reportSentSuccessfully)),
      );

      setState(() {
        _locationCtrl.clear();
        _descCtrl.clear();
        _coordCtrl.clear();
        _type = null;
        _selectedThreat = null;
        _lat = null;
        _lng = null;
        _images.clear();
        _isNearPeople = false;
        _isNearSchool = false;
        _isVisible = false;
        _isMultipleDevices = false;
        _hasSuspiciousComponents = false;
        _formKey.currentState?.reset();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${localizations.submissionFailed}: $e')));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _getTranslatedThreat(BuildContext context, String threatKey) {
    final localizations = AppLocalizations.of(context)!;
    switch (threatKey) {
      case 'landmine':
        return localizations.landmine;
      case 'unexploded_ordnance':
        return localizations.unexplodedOrdnance;
      case 'human_remains':
        return localizations.humanRemains;
      case 'abandoned_military_equipment':
        return localizations.abandonedMilitaryEquipment;
      case 'damaged_infrastructure':
        return localizations.damagedInfrastructure;
      case 'other':
        return localizations.other;
      default:
        return threatKey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    const Color primaryColor = Color(0xFFC00000);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.reportDanger),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 1,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bannerTile(context,
                    icon: Icons.warning_amber_rounded,
                    title: localizations.reportDangerousArea,
                    subtitle: localizations.helpKeepCommunitySafe,
                    // backgroundColor: accentColor,
                    iconColor: primaryColor),
                const SizedBox(height: 24),

                _buildSectionTitle(context,
                    icon: Icons.category_outlined,
                    title: localizations.typeOfThreat),
                const SizedBox(height: 12),
                _buildThreatGrid(context),
                const SizedBox(height: 24),

                // Separated Location Fields
                _buildSectionTitle(context,
                    icon: Icons.location_on_outlined,
                    title: localizations.locationDescription),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _locationCtrl,
                  decoration: _customInputDecoration(
                      context: context, hintText: localizations.locationHint),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? localizations.required
                      : null,
                ),
                const SizedBox(height: 24),

                _buildSectionTitle(context,
                    icon: Icons.gps_fixed, title: localizations.gpsCoordinates),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _coordCtrl,
                  readOnly: true,
                  decoration: _customInputDecoration(
                    context: context,
                    hintText: localizations.gpsCoordinatesHint,
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                            icon: const Icon(Icons.my_location),
                            onPressed: _getLocation,
                            tooltip: localizations.goToMyLocation,
                            color: primaryColor),
                        IconButton(
                            icon: const Icon(Icons.map_outlined),
                            onPressed: () async {
                              final result = await Navigator.push<LatLng?>(
                                  context,
                                  MaterialPageRoute(
                                      builder: (ctx) =>
                                          const LocationPickerPage()));
                              if (result != null) {
                                setState(() {
                                  _lat = result.latitude;
                                  _lng = result.longitude;
                                  _coordCtrl.text =
                                      '${_lat!.toStringAsFixed(6)}, ${_lng!.toStringAsFixed(6)}';
                                });
                              }
                            },
                            tooltip: localizations.pickOnMap,
                            color: primaryColor),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                _buildSectionTitle(context,
                    icon: Icons.description_outlined,
                    title: localizations.description),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  minLines: 4,
                  maxLines: 6,
                  decoration: _customInputDecoration(
                      context: context,
                      hintText: localizations.descriptionHint),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? localizations.required
                      : null,
                ),
                const SizedBox(height: 24),

                _buildRiskFactorSwitches(context),
                const SizedBox(height: 24),

                _buildSectionTitle(context,
                    icon: Icons.photo_camera_back_outlined,
                    title: localizations.photosOptional),
                const SizedBox(height: 12),
                _buildPhotoSection(context),
                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _sending ? null : () => _submit(context),
                    icon: const Icon(Icons.upload_file),
                    label: Text(
                        _sending
                            ? localizations.submitting
                            : localizations.submitReport,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    style: FilledButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper Widgets
  Widget _buildSectionTitle(BuildContext context,
      {required IconData icon, required String title}) {
    final theme = Theme.of(context);
    title = title.replaceAll(' *', '');
    return Row(
      children: [
        Icon(icon, color: theme.colorScheme.onSurfaceVariant, size: 20),
        const SizedBox(width: 8),
        Text(title,
            style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface)),
      ],
    );
  }

  InputDecoration _customInputDecoration(
      {required BuildContext context, String? hintText, Widget? suffixIcon}) {
    final theme = Theme.of(context);

    return InputDecoration(
      hintText: hintText,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: theme.colorScheme.surface,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.colorScheme.outlineVariant)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.colorScheme.outlineVariant)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 2)),
    );
  }

  Widget _bannerTile(BuildContext context,
      {required IconData icon,
      required String title,
      required String subtitle,
      Color? backgroundColor,
      Color? iconColor}) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: backgroundColor ?? theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: theme.colorScheme.primary.withOpacity(0.3))),
      child: Row(
        children: [
          Icon(icon, color: iconColor ?? theme.colorScheme.onPrimaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onPrimaryContainer)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style:
                        TextStyle(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThreatGrid(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final List<String> threatKeys = [
      'landmine',
      'unexploded_ordnance',
      'human_remains',
      'abandoned_military_equipment',
      'damaged_infrastructure',
      'other',
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.8,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: threatKeys.map((threatKey) {
        bool isSelected = _selectedThreat == threatKey;
        return GestureDetector(
          onTap: () => setState(() {
            _selectedThreat = threatKey;
            _type = threatKey;
          }),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: isSelected
                      ? Colors.transparent
                      : theme.colorScheme.outlineVariant),
              boxShadow: [
                if (!isSelected)
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      spreadRadius: 1,
                      blurRadius: 3)
              ],
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  _getTranslatedThreat(context, threatKey),
                  style: TextStyle(
                      color: isSelected
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRiskFactorSwitches(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    Widget buildFactorChip(
        {required String label,
        required bool isSelected,
        required ValueChanged<bool> onSelected}) {
      return FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: onSelected,
        backgroundColor: theme.colorScheme.surface,
        selectedColor: theme.colorScheme.primaryContainer,
        checkmarkColor: theme.colorScheme.onPrimaryContainer,
        labelStyle: TextStyle(
            color: isSelected
                ? theme.colorScheme.onPrimaryContainer
                : theme.colorScheme.onSurface,
            fontWeight: FontWeight.w500),
        shape: StadiumBorder(
            side: BorderSide(
                color: isSelected
                    ? theme.colorScheme.primaryContainer
                    : theme.colorScheme.outlineVariant)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context,
            icon: Icons.shield_outlined,
            title: localizations.additionalRiskFactors),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10.0,
          runSpacing: 4.0,
          children: [
            buildFactorChip(
                label: localizations.nearPeople,
                isSelected: _isNearPeople,
                onSelected: (selected) =>
                    setState(() => _isNearPeople = selected)),
            buildFactorChip(
                label: localizations.nearSchool,
                isSelected: _isNearSchool,
                onSelected: (selected) =>
                    setState(() => _isNearSchool = selected)),
            buildFactorChip(
                label: localizations.deviceVisible,
                isSelected: _isVisible,
                onSelected: (selected) =>
                    setState(() => _isVisible = selected)),
            buildFactorChip(
                label: localizations.multipleDevices,
                isSelected: _isMultipleDevices,
                onSelected: (selected) =>
                    setState(() => _isMultipleDevices = selected)),
            buildFactorChip(
                label: localizations.suspiciousComponents,
                isSelected: _hasSuspiciousComponents,
                onSelected: (selected) =>
                    setState(() => _hasSuspiciousComponents = selected)),
          ],
        )
      ],
    );
  }

  Widget _buildPhotoSection(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Column(
      children: [
        GestureDetector(
          onTap: _images.length < 5 ? () => _showPhotoOptions(context) : null,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: theme.colorScheme.outlineVariant,
                    width: 2,
                    style: BorderStyle.solid)),
            child: _images.isEmpty
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_outlined,
                          size: 40, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(height: 8),
                      Text(localizations.addPhotosHint,
                          style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  )
                : Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GridView.builder(
                      itemCount: _images.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 5,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8),
                      itemBuilder: (ctx, i) {
                        final x = _images[i];
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: kIsWeb
                                    ? Image.network(x.path, fit: BoxFit.cover)
                                    : Image.file(File(x.path),
                                        fit: BoxFit.cover)),
                            Positioned(
                              right: -4,
                              top: -4,
                              child: InkWell(
                                onTap: () =>
                                    setState(() => _images.removeAt(i)),
                                child: Container(
                                  decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.7),
                                      shape: BoxShape.circle),
                                  padding: const EdgeInsets.all(2),
                                  child: const Icon(Icons.close,
                                      size: 14, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  void _showPhotoOptions(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: Text(localizations.gallery),
                  onTap: () {
                    _pickFromGallery();
                    Navigator.of(context).pop();
                  }),
              ListTile(
                  leading: const Icon(Icons.photo_camera),
                  title: Text(localizations.camera),
                  onTap: () {
                    _takePhoto();
                    Navigator.of(context).pop();
                  }),
            ],
          ),
        );
      },
    );
  }
}

/* ============== Location Picker Page ============== */
class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key});

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  LatLng _initialCenter = const LatLng(15.5007, 32.5599); // Khartoum, Sudan
  final _pickerController = MapController();

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  @override
  void dispose() {
    _pickerController.dispose();
    super.dispose();
  }

  Future<void> _initLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (serviceEnabled) {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse) {
          final pos = await Geolocator.getCurrentPosition();
          setState(() {
            _initialCenter = LatLng(pos.latitude, pos.longitude);
          });
          _pickerController.move(_initialCenter, 13);
        }
      }
    } catch (_) {}
  }

  void _onMapMoved(MapEvent mapEvent) {
    if (mapEvent is MapEventMoveEnd) {
      if (mapEvent.camera.center != _initialCenter) {
        setState(() {
          _initialCenter = mapEvent.camera.center;
        });
      }
    }
  }

  Future<void> _goToCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location services are disabled.')),
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission denied.')),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _pickerController.move(LatLng(position.latitude, position.longitude), 15);
    } catch (e) {
      if (!mounted) return;
      final localizations = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${localizations.goToMyLocation} Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.selectLocation,
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red.shade600,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _pickerController,
            options: MapOptions(
              initialCenter: _initialCenter,
              initialZoom: 13,
              onMapEvent: _onMapMoved,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: 'com.example.safezone',
              ),
            ],
          ),
          const Center(
            child: Icon(
              Icons.location_on,
              color: Colors.red,
              size: 50,
            ),
          ),
          Positioned(
            bottom: 100,
            right: 16,
            child: FloatingActionButton(
              heroTag: 'myLocationBtn',
              onPressed: _goToCurrentLocation,
              backgroundColor: Colors.red.shade600,
              tooltip: localizations.goToMyLocation,
              child: const Icon(Icons.my_location, color: Colors.white),
            ),
          ),
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: () {
                  Navigator.pop(context, _initialCenter);
                },
                child: Text(localizations.useThisLocation),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ============== Map Page ============== */
class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  // State variables
  List<ReportModel> _allReports = [];
  List<ReportModel> _displayReports = [];
  final _mapController = MapController();
  LatLng _center = const LatLng(15.5007, 32.5599);

  Future<void>? _mapInitFuture;

  @override
  void initState() {
    super.initState();

    _mapInitFuture = _init();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    try {
      final position = await _determinePosition();
      _center = LatLng(position.latitude, position.longitude);
      final reportsData = await ReportService.instance.getReports();
      if (mounted) {
        _allReports = reportsData;
        _applyFilters();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to initialize map: $e')),
        );
      }
      rethrow;
    }
  }

  Future<void> _goToCurrentLocation() async {
    try {
      final position = await _determinePosition();
      _mapController.move(LatLng(position.latitude, position.longitude), 15.0);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not get location: $e')),
        );
      }
    }
  }

  void _applyFilters() {
    setState(() {
      _displayReports = _allReports.where((report) {
        return report.status != 'cleared' && report.status != 'false_report';
      }).toList();
    });
  }

  void _showReportDetails(ReportModel report) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          minChildSize: 0.3,
          maxChildSize: 0.8,
          builder: (_, controller) {
            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFFC00000),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Stack(
                children: [
                  ListView(
                    controller: controller,
                    padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
                    children: [
                      _buildDetailRow(context, Icons.category_outlined, "Type",
                          report.type.replaceAll('_', ' ')),
                      _buildDetailRow(context, Icons.location_on_outlined,
                          "Location", report.locationDesc),
                      if (report.lat != null)
                        _buildDetailRow(context, Icons.gps_fixed, "Coordinates",
                            '${report.lat!.toStringAsFixed(4)}, ${report.lng!.toStringAsFixed(4)}'),
                      _buildDetailRow(context, Icons.description_outlined,
                          "Description", report.description),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Chip(
                            label: Text(report.urgency.toUpperCase()),
                            backgroundColor:
                                _urgencyColor(report.urgency).withOpacity(0.3),
                            labelStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                          Text(
                            _fmt(report.timestamp),
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 12),
                          ),
                        ],
                      )
                    ],
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(
      BuildContext context, IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white.withOpacity(0.8), size: 18),
              const SizedBox(width: 8),
              Text(title,
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 26.0),
            child: Text(value,
                style: const TextStyle(color: Colors.white, fontSize: 16)),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(BuildContext context, Color c, String label) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(Icons.circle, size: 12, color: c),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
      ],
    );
  }

  Color _urgencyColor(String u) {
    switch (u) {
      case 'critical':
      case 'high':
        return Colors.red.shade700;
      case 'medium':
        return Colors.orange.shade700;
      case 'low':
        return Colors.green.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  String _fmt(DateTime d) {
    return '${d.month}/${d.day}, ${d.hour}:${d.minute.toString().padLeft(2, '0')}';
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    return await Geolocator.getCurrentPosition();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red.shade600,
        title: Text(localizations.dangerMap,
            style: const TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _mapInitFuture = _init();
              });
            },
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: localizations.refresh,
          ),
        ],
      ),
      body: FutureBuilder<void>(
        future: _mapInitFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error loading map: ${snapshot.error}'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => setState(() => _mapInitFuture = _init()),
                    child: const Text('Try Again'),
                  )
                ],
              ),
            );
          }

          return Column(
            children: [
              Container(
                height: 280,
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.red.shade100, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: FlutterMap(
                    mapController: _mapController,
                    options:
                        MapOptions(initialCenter: _center, initialZoom: 13),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                        subdomains: const ['a', 'b', 'c'],
                      ),
                      MarkerLayer(
                        markers: _displayReports
                            .where((r) => r.lat != null)
                            .map((r) {
                          return Marker(
                            point: LatLng(r.lat!, r.lng!),
                            width: 40,
                            height: 40,
                            child: GestureDetector(
                              onTap: () => _showReportDetails(r),
                              child: Icon(Icons.location_on,
                                  color: _urgencyColor(r.urgency), size: 40),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _legendDot(context, Colors.red.shade700,
                        localizations.criticalHigh),
                    const SizedBox(width: 24),
                    _legendDot(
                        context, Colors.orange.shade700, localizations.medium),
                    const SizedBox(width: 24),
                    _legendDot(
                        context, Colors.green.shade600, localizations.low),
                  ],
                ),
              ),
              const Divider(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Recent Reports (${_displayReports.length})",
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _displayReports.isEmpty
                    ? Center(child: Text(localizations.noReportsYet))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _displayReports.length,
                        itemBuilder: (_, i) {
                          final r = _displayReports[i];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            color: theme.colorScheme.surfaceContainerLow,
                            child: ListTile(
                              leading: Icon(Icons.warning_amber_rounded,
                                  color: _urgencyColor(r.urgency)),
                              title: Text(r.type.replaceAll('_', ' ')),
                              subtitle: Text(r.locationDesc,
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                              trailing: Chip(
                                label: Text(r.urgency),
                                backgroundColor:
                                    _urgencyColor(r.urgency).withOpacity(0.1),
                              ),
                              onTap: () => _showReportDetails(r),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _goToCurrentLocation,
        backgroundColor: Colors.red.shade600,
        tooltip: localizations.goToMyLocation,
        child: const Icon(Icons.my_location, color: Colors.white),
      ),
    );
  }
}

/* ============== Community Page ============== */
class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  late Future<List<PostModel>> _postsFuture;

  String _category = 'warning';
  final _textCtrl = TextEditingController();
  final _locCtrl = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  void _fetchPosts() {
    setState(() {
      _postsFuture = CommunityService.instance.getPosts();
    });
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _locCtrl.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    if (_textCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write a message first')),
      );
      return;
    }
    setState(() => _sending = true);

    try {
      final currentUser = AuthService.instance.currentUser;
      if (currentUser == null) {
        throw ApiException("Please log in again to post.");
      }

      await CommunityService.instance.createPost(
        text: _textCtrl.text.trim(),
        category: _category,
        username: currentUser.username,
        location: _locCtrl.text.trim().isEmpty ? null : _locCtrl.text.trim(),
        appUserId: currentUser.id,
      );

      if (mounted) {
        _textCtrl.clear();
        _locCtrl.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Message shared successfully!')),
        );
        _fetchPosts();
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.message}')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red.shade600,
        title: Text(localizations.community,
            style: const TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _fetchPosts,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _fetchPosts(),
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            // Share message card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              color: theme.colorScheme.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.message_outlined,
                            color: Colors.red.shade700),
                        const SizedBox(width: 8),
                        Text(localizations.shareMessage,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildCategoryButton(context, 'warning',
                            Icons.warning_amber_rounded, localizations.warning),
                        _buildCategoryButton(context, 'general',
                            Icons.info_outline, localizations.general),
                        _buildCategoryButton(context, 'help',
                            Icons.help_outline, localizations.help),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                        controller: _textCtrl,
                        minLines: 2,
                        maxLines: 4,
                        decoration: _customInputDecoration(context,
                            hintText: localizations.shareHint)),
                    const SizedBox(height: 12),
                    TextField(
                        controller: _locCtrl,
                        decoration: _customInputDecoration(context,
                            hintText: localizations.locationOptional)),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _sending ? null : _share,
                        icon: const Icon(Icons.send_rounded),
                        label: Text(_sending
                            ? localizations.sharing
                            : localizations.shareMessage),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.red.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Recent posts
            FutureBuilder<List<PostModel>>(
              future: _postsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(child: Text(localizations.noMessages));
                }
                final posts = snapshot.data!;
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: posts.length,
                  itemBuilder: (_, i) =>
                      PostCard(post: posts[i], onCommentAdded: _fetchPosts),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryButton(
      BuildContext context, String category, IconData icon, String label) {
    final bool isSelected = _category == category;
    final theme = Theme.of(context);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: OutlinedButton.icon(
          onPressed: () => setState(() => _category = category),
          icon: Icon(icon, size: 18),
          label: Text(
            label,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
          ),
          style: OutlinedButton.styleFrom(
            padding:
                const EdgeInsets.symmetric(horizontal: 10.0, vertical: 12.0),
            foregroundColor: isSelected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.primary,
            backgroundColor: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.surface,
            side: BorderSide(
                color: isSelected
                    ? Colors.transparent
                    : theme.colorScheme.outlineVariant),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ),
    );
  }

  InputDecoration _customInputDecoration(BuildContext context,
      {required String hintText}) {
    final theme = Theme.of(context);
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: theme.colorScheme.surfaceContainerHighest,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
    );
  }
}

/* ============== Settings Page ============== */
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  bool _isLoading = false;

  bool _criticalAlerts = true;
  bool _communityUpdates = true;
  bool _reportStatusUpdates = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadSettings();
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final currentUser = AuthService.instance.currentUser;
    if (currentUser != null) {
      _usernameCtrl.text = currentUser.username;
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _criticalAlerts = prefs.getBool('criticalAlerts') ?? true;
      _communityUpdates = prefs.getBool('communityUpdates') ?? true;
      _reportStatusUpdates = prefs.getBool('reportStatusUpdates') ?? true;
    });
  }

  Future<void> _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final currentUser = AuthService.instance.currentUser;
    if (currentUser == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      await AuthService.instance.updateProfile(
        userId: currentUser.id,
        fullName: currentUser.fullName,
        username: _usernameCtrl.text.trim(),
        email: currentUser.email,
        phoneNumber: currentUser.phoneNumber ?? '',
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username updated successfully!')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.message}')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _logout() {
    AuthService.instance.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = AuthService.instance.currentUser;
    final theme = Theme.of(context);
    final localizations = AppLocalizations.of(context)!;
    const Color primaryColor = Color(0xFFC00000);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.settings,
            style: const TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        elevation: 1,
        automaticallyImplyLeading: false,
      ),
      body: currentUser == null
          ? const Center(child: Text("No user logged in."))
          : ListView(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
              children: [
                // User Header
                Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: primaryColor.withOpacity(0.1),
                      child: Text(
                        currentUser.fullName.isNotEmpty
                            ? currentUser.fullName[0].toUpperCase()
                            : '?',
                        style:
                            const TextStyle(fontSize: 32, color: primaryColor),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text('Welcome, ${currentUser.fullName}',
                        style: theme.textTheme.titleLarge),
                    Text(currentUser.email,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 32),

                _buildSection(
                  context: context,
                  title: localizations.profileInformation,
                  icon: Icons.person_outline,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildReadOnlyField(
                            localizations.fullName, currentUser.fullName),
                        _buildReadOnlyField(
                            localizations.email, currentUser.email),
                        _buildReadOnlyField(localizations.phoneNumber,
                            currentUser.phoneNumber ?? 'N/A'),
                        TextFormField(
                          controller: _usernameCtrl,
                          decoration: InputDecoration(
                            labelText: localizations.username,
                            border: const OutlineInputBorder(),
                            filled: true,
                            fillColor: theme.colorScheme.surface,
                          ),
                          validator: (v) =>
                              v!.trim().isEmpty ? localizations.required : null,
                        ),
                      ],
                    ),
                  ),
                ),

                _buildSection(
                  context: context,
                  title: localizations.notifications,
                  icon: Icons.notifications_outlined,
                  child: Column(
                    children: [
                      _buildSwitchTile(
                          localizations.criticalSafetyAlerts, _criticalAlerts,
                          (val) {
                        setState(() => _criticalAlerts = val);
                        _saveSetting('criticalAlerts', val);
                      }),
                      _buildSwitchTile(
                          localizations.communityUpdates, _communityUpdates,
                          (val) {
                        setState(() => _communityUpdates = val);
                        _saveSetting('communityUpdates', val);
                      }),
                      _buildSwitchTile(localizations.reportStatusUpdates,
                          _reportStatusUpdates, (val) {
                        setState(() => _reportStatusUpdates = val);
                        _saveSetting('reportStatusUpdates', val);
                      }),
                    ],
                  ),
                ),

                _buildSection(
                  context: context,
                  title: "App Settings",
                  icon: Icons.tune_outlined,
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        value: Provider.of<LocaleProvider>(context)
                            .locale
                            .languageCode,
                        items: const [
                          DropdownMenuItem(value: 'en', child: Text('English')),
                          DropdownMenuItem(value: 'ar', child: Text('العربية')),
                        ],
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            Provider.of<LocaleProvider>(context, listen: false)
                                .setLocale(Locale(newValue));
                          }
                        },
                        decoration: InputDecoration(
                          labelText: localizations.language,
                          border: InputBorder.none,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 4),
                        ),
                      ),
                      _buildSwitchTile(
                          localizations.darkMode,
                          Provider.of<ThemeProvider>(context).themeMode ==
                              ThemeMode.dark, (value) {
                        Provider.of<ThemeProvider>(context, listen: false)
                            .toggleTheme();
                      }),
                    ],
                  ),
                ),

                _buildSection(
                    context: context,
                    title: localizations.about,
                    icon: Icons.info_outline,
                    child: Column(
                      children: [
                        ListTile(
                            title: Text(localizations.appVersion),
                            trailing: const Text('1.0.0'),
                            dense: true,
                            contentPadding: EdgeInsets.zero),
                        ListTile(
                            title: Text(localizations.aboutSafeZone),
                            subtitle: const Text(
                                'Reporting tool for community safety.'),
                            dense: true,
                            contentPadding: EdgeInsets.zero),
                      ],
                    )),

                const SizedBox(height: 24),

                // Buttons
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(localizations.saveChanges),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _logout,
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      side: const BorderSide(color: primaryColor)),
                  child: Text(localizations.logout,
                      style: const TextStyle(color: primaryColor)),
                ),
              ],
            ),
    );
  }

  // Helper Widgets
  Widget _buildReadOnlyField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
      String title, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(title),
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFFC00000),
      dense: true,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildSection(
      {required BuildContext context,
      required String title,
      required IconData icon,
      required Widget child}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 12),
              Text(title,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: child,
          ),
        ],
      ),
    );
  }
}
