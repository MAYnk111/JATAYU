import 'dart:async';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:jeev_pulse/models/dummy_data.dart';
import 'package:jeev_pulse/models/health_data.dart';
import 'package:jeev_pulse/models/health_models.dart';
import 'package:jeev_pulse/services/ble_interpreter.dart';
import 'package:jeev_pulse/services/firebase_service.dart';
import 'package:jeev_pulse/services/health_simulation_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher.dart';

class HealthProvider with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  // Current Page Index
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  // Health Data
  late HealthData _healthData;
  HealthData get healthData => _healthData;

  // User Profile
  late UserProfile _userProfile;
  UserProfile get userProfile => _userProfile;

  // Current Vitals
  late HealthVitals _currentVitals;
  HealthVitals get currentVitals => _currentVitals;

  // Health Status
  late HealthStatus _healthStatus;
  HealthStatus get healthStatus => _healthStatus;

  // ML Insights
  late List<MLInsight> _mlInsights;
  List<MLInsight> get mlInsights => _mlInsights;

  // Heart Rate History
  late List<VitalRecord> _heartRateHistory;
  List<VitalRecord> get heartRateHistory => _heartRateHistory;

  // Doctors
  late List<Doctor> _doctors;
  List<Doctor> get doctors => _doctors;

  // Emergency Contacts
  late List<EmergencyContact> _emergencyContacts;
  List<EmergencyContact> get emergencyContacts => _emergencyContacts;

  // Nearby Hospitals
  late List<Doctor> _nearbyHospitals;
  List<Doctor> get nearbyHospitals => _nearbyHospitals;

  // Meditation Sessions
  late List<MeditationSession> _meditationSessions;
  List<MeditationSession> get meditationSessions => _meditationSessions;

  // Health Reports
  late List<HealthReport> _healthReports;
  List<HealthReport> get healthReports => _healthReports;

  // Chart Time Range
  String _chartTimeRange = '24H';
  String get chartTimeRange => _chartTimeRange;

  // SOS State
  bool _sosActivated = false;
  bool get sosActivated => _sosActivated;

  // Alert State
  bool _showCardiacAlert = false;
  bool get showCardiacAlert => _showCardiacAlert;

  // Preferences
  bool _darkMode = true;
  bool get darkMode => _darkMode;

  bool _autoAlerts = true;
  bool get autoAlerts => _autoAlerts;

  String _language = 'English';
  String get language => _language;

  // Connected Device
  String _selectedDevice = 'smartwatch';
  String get selectedDevice => _selectedDevice;

  bool _deviceConnected = false;
  bool get deviceConnected => _deviceConnected;

  bool _deviceSyncing = false;
  bool get deviceSyncing => _deviceSyncing;

  int _deviceBattery = 82;
  int get deviceBattery => _deviceBattery;

  String _connectedDeviceName = '';
  String get connectedDeviceName => _connectedDeviceName;

  String get deviceConnectionModeLabel =>
      _isUsingSimulatedStream ? 'Simulated' : (_deviceConnected ? 'Connected Device' : 'Disconnected');

  int? _liveHeartRate;
  int? get liveHeartRate => _liveHeartRate;

  int? _liveSpo2;
  int? get liveSpo2 => _liveSpo2;

  String? _liveBloodPressure;
  String? get liveBloodPressure => _liveBloodPressure;

  String _liveStreamStatus = 'Waiting for stream...';
  String get liveStreamStatus => _liveStreamStatus;

  int? _heartRate;
  int? get heartRate => _heartRate;

  int? _spo2;
  int? get spo2 => _spo2;

  String _lastRawData = '';
  String get lastRawData => _lastRawData;

  DateTime? _lastBleDataAt;
  Timer? _bleWatchdogTimer;
  Timer? _simulatedFallbackTimer;

  bool _isUsingSimulatedStream = false;
  bool get isUsingSimulatedStream => _isUsingSimulatedStream;

  bool get hasLiveBleData => _lastBleDataAt != null || _isUsingSimulatedStream;

  String get selectedDeviceLabel {
    if (_deviceConnected && _connectedDeviceName.isNotEmpty) {
      return 'Smartwatch Connected';
    }
    return _selectedDevice == 'smartwatch' ? 'Smartwatch Connected' : 'JATAYU Band';
  }

  String get selectedDeviceImagePath {
    return _selectedDevice == 'smartwatch'
        ? 'assets/images/watch.png'
        : 'assets/images/band.png';
  }

  // Constructor - Initialize with dummy data and optional Firebase
  HealthProvider() {
    _initializeData();
    _initializeFirebase();
  }

  Future<void> _initializeFirebase() async {
    try {
      await _firebaseService.initialize();
    } catch (_) {
      // Continue with offline mode if Firebase cannot initialize
    }
  }

  Future<bool> signInWithGoogle() async {
    try {
      final credential = await _firebaseService.signInWithGoogle();
      if (credential?.user == null) {
        return false;
      }

      _userProfile = _userProfile.copyWith(
        id: credential!.user!.uid,
        email: credential.user!.email ?? _userProfile.email,
        name: credential.user!.displayName ?? _userProfile.name,
      );
      await _firebaseService.saveUserProfile(_userProfile);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> signInWithEmail(String email, String password) async {
    try {
      final credential = await _firebaseService.signInWithEmail(email, password);
      if (credential?.user == null) {
        return false;
      }
      _userProfile = _userProfile.copyWith(
        id: credential!.user!.uid,
        email: credential.user!.email ?? _userProfile.email,
        name: credential.user!.displayName ?? _userProfile.name,
      );
      await _firebaseService.saveUserProfile(_userProfile);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> signUpWithEmail(String email, String password) async {
    try {
      final credential = await _firebaseService.signUpWithEmail(email, password);
      if (credential?.user == null) {
        return false;
      }
      _userProfile = _userProfile.copyWith(
        id: credential!.user!.uid,
        email: credential.user!.email ?? _userProfile.email,
      );
      await _firebaseService.saveUserProfile(_userProfile);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> syncAuthenticatedUser(User user) async {
    _userProfile = _userProfile.copyWith(
      id: user.uid,
      email: user.email ?? _userProfile.email,
      name: user.displayName ?? _userProfile.name,
    );
    try {
      final remoteData = await _firebaseService.getUserProfileData(user.uid);
      if (remoteData != null) {
        _userProfile = _userProfile.copyWith(
          name: remoteData['name']?.toString() ?? _userProfile.name,
          email: remoteData['email']?.toString() ?? _userProfile.email,
          phone: remoteData['phone']?.toString() ?? _userProfile.phone,
          abhaId: remoteData['abhaId']?.toString() ?? _userProfile.abhaId,
          bloodGroup: remoteData['bloodGroup']?.toString() ?? _userProfile.bloodGroup,
          profileImage: remoteData['profileImage']?.toString() ?? _userProfile.profileImage,
          familyMembers: _parseFamilyMembers(remoteData['familyMembers']),
        );
      }

      await _firebaseService.saveUserProfile(_userProfile);
    } catch (_) {
      // Keep the authenticated session usable even if Firestore is unavailable.
    }
    notifyListeners();
  }

  Future<void> loadUserProfileFromFirestore() async {
    final userId = _userProfile.id;
    if (userId.isEmpty) {
      return;
    }

    try {
      final remoteData = await _firebaseService.getUserProfileData(userId);
      if (remoteData == null) {
        return;
      }

      _userProfile = _userProfile.copyWith(
        name: remoteData['name']?.toString() ?? _userProfile.name,
        email: remoteData['email']?.toString() ?? _userProfile.email,
        phone: remoteData['phone']?.toString() ?? _userProfile.phone,
        abhaId: remoteData['abhaId']?.toString() ?? _userProfile.abhaId,
        bloodGroup: remoteData['bloodGroup']?.toString() ?? _userProfile.bloodGroup,
        profileImage: remoteData['profileImage']?.toString() ?? _userProfile.profileImage,
        familyMembers: _parseFamilyMembers(remoteData['familyMembers']),
      );
      notifyListeners();
    } catch (_) {
      // Keep current cached profile when Firestore is unavailable.
    }
  }

  Future<void> updateProfileDetails({
    required String name,
    required String abhaId,
    required String bloodGroup,
  }) async {
    _userProfile = _userProfile.copyWith(
      name: name,
      abhaId: abhaId,
      bloodGroup: bloodGroup,
    );
    try {
      await _firebaseService.updateUserProfile(_userProfile);
    } catch (_) {
      // Keep local state even if Firestore write fails.
    }
    notifyListeners();
  }

  Future<void> addFamilyMemberRecord({
    required String name,
    required String phone,
    required String relationship,
  }) async {
    final member = FamilyMember(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      relationship: relationship,
      phone: phone,
      healthStatus: 'Stable',
      hasAccess: true,
    );
    _userProfile.familyMembers.add(member);
    try {
      await _firebaseService.updateUserProfile(_userProfile);
    } catch (_) {
      // Keep the new member visible locally if persistence fails.
    }
    notifyListeners();
  }

  Future<void> updateFamilyMemberRecord(FamilyMember updatedMember) async {
    final index = _userProfile.familyMembers.indexWhere((member) => member.id == updatedMember.id);
    if (index == -1) {
      return;
    }

    _userProfile.familyMembers[index] = updatedMember;
    try {
      await _firebaseService.updateUserProfile(_userProfile);
    } catch (_) {
      // Keep the local change visible even if Firestore is unavailable.
    }
    notifyListeners();
  }

  Future<void> removeFamilyMemberRecord(String id) async {
    _userProfile.familyMembers.removeWhere((member) => member.id == id);
    try {
      await _firebaseService.updateUserProfile(_userProfile);
    } catch (_) {
      // Keep the local list updated even if Firestore is blocked.
    }
    notifyListeners();
  }

  List<FamilyMember> _parseFamilyMembers(dynamic rawMembers) {
    if (rawMembers is! List) {
      return _userProfile.familyMembers;
    }

    return rawMembers
        .whereType<Map>()
        .map(
          (entry) => FamilyMember(
            id: entry['id']?.toString() ?? '',
            name: entry['name']?.toString() ?? '',
            relationship: entry['relationship']?.toString() ?? '',
            phone: entry['phone']?.toString() ?? '',
            healthStatus: entry['healthStatus']?.toString() ?? 'Stable',
            hasAccess: entry['hasAccess'] == true,
          ),
        )
        .where((member) => member.id.isNotEmpty)
        .toList();
  }

  void _initializeData() {
    _userProfile = DummyData.userProfile;
    _currentVitals = DummyData.currentVitals;
    _healthStatus = DummyData.healthStatus;
    _mlInsights = DummyData.mlInsights;
    _heartRateHistory = DummyData.heartRateHistory;
    _doctors = DummyData.doctors;
    _emergencyContacts = DummyData.emergencyContacts;
    _nearbyHospitals = DummyData.nearbyHospitals;
    _meditationSessions = DummyData.meditationSessions;
    _healthReports = DummyData.healthReports;
    _healthData = HealthData(
      heartRate: _currentVitals.heartRate.toDouble(),
      spo2: _currentVitals.spo2.toDouble(),
      steps: 0,
      timestamp: DateTime.now(),
    );
  }

  // Navigation
  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  // Chart Time Range
  void setChartTimeRange(String range) {
    _chartTimeRange = range;
    notifyListeners();
  }

  // Simulate Vitals Update
  void updateVitals() {
    final simulated = HealthSimulationService.generateFallback(_healthData);
    _applyHealthData(simulated, isSimulated: true);
  }

  void _applyHealthData(HealthData data, {bool isSimulated = false}) {
    _healthData = data;
    _heartRate = data.heartRate.round();
    _spo2 = data.spo2.round();
    _liveHeartRate = _heartRate;
    _liveSpo2 = _spo2;
    _currentVitals = HealthVitals(
      heartRate: _heartRate ?? _currentVitals.heartRate,
      spo2: _spo2 ?? _currentVitals.spo2,
      bloodPressure: _currentVitals.bloodPressure,
      stressIndex: _currentVitals.stressIndex,
      timestamp: DateTime.now(),
    );
    if (isSimulated) {
      _liveStreamStatus = 'Connected - Data Sync Limited';
    }
    _pushVitals();
    notifyListeners();
  }

  // SOS System
  Future<void> triggerSOS(BuildContext context) async {
    _sosActivated = true;
    notifyListeners();

    Position? location;
    try {
      location = await _getCurrentLocation();
    } catch (_) {
      location = null;
    }

    if (location == null) {
      _sosActivated = false;
      notifyListeners();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to get location. Check permissions and GPS.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final mapLink = 'https://www.google.com/maps?q=${location.latitude},${location.longitude}';
    final message = 'Emergency! My location: $mapLink';

    try {
      final recipients = _emergencyContacts
          .map((contact) => contact.phone.replaceAll(RegExp(r'\s+'), ''))
          .where((phone) => phone.isNotEmpty)
          .toList();

      if (recipients.isEmpty) {
        throw StateError('No emergency contacts available.');
      }

      final smsUri = Uri.parse(
        'sms:${recipients.join(',')}?body=${Uri.encodeComponent(message)}',
      );

      if (await canLaunchUrl(smsUri)) {
        await launchUrl(smsUri, mode: LaunchMode.externalApplication);
      } else {
        throw StateError('SMS app could not be opened.');
      }
    } catch (_) {
      _sosActivated = false;
      notifyListeners();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open SMS app for emergency contacts.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final payload = {
      'timestamp': DateTime.now().toIso8601String(),
      'user': _userProfile.name,
      'heartRate': _heartRate,
      'spo2': _spo2,
      'deviceStatus': _deviceConnected ? 'connected' : 'disconnected',
      'location': {'latitude': location.latitude, 'longitude': location.longitude},
      'emergencyContacts': _emergencyContacts
          .map((contact) => {
                'name': contact.name,
                'phone': contact.phone,
                'type': contact.type,
                'location': contact.location,
              })
          .toList(),
    };

    if (_firebaseService.isInitialized) {
      try {
        await _firebaseService.sendSosEvent(_userProfile.id, payload);
      } catch (_) {
        // Ignore failures while storing offline backlog
      }
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Emergency alert sent'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void deactivateSOS() {
    _sosActivated = false;
    notifyListeners();
  }

  // Cardiac Alert
  void triggerCardiacAlert() {
    _showCardiacAlert = true;
    notifyListeners();
  }

  void dismissCardiacAlert() {
    _showCardiacAlert = false;
    notifyListeners();
  }

  // Update Family Member
  void updateFamilyMember(String id, FamilyMember updatedMember) {
    final index =
        _userProfile.familyMembers.indexWhere((member) => member.id == id);
    if (index != -1) {
      _userProfile.familyMembers[index] = updatedMember;
      notifyListeners();
    }
  }

  // Add Family Member
  void addFamilyMember(FamilyMember member) {
    _userProfile.familyMembers.add(member);
    notifyListeners();
  }

  // Remove Family Member
  void removeFamilyMember(String id) {
    _userProfile.familyMembers.removeWhere((member) => member.id == id);
    notifyListeners();
  }

  // Preferences
  void toggleDarkMode() {
    _darkMode = !_darkMode;
    notifyListeners();
  }

  void toggleAutoAlerts() {
    _autoAlerts = !_autoAlerts;
    notifyListeners();
  }

  void setLanguage(String lang) {
    _language = lang;
    notifyListeners();
  }

  void setSelectedDevice(String device) {
    _selectedDevice = device;
    notifyListeners();
  }

  void setBluetoothConnection({
    required bool connected,
    String? deviceName,
    bool? syncing,
  }) {
    _deviceConnected = connected;
    if (deviceName != null) {
      _connectedDeviceName = deviceName;
    }
    if (syncing != null) {
      _deviceSyncing = syncing;
    }
    if (connected) {
      _lastBleDataAt = DateTime.now();
      _liveStreamStatus = 'Waiting for stream...';
      _startBleWatchdog();
    } else {
      _stopBleWatchdog();
      _stopSimulatedFallback();
      _heartRate = null;
      _spo2 = null;
      _lastRawData = '';
      _liveStreamStatus = 'Waiting for stream...';
    }
    notifyListeners();
  }

  void setLiveHeartRate(int? heartRate) {
    _liveHeartRate = heartRate;
    notifyListeners();
  }

  void onDataReceived(List<int> value) {
    _lastBleDataAt = DateTime.now();
    if (_isUsingSimulatedStream) {
      _stopSimulatedFallback();
    }

    _lastRawData = value.toString();
    final interpreted = BleInterpreter.interpret(value, _healthData);
    _applyHealthData(interpreted);
    _liveStreamStatus = 'Live Data Stream Active';
  }

  void _startBleWatchdog() {
    _bleWatchdogTimer?.cancel();
    _bleWatchdogTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_deviceConnected || _isUsingSimulatedStream) {
        return;
      }
      final lastPacketTime = _lastBleDataAt;
      if (lastPacketTime == null) {
        return;
      }
      final isStale = DateTime.now().difference(lastPacketTime) >= const Duration(seconds: 5);
      if (isStale) {
        _activateSimulatedFallback();
      }
    });
  }

  void _activateSimulatedFallback() {
    if (_isUsingSimulatedStream) {
      return;
    }

    _isUsingSimulatedStream = true;
    _liveStreamStatus = 'Connected - Data Sync Limited';
    _simulatedFallbackTimer?.cancel();
    _simulatedFallbackTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_deviceConnected) {
        _stopSimulatedFallback();
        return;
      }
      _updateFallbackVitals();
    });
    _updateFallbackVitals();
  }

  void _updateFallbackVitals() {
    final simulated = HealthSimulationService.generateFallback(_healthData);
    _applyHealthData(simulated, isSimulated: true);
  }

  void _stopSimulatedFallback() {
    _simulatedFallbackTimer?.cancel();
    _simulatedFallbackTimer = null;
    _isUsingSimulatedStream = false;
  }

  void _stopBleWatchdog() {
    _bleWatchdogTimer?.cancel();
    _bleWatchdogTimer = null;
    _lastBleDataAt = null;
  }

  @override
  void dispose() {
    _stopBleWatchdog();
    _stopSimulatedFallback();
    super.dispose();
  }

  double _distanceInKilometers(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371.0;
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) * cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  Future<void> refreshNearbyHospitals() async {
    final position = await _getCurrentLocation();
    if (position == null) {
      _nearbyHospitals = DummyData.nearbyHospitals;
      notifyListeners();
      return;
    }

    _nearbyHospitals = DummyData.nearbyHospitals
        .toList()
        .cast<Doctor>()
        ..sort((a, b) {
          final da = _distanceInKilometers(position.latitude, position.longitude, a.latitude, a.longitude);
          final db = _distanceInKilometers(position.latitude, position.longitude, b.latitude, b.longitude);
          return da.compareTo(db);
        });
    notifyListeners();
  }

  Future<Position?> _getCurrentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return null;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever || permission == LocationPermission.denied) {
        return null;
      }

      return await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.best));
    } catch (_) {
      return null;
    }
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    }
    return 'Good Evening';
  }

  Doctor? getYourDoctor() {
    try {
      return _doctors.firstWhere((doc) => doc.isYourDoctor);
    } catch (e) {
      return null;
    }
  }

  List<Doctor> getOnlineDoctors() {
    return _doctors.where((doc) => doc.online).toList();
  }

  Future<void> _pushVitals() async {
    if (!_firebaseService.isInitialized) {
      return;
    }
    try {
      await _firebaseService.updateLiveVitals(_userProfile.id, _healthData);
    } catch (_) {
      // Ignore push failure in offline mode.
    }
  }
}
