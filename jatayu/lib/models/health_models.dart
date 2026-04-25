// Health Data Models

class HealthVitals {
  final int heartRate;
  final int spo2; // Oxygen saturation
  final String bloodPressure; // e.g., "120/80"
  final int stressIndex;
  final DateTime timestamp;

  HealthVitals({
    required this.heartRate,
    required this.spo2,
    required this.bloodPressure,
    required this.stressIndex,
    required this.timestamp,
  });
}

class HealthStatus {
  final String status; // "Stable", "Monitor", "Risk Detected"
  final String message;
  final String emoji;

  HealthStatus({
    required this.status,
    required this.message,
    required this.emoji,
  });
}

class MLInsight {
  final String title;
  final String description;
  final bool isWarning;
  final DateTime detectedAt;

  MLInsight({
    required this.title,
    required this.description,
    required this.isWarning,
    required this.detectedAt,
  });
}

class VitalRecord {
  final DateTime time;
  final int value;

  VitalRecord({required this.time, required this.value});
}

class Doctor {
  final String id;
  final String name;
  final String specialization;
  final String image;
  final double rating;
  final bool isYourDoctor;
  final String phone;
  final String location;
  final bool online;
  final double latitude;
  final double longitude;

  Doctor({
    required this.id,
    required this.name,
    required this.specialization,
    required this.image,
    required this.rating,
    required this.isYourDoctor,
    required this.phone,
    required this.location,
    required this.online,
    required this.latitude,
    required this.longitude,
  });
}

class FamilyMember {
  final String id;
  final String name;
  final String relationship;
  final String phone;
  final String healthStatus;
  final bool hasAccess;

  FamilyMember({
    required this.id,
    required this.name,
    required this.relationship,
    required this.phone,
    required this.healthStatus,
    required this.hasAccess,
  });

  FamilyMember copyWith({
    String? id,
    String? name,
    String? relationship,
    String? phone,
    String? healthStatus,
    bool? hasAccess,
  }) {
    return FamilyMember(
      id: id ?? this.id,
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      phone: phone ?? this.phone,
      healthStatus: healthStatus ?? this.healthStatus,
      hasAccess: hasAccess ?? this.hasAccess,
    );
  }
}

class EmergencyContact {
  final String id;
  final String name;
  final String type; // "Family", "Doctor", "Hospital"
  final String phone;
  final String location;

  EmergencyContact({
    required this.id,
    required this.name,
    required this.type,
    required this.phone,
    required this.location,
  });
}

class MeditationSession {
  final String id;
  final String type; // "Breathing", "Mantra", "Mindfulness", "Chakra"
  final String title;
  final int durationMinutes;
  final String instructor;
  final String raga; // for music/ragas

  MeditationSession({
    required this.id,
    required this.type,
    required this.title,
    required this.durationMinutes,
    required this.instructor,
    required this.raga,
  });
}

class HealthReport {
  final String id;
  final String title;
  final DateTime generatedAt;
  final String fileUrl;

  HealthReport({
    required this.id,
    required this.title,
    required this.generatedAt,
    required this.fileUrl,
  });
}

// User Profile Model
class UserProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String abhaId;
  final String bloodGroup;
  final bool isVerified;
  final String profileImage;
  final List<FamilyMember> familyMembers;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.abhaId,
    required this.bloodGroup,
    required this.isVerified,
    required this.profileImage,
    required this.familyMembers,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? abhaId,
    String? bloodGroup,
    bool? isVerified,
    String? profileImage,
    List<FamilyMember>? familyMembers,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      abhaId: abhaId ?? this.abhaId,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      isVerified: isVerified ?? this.isVerified,
      profileImage: profileImage ?? this.profileImage,
      familyMembers: familyMembers ?? this.familyMembers,
    );
  }
}
