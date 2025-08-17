import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart'; // Assuming you have this model

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  UserModel? _user;
  String? _selectedCity;

  UserModel? get user => _user;
  String? get selectedCity => _selectedCity;
  bool get isLoggedIn => _user != null;

  AuthProvider() {
    _firebaseAuth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<String> updateProfilePicture(XFile image) async {
    if (_user == null) {
      throw Exception("User is not logged in.");
    }

    try {
      final file = File(image.path);
      final storageRef = _storage.ref().child('user_avatars').child('${_user!.id}.jpg');
      final metadata = SettableMetadata(contentType: 'image/jpeg');

      final uploadTask = await storageRef
          .putFile(file, metadata)
          .timeout(const Duration(seconds: 30));

      final downloadUrl = await uploadTask.ref
          .getDownloadURL()
          .timeout(const Duration(seconds: 15));

      final userDocRef = _firestore.collection('users').doc(_user!.id);

      await userDocRef
          .update({'photoUrl': downloadUrl})
          .timeout(const Duration(seconds: 15));

      _user?.photoUrl = downloadUrl;
      notifyListeners();

      return downloadUrl;
    } on TimeoutException catch (_) {
      throw Exception("The connection timed out. Please try again.");
    } catch (e) {
      if (kDebugMode) {
        print("[AUTH_PROVIDER] FAILED to update profile picture: $e");
      }
      rethrow;
    }
  }

  Future<void> signInWithFirebase(User firebaseUser, Map<String, dynamic>? details) async {
    try {
      final userDocRef = _firestore.collection('users').doc(firebaseUser.uid);
      final userDoc = await userDocRef.get();

      if (!userDoc.exists || (details != null && userDoc.data()?['name'] == null)) {
        if (details == null) {
          throw Exception("New user registration requires details, but none were provided.");
        }
        final userData = {
          'id': firebaseUser.uid,
          'phone': firebaseUser.phoneNumber!,
          'name': details['name'],
          'address': details['address'],
          'city': details['city'],
          'dob': details['dob'],
          'gender': details['gender'],
          'weight': details['weight'],
          'photoUrl': null,
          'createdAt': FieldValue.serverTimestamp(),
        };
        await userDocRef.set(userData, SetOptions(merge: true));
        _user = UserModel.fromJson(userData);
      } else {
        // FIX: Unnecessary cast removed
        _user = UserModel.fromFirestore(userDoc);
      }
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print("Error in signInWithFirebase: $e");
      }
      rethrow;
    }
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      if (_user != null) {
        _user = null;
        notifyListeners();
      }
    } else if (_user == null || _user!.id != firebaseUser.uid) {
      final userDoc = await _firestore.collection('users').doc(firebaseUser.uid).get();
      if (userDoc.exists) {
        // FIX: Unnecessary cast removed
        _user = UserModel.fromFirestore(userDoc);
        notifyListeners();
      }
    }
  }

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final firebaseUser = _firebaseAuth.currentUser;

    if (firebaseUser == null) return;

    final userDoc = await _firestore.collection('users').doc(firebaseUser.uid).get();
    if (!userDoc.exists) {
      await logout();
      return;
    }

    // FIX: Unnecessary cast removed
    _user = UserModel.fromFirestore(userDoc);
    _selectedCity = prefs.getString('selectedCity');
    notifyListeners();
  }

  Future<void> setSelectedCity(String city) async {
    _selectedCity = city;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedCity', city);
    notifyListeners();
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
    _user = null;
    _selectedCity = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('selectedCity');
    notifyListeners();
  }
}