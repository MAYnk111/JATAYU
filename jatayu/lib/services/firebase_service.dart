import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:jeev_pulse/firebase_options.dart';
import 'package:jeev_pulse/models/health_data.dart';
import 'package:jeev_pulse/models/health_models.dart';

class FirebaseService {
  bool _initialized = false;

  FirebaseService();

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _initialized = true;
    } catch (error, stackTrace) {
      print('FirebaseService.initialize error: $error');
      print(stackTrace);
    }
  }

  bool get isInitialized => _initialized;

  User? get currentUser => FirebaseAuth.instance.currentUser;

  Future<UserCredential?> signInWithEmail(String email, String password) async {
    try {
      await initialize();
      return await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (_) {
      return null;
    }
  }

  Future<UserCredential?> signUpWithEmail(String email, String password) async {
    try {
      await initialize();
      return await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (_) {
      return null;
    }
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      await initialize();
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        return null;
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    if (!_initialized) return;
    try {
      final uid = profile.id.isNotEmpty ? profile.id : profile.email;
      final reference = FirebaseFirestore.instance.collection('users').doc(uid);
      await reference.set(
        {
          'name': profile.name,
          'email': profile.email,
          'phone': profile.phone,
          'abhaId': profile.abhaId,
          'bloodGroup': profile.bloodGroup,
          'isVerified': profile.isVerified,
          'profileImage': profile.profileImage,
          'familyMembers': profile.familyMembers
              .map((member) => {
                    'id': member.id,
                    'name': member.name,
                    'relationship': member.relationship,
                    'phone': member.phone,
                    'healthStatus': member.healthStatus,
                    'hasAccess': member.hasAccess,
                  })
              .toList(),
          'lastUpdated': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (error, stackTrace) {
      print('FirebaseService.saveUserProfile error: $error');
      print(stackTrace);
    }
  }

  Future<Map<String, dynamic>?> getUserProfileData(String userId) async {
    if (!_initialized) return null;

    try {
      final document = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      return document.data();
    } catch (error, stackTrace) {
      print('FirebaseService.getUserProfileData error: $error');
      print(stackTrace);
      return null;
    }
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    if (!_initialized) return;
    await saveUserProfile(profile);
  }

  Future<void> addFamilyMember(String userId, FamilyMember member) async {
    if (!_initialized) return;

    try {
      final reference = FirebaseFirestore.instance.collection('users').doc(userId);
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(reference);
        final currentMembers = ((snapshot.data()?['familyMembers'] as List<dynamic>?) ?? const [])
            .whereType<Map>()
            .map(
              (entry) => {
                'id': entry['id']?.toString() ?? '',
                'name': entry['name']?.toString() ?? '',
                'relationship': entry['relationship']?.toString() ?? '',
                'phone': entry['phone']?.toString() ?? '',
                'healthStatus': entry['healthStatus']?.toString() ?? 'Stable',
                'hasAccess': entry['hasAccess'] == true,
              },
            )
            .toList();

        currentMembers.add({
          'id': member.id,
          'name': member.name,
          'relationship': member.relationship,
          'phone': member.phone,
          'healthStatus': member.healthStatus,
          'hasAccess': member.hasAccess,
        });

        transaction.set(
          reference,
          {
            'familyMembers': currentMembers,
            'lastUpdated': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      });
    } catch (error, stackTrace) {
      print('FirebaseService.addFamilyMember error: $error');
      print(stackTrace);
    }
  }

  Future<void> replaceFamilyMembers(String userId, List<FamilyMember> members) async {
    if (!_initialized) return;

    try {
      final reference = FirebaseFirestore.instance.collection('users').doc(userId);
      await reference.set(
        {
          'familyMembers': members
              .map((member) => {
                    'id': member.id,
                    'name': member.name,
                    'relationship': member.relationship,
                    'phone': member.phone,
                    'healthStatus': member.healthStatus,
                    'hasAccess': member.hasAccess,
                  })
              .toList(),
          'lastUpdated': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (error, stackTrace) {
      print('FirebaseService.replaceFamilyMembers error: $error');
      print(stackTrace);
    }
  }

  Future<void> updateLiveVitals(String userId, HealthData healthData) async {
    if (!_initialized) {
      return;
    }

    try {
      final realtimePath = FirebaseDatabase.instance.ref('liveVitals/$userId');
      await realtimePath.set({
        'heartRate': healthData.heartRate,
        'spo2': healthData.spo2,
        'steps': healthData.steps,
        'timestamp': healthData.timestamp.toIso8601String(),
      });

      final firestorePath = FirebaseFirestore.instance.collection('users').doc(userId).collection('healthSessions').doc();
      await firestorePath.set({
        'heartRate': healthData.heartRate,
        'spo2': healthData.spo2,
        'steps': healthData.steps,
        'recordedAt': FieldValue.serverTimestamp(),
      });
    } catch (error, stackTrace) {
      print('FirebaseService.updateLiveVitals error: $error');
      print(stackTrace);
    }
  }

  Future<Map<String, dynamic>?> getUserData(String userId) async {
    if (!_initialized) {
      return null;
    }

    try {
      final document = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      return document.data();
    } catch (error, stackTrace) {
      print('FirebaseService.getUserData error: $error');
      print(stackTrace);
      return null;
    }
  }

  Future<void> sendSosEvent(String userId, Map<String, dynamic> sosPayload) async {
    if (!_initialized) {
      return;
    }

    final eventPath = FirebaseDatabase.instance.ref('sosEvents/$userId').push();
    await eventPath.set(sosPayload);
  }
}
