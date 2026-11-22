import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';

import '../model/account.dart';

/// Register, login, logout and profile, using Firebase Authentication.
///
/// Customers log in with phone + password. Firebase wants an email, so the
/// phone is turned into a hidden email: 01012345678 -> 01012345678@controller.app.
/// The name, phone and role are saved in Firestore: users/{uid}.
class AuthService extends ChangeNotifier {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Account? _current;
  bool _ready = false;
  bool _busy = false; // login/register in progress: ignore auth events
  StreamSubscription<fb.User?>? _sub;

  /// Set by CafeService: called as soon as Firebase accepts the password, so
  /// the shared data can start loading while the profile downloads.
  VoidCallback? onSignedIn;

  /// Called when a login or register did not finish (undo that early start).
  VoidCallback? onSignInFailed;

  Account? get current => _current;

  /// False until Firebase has told us if someone is already logged in.
  bool get ready => _ready;

  static String emailFor(String phone) => '$phone@controller.app';

  static bool isValidPhone(String phone) =>
      RegExp(r'^01\d{9}$').hasMatch(phone);

  /// Stay logged in: Firebase remembers the person and tells us at start.
  Future<void> init() async {
    _sub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  Future<void> _onAuthChanged(fb.User? user) async {
    if (_busy) return;
    if (user == null) {
      _current = null;
    } else {
      try {
        _current = await _loadProfile(user.uid, cacheFirst: true);
        if (_current == null) await _auth.signOut();
      } catch (e) {
        debugPrint('Could not load profile: $e');
        _current = null;
      }
    }
    _ready = true;
    notifyListeners();
  }

  /// [cacheFirst]: use the copy saved on the phone if there is one, so a
  /// person who stayed logged in sees the app right away. The server copy
  /// is checked in the background ([_refreshProfile]).
  Future<Account?> _loadProfile(String uid, {bool cacheFirst = false}) async {
    final ref = _db.collection('users').doc(uid);
    if (cacheFirst) {
      try {
        final cached = await ref.get(const GetOptions(source: Source.cache));
        final data = cached.data();
        if (cached.exists && data != null) {
          _refreshProfile(uid);
          return Account.fromJson(uid, data);
        }
      } catch (_) {
        // Nothing saved yet (always the case on the website): ask the server.
      }
    }
    final snap = await ref.get();
    final data = snap.data();
    if (!snap.exists || data == null) return null;
    return Account.fromJson(uid, data);
  }

  /// Background check of the saved profile against the server.
  Future<void> _refreshProfile(String uid) async {
    try {
      final fresh = await _loadProfile(uid);
      final me = _current;
      if (me == null || me.id != uid) return;
      if (fresh == null || fresh.role != me.role) {
        // Profile removed or role changed: log in again to be safe.
        await _auth.signOut();
        _current = null;
        notifyListeners();
      } else if (fresh.name != me.name) {
        me.name = fresh.name;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Profile refresh failed: $e');
    }
  }

  String _message(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return 'Wrong phone or password.';
      case 'email-already-in-use':
        return 'This phone is already registered.';
      case 'weak-password':
        return 'Password needs at least 6 characters.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'too-many-requests':
        return 'Too many tries. Wait a minute and try again.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not turned on in Firebase.';
      default:
        return 'Login failed (${e.code}).';
    }
  }

  /// Returns an error message, or null when login worked.
  Future<String?> login(String phone, String password) async {
    final p = phone.trim();
    if (!isValidPhone(p)) return 'Phone must be 11 digits, like 01012345678.';
    if (password.isEmpty) return 'Enter your password.';
    _busy = true;
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: emailFor(p),
        password: password,
      );
      final profileFuture = _loadProfile(cred.user!.uid);
      onSignedIn?.call(); // shared data loads while the profile downloads
      final profile = await profileFuture;
      if (profile == null) {
        await _auth.signOut();
        onSignInFailed?.call();
        return 'This account has no profile yet. Register, or ask the admin.';
      }
      _current = profile;
      _ready = true;
      notifyListeners();
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return _message(e);
    } catch (e) {
      debugPrint('Login error: $e');
      try {
        await _auth.signOut(); // never stay half logged in
      } catch (_) {}
      onSignInFailed?.call();
      return 'Could not log in. Check your internet and try again.';
    } finally {
      _busy = false;
    }
  }

  /// Registers a new customer and logs them in.
  Future<String?> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final n = name.trim();
    final p = phone.trim();
    if (n.length < 2) return 'Please enter your name.';
    if (!isValidPhone(p)) return 'Phone must be 11 digits, like 01012345678.';
    if (password.length < 6) return 'Password needs at least 6 characters.';
    _busy = true;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: emailFor(p),
        password: password,
      );
      final account = User(id: cred.user!.uid, name: n, phone: p);
      onSignedIn?.call(); // shared data loads while the profile is saved
      try {
        await _db.collection('users').doc(account.id).set(account.toJson());
      } catch (e) {
        // No profile means the account is useless: remove it so the phone
        // can be registered again.
        debugPrint('Could not save profile: $e');
        try {
          await cred.user?.delete();
        } catch (_) {}
        onSignInFailed?.call();
        return 'Could not create the account. Check your internet and try again.';
      }
      _current = account;
      _ready = true;
      notifyListeners();
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return _message(e);
    } catch (e) {
      debugPrint('Register error: $e');
      return 'Could not create the account. Check your internet and try again.';
    } finally {
      _busy = false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    _current = null;
    notifyListeners();
  }

  /// Edit my name. (The phone is the login id, so it cannot change.)
  /// Returns an error message, or null when saved.
  Future<String?> updateName(String name) async {
    final me = _current;
    if (me == null) return 'You are not logged in.';
    final n = name.trim();
    if (n.length < 2) return 'Please enter your name.';
    try {
      await _db
          .collection('users')
          .doc(me.id)
          .update({'name': n}).timeout(const Duration(seconds: 15));
      me.name = n;
      notifyListeners();
      return null;
    } catch (e) {
      debugPrint('updateName error: $e');
      return 'Could not save. Check your internet and try again.';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
