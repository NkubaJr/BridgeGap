import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_user.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);
final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

final currentAppUserProvider = StreamProvider<AppUser?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return ref
          .watch(firestoreProvider)
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .map((doc) => doc.exists ? AppUser.fromFirestore(doc) : null);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

class AuthController {
  final Ref ref;
  AuthController(this.ref);

  Future<String?> signUp({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  }) async {
    try {
      final auth = ref.read(firebaseAuthProvider);
      final credential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = credential.user!.uid;

      final appUser = AppUser(
        uid: uid,
        email: email,
        name: name,
        role: role,
        about: '',
        skills: const [],
        linkedinUrl: '',
        photoUrl: '',
        createdAt: DateTime.now(),
      );

      await ref
          .read(firestoreProvider)
          .collection('users')
          .doc(uid)
          .set(appUser.toMap());

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Sign up failed. Please try again.';
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      final auth = ref.read(firebaseAuthProvider);
      await auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Login failed. Please check your credentials.';
    }
  }

  Future<void> updateProfile({
    required String name,
    required String about,
    required List<String> skills,
    required String linkedinUrl,
    required String photoUrl,
  }) async {
    final uid = ref.read(firebaseAuthProvider).currentUser?.uid;
    if (uid == null) return;
    await ref.read(firestoreProvider).collection('users').doc(uid).update({
      'name': name.trim(),
      'about': about.trim(),
      'skills': skills,
      'linkedinUrl': linkedinUrl.trim(),
      'photoUrl': photoUrl.trim(),
    });
  }

  Future<void> logout() async {
    await ref.read(firebaseAuthProvider).signOut();
  }
}

final authControllerProvider = Provider<AuthController>((ref) => AuthController(ref));
