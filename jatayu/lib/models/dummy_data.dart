import 'package:jeev_pulse/models/health_models.dart';

class DummyData {
  // User Profile
  static final UserProfile userProfile = UserProfile(
    id: 'demo-user-1',
    name: 'Mayank',
    email: 'mayank.kumar@example.com',
    phone: '+91 98765 43210',
    abhaId: 'ABHA-2024-001234',
    bloodGroup: 'O+',
    isVerified: true,
    profileImage: '👨‍🎓',
    familyMembers: [
      FamilyMember(
        id: 'fm1',
        name: 'Priya Sharma',
        relationship: 'Mother',
        phone: '+91 98765 00001',
        healthStatus: 'Stable',
        hasAccess: true,
      ),
      FamilyMember(
        id: 'fm2',
        name: 'Rajesh Kumar',
        relationship: 'Father',
        phone: '+91 98765 00002',
        healthStatus: 'Stable',
        hasAccess: true,
      ),
      FamilyMember(
        id: 'fm3',
        name: 'Anjali Sharma',
        relationship: 'Sister',
        phone: '+91 98765 00003',
        healthStatus: 'Monitor',
        hasAccess: false,
      ),
    ],
  );

  // Current Vitals
  static final HealthVitals currentVitals = HealthVitals(
    heartRate: 82,
    spo2: 97,
    bloodPressure: '120/80',
    stressIndex: 35,
    timestamp: DateTime.now(),
  );

  // Health Status
  static final HealthStatus healthStatus = HealthStatus(
    status: 'Stable',
    message: 'All vital parameters are within normal range',
    emoji: '✔',
  );

  // ML Insights (rotating between normal and warning)
  static final List<MLInsight> mlInsights = [
    MLInsight(
      title: '✔ All vitals normal',
      description: 'Your heart rate and oxygen levels are perfect. Keep up the healthy routine!',
      isWarning: false,
      detectedAt: DateTime.now(),
    ),
    MLInsight(
      title: '⚠ Slightly elevated stress',
      description: 'Your stress index has increased. Consider taking a quick breathing exercise.',
      isWarning: true,
      detectedAt: DateTime.now().subtract(Duration(minutes: 30)),
    ),
  ];

  // Historical Heart Rate Data (24 hours)
  static final List<VitalRecord> heartRateHistory = [
    VitalRecord(time: DateTime.now().subtract(Duration(hours: 24)), value: 75),
    VitalRecord(time: DateTime.now().subtract(Duration(hours: 22)), value: 78),
    VitalRecord(time: DateTime.now().subtract(Duration(hours: 20)), value: 82),
    VitalRecord(time: DateTime.now().subtract(Duration(hours: 18)), value: 85),
    VitalRecord(time: DateTime.now().subtract(Duration(hours: 16)), value: 88),
    VitalRecord(time: DateTime.now().subtract(Duration(hours: 14)), value: 86),
    VitalRecord(time: DateTime.now().subtract(Duration(hours: 12)), value: 83),
    VitalRecord(time: DateTime.now().subtract(Duration(hours: 10)), value: 80),
    VitalRecord(time: DateTime.now().subtract(Duration(hours: 8)), value: 79),
    VitalRecord(time: DateTime.now().subtract(Duration(hours: 6)), value: 81),
    VitalRecord(time: DateTime.now().subtract(Duration(hours: 4)), value: 84),
    VitalRecord(time: DateTime.now().subtract(Duration(hours: 2)), value: 82),
    VitalRecord(time: DateTime.now(), value: 82),
  ];

  // Doctors List
  static final List<Doctor> doctors = [
    Doctor(
      id: 'd1',
      name: 'Dr. Ananya Sharma',
      specialization: 'Cardiologist',
      image: '👩‍⚕️',
      rating: 4.8,
      isYourDoctor: true,
      phone: '+91 98765 12345',
      location: '2.5 km away',
      online: true,
      latitude: 28.6139,
      longitude: 77.2090,
    ),
    Doctor(
      id: 'd2',
      name: 'Dr. Raj Mehta',
      specialization: 'General Physician',
      image: '👨‍⚕️',
      rating: 4.6,
      isYourDoctor: false,
      phone: '+91 98765 12346',
      location: '3.2 km away',
      online: true,
      latitude: 28.6155,
      longitude: 77.2080,
    ),
    Doctor(
      id: 'd3',
      name: 'Dr. Ramesh Singh',
      specialization: 'Cardiologist',
      image: '👨‍⚕️',
      rating: 4.7,
      isYourDoctor: false,
      phone: '+91 98765 12347',
      location: '4.1 km away',
      online: false,
      latitude: 28.6118,
      longitude: 77.2140,
    ),
    Doctor(
      id: 'd4',
      name: 'Dr. Payal Desai',
      specialization: 'Pulmonologist',
      image: '👩‍⚕️',
      rating: 4.9,
      isYourDoctor: false,
      phone: '+91 98765 12348',
      location: '3.8 km away',
      online: true,
      latitude: 28.6124,
      longitude: 77.2065,
    ),
  ];

  // Emergency Contacts
  static final List<EmergencyContact> emergencyContacts = [
    EmergencyContact(
      id: 'ec1',
      name: 'Priya Sharma (Mother)',
      type: 'Family',
      phone: '+91 98765 00001',
      location: 'Current Location',
    ),
    EmergencyContact(
      id: 'ec2',
      name: 'Rajesh Kumar (Father)',
      type: 'Family',
      phone: '+91 98765 00002',
      location: 'Office, Delhi',
    ),
    EmergencyContact(
      id: 'ec3',
      name: 'Dr. Anil Patel (Cardiologist)',
      type: 'Doctor',
      phone: '+91 98765 12345',
      location: 'Clinic, Center Delhi',
    ),
    EmergencyContact(
      id: 'ec4',
      name: 'Apollo Hospital',
      type: 'Hospital',
      phone: '108',
      location: '2.3 km away',
    ),
  ];

  // Nearby Hospitals (dummy)
  static final List<Doctor> nearbyHospitals = [
    Doctor(
      id: 'h1',
      name: 'Apollo Hospital',
      specialization: 'Multi-specialty',
      image: '🏥',
      rating: 4.8,
      isYourDoctor: false,
      phone: '108',
      location: '2.3 km away',
      online: true,
      latitude: 28.6134,
      longitude: 77.2100,
    ),
    Doctor(
      id: 'h2',
      name: 'Max Healthcare',
      specialization: 'Multi-specialty',
      image: '🏥',
      rating: 4.7,
      isYourDoctor: false,
      phone: '1071',
      location: '3.1 km away',
      online: true,
      latitude: 28.6160,
      longitude: 77.2125,
    ),
    Doctor(
      id: 'h3',
      name: 'Fortis Hospital',
      specialization: 'Emergency Care',
      image: '🏥',
      rating: 4.6,
      isYourDoctor: false,
      phone: '1072',
      location: '4.5 km away',
      online: true,
      latitude: 28.6190,
      longitude: 77.2200,
    ),
  ];

  // Meditation Sessions
  static final List<MeditationSession> meditationSessions = [
    MeditationSession(
      id: 'm1',
      type: 'Breathing',
      title: 'Box Breathing Technique',
      durationMinutes: 5,
      instructor: 'Priya Sharma',
      raga: 'Bhairav',
    ),
    MeditationSession(
      id: 'm2',
      type: 'Breathing',
      title: 'Deep Belly Breathing',
      durationMinutes: 10,
      instructor: 'Amit Yoga',
      raga: 'Yaman',
    ),
    MeditationSession(
      id: 'm3',
      type: 'Mantra',
      title: 'Om Chanting',
      durationMinutes: 15,
      instructor: 'Swami Dev',
      raga: 'Sa Re Ga Ma',
    ),
    MeditationSession(
      id: 'm4',
      type: 'Mindfulness',
      title: 'Body Scan Meditation',
      durationMinutes: 20,
      instructor: 'Dr. Ananya',
      raga: 'Ahir Bhairav',
    ),
    MeditationSession(
      id: 'm5',
      type: 'Chakra',
      title: 'Root Chakra Activation',
      durationMinutes: 12,
      instructor: 'Kavya Nath',
      raga: 'Bhimpalasi',
    ),
  ];

  // Health Reports
  static final List<HealthReport> healthReports = [
    HealthReport(
      id: 'r1',
      title: 'Weekly Health Summary',
      generatedAt: DateTime.now().subtract(Duration(days: 1)),
      fileUrl: '/reports/weekly_2024_04.pdf',
    ),
    HealthReport(
      id: 'r2',
      title: 'Monthly Health Report',
      generatedAt: DateTime.now().subtract(Duration(days: 7)),
      fileUrl: '/reports/monthly_2024_04.pdf',
    ),
    HealthReport(
      id: 'r3',
      title: 'Cardiac Assessment',
      generatedAt: DateTime.now().subtract(Duration(days: 15)),
      fileUrl: '/reports/cardiac_2024_04.pdf',
    ),
  ];
}
