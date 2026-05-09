import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:swiftchat_app/models/user_model.dart';
import 'package:swiftchat_app/services/auth_service.dart';
import 'package:swiftchat_app/services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final FirestoreService _firestoreService;

  AppUser? currentUser;
  bool isLoading = true;
  String? errorMessage;

  AuthProvider({AuthService? authService, FirestoreService? firestoreService})
    : _authService = authService ?? AuthService(),
      _firestoreService = firestoreService ?? FirestoreService() {
    _observeAuthState();
  }

  Stream<AppUser?> get userStream =>
      _firestoreService.userStream(currentUser?.uid ?? '');

  void _observeAuthState() {
    _authService.authStateChanges().listen((user) async {
      if (user == null) {
        currentUser = null;
        isLoading = false;
        notifyListeners();
        return;
      }
      final snapshot = await _firestoreService.userStream(user.uid).first;
      if (snapshot == null) {
        final profile = AppUser(
          uid: user.uid,
          name: user.email?.split('@').first ?? 'Guest',
          email: user.email ?? '',
          avatarUrl: '',
        );
        await _firestoreService.createUser(profile);
        currentUser = profile;
      } else {
        currentUser = snapshot;
      }
      isLoading = false;
      notifyListeners();
    });
  }

  Future<void> signUp(String name, String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final credential = await _authService.register(email, password);
      final user = credential.user;
      if (user == null) {
        throw Exception('Unable to create account.');
      }
      final profile = AppUser(
        uid: user.uid,
        name: name,
        email: email,
        avatarUrl: '',
      );
      await _firestoreService.createUser(profile);
      currentUser = profile;
    } on FirebaseAuthException catch (err) {
      errorMessage = _mapAuthError(err);
    } catch (err) {
      errorMessage = 'Unable to create account. Please try again.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signIn(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final credential = await _authService.login(email, password);
      final user = credential.user;
      if (user == null) {
        throw Exception('Unable to sign in.');
      }
      final snapshot = await _firestoreService.userStream(user.uid).first;
      if (snapshot == null) {
        final profile = AppUser(
          uid: user.uid,
          name: user.email?.split('@').first ?? 'Guest',
          email: user.email ?? '',
          avatarUrl: '',
        );
        await _firestoreService.createUser(profile);
        currentUser = profile;
      } else {
        currentUser = snapshot;
      }
    } on FirebaseAuthException catch (err) {
      errorMessage = _mapAuthError(err);
    } catch (err) {
      errorMessage = 'Unable to sign in. Please try again.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    currentUser = null;
    notifyListeners();
  }

  String _mapAuthError(FirebaseAuthException err) {
    switch (err.code) {
      case 'configuration-not-found':
        return 'Firebase Auth is not fully configured for web. Enable Email/Password sign-in and add localhost to Authorized domains in Firebase Console.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'user-not-found':
        return 'No account found for this email.';
      case 'wrong-password':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'This email is already in use.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is disabled in Firebase Console.';
      default:
        return err.message ?? 'Authentication failed. Please try again.';
    }
  }
}
