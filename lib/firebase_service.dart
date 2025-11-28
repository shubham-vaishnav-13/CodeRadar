import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ------------------- REGISTER -------------------
  Future<User1?> register(String name, String email, String password) async {
    try {
      // Create user in Firebase Auth
      final UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = cred.user;
      if (user != null) {
        // Save additional info in Firestore
        await _db.collection('users').doc(user.uid).set({
          'name': name,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        });

        return User1(
          uid: user.uid,
          name: name,
          email: email,
        );
      }
    } on FirebaseAuthException catch (e) {
      // Surface auth errors to caller for precise UI handling
      print("Error during registration: [${e.code}] ${e.message}");
      rethrow;
    } catch (e) {
      // Non-auth exceptions
      print("Error during registration: $e");
      rethrow;
    }
    return null;
  }

  // ------------------- LOGIN -------------------
  Future<User1?> login(String email, String password) async {
    try {
      final UserCredential cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = cred.user;
      if (firebaseUser != null) {
        // Fetch user data from Firestore
        return getUserData(firebaseUser.uid);
      }
    } catch (e) {
      print("Error during login: $e");
    }
    return null;
  }

  // ------------------- LOGOUT -------------------
  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print("Error during logout: $e");
    }
  }

  // ------------------- GET USER DATA -------------------
  Future<User1?> getUserData(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (!doc.exists) return null;
  final data = doc.data() ?? <String, dynamic>{};
      return User1(
        uid: uid,
        name: (data['name'] ?? '') as String,
        email: (data['email'] ?? '') as String,
        avatar: data['avatar'] as String?,
      );
    } catch (e) {
      print("Error fetching user data: $e");
    }
    return null;
  }

  // ------------------- CURRENT USER -------------------
  User? getCurrentFirebaseUser() {
    return _auth.currentUser;
  }

  // ------------------- GET USER HANDLE -------------------
  Future<Map<String, String>> getUserHandles(String uid) async {
    final doc = await FirebaseFirestore.instance.collection("users").doc(uid).get();
    if (!doc.exists) return {};
    return Map<String, String>.from(doc.data()?["handles"] ?? {});
  }


  // ------------------- UPDATE USER HANDLE -------------------
  Future<void> updateUserHandle(String uid, String platform, String handle) async {
    await FirebaseFirestore.instance.collection("users").doc(uid).set({
      "handles": {platform: handle}
    }, SetOptions(merge: true));
  }


  // ------------------- GET COMPETITIVE HANDLE -------------------
  Future<Map<String, String>> getCompetitiveHandles(String userId) async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
    final data = doc.data() ?? {};

    final nested = (data['handles'] is Map) ? Map<String, dynamic>.from(data['handles']) : <String, dynamic>{};

    final Map<String, dynamic> handlesMap = {
      ...nested,
      if (data['codeforces'] != null) 'codeforces': data['codeforces'],
      if (data['leetcode'] != null) 'leetcode': data['leetcode'],
      if (data['geeksforgeeks'] != null) 'geeksforgeeks': data['geeksforgeeks'],
      if (data['codechef'] != null) 'codechef': data['codechef'],
      if (nested['gfg'] != null && nested['geeksforgeeks'] == null) 'geeksforgeeks': nested['gfg'],
      if (nested['chef'] != null && nested['codechef'] == null) 'codechef': nested['chef'],
    };

    final cleaned = <String, String>{};
    handlesMap.forEach((k, v) {
      if (v == null) return;
      final str = v.toString().trim();
      if (str.isNotEmpty) cleaned[k] = str;
    });
    return cleaned;
  }

  // ------------------- UPDATE AVATAR -------------------
  Future<void> updateUserAvatar(String uid, String? avatarId) async {
    try {
      await _db.collection('users').doc(uid).update({
        'avatar': avatarId,
      });
    } catch (e) {
      print("Error updating user avatar: $e");
      //throw e;
    }
  }


  // ------------------- UPDATE USER'S NAME -------------------
  Future<void> updateUserName(String uid, String displayName) async {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return;

    try {
      await _db.collection('users').doc(uid).update({'name': trimmed});

      final current = _auth.currentUser;
      if (current != null && current.uid == uid) {
        await current.updateDisplayName(trimmed);
      }
    } catch (e) {
      print('Error updating user name: $e');
      rethrow;
    }
  }
}
