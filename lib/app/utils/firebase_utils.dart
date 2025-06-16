import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:smart_ring/app/app_widget/custom_snack_bar.dart';
import 'package:smart_ring/app/routes/app_pages.dart';

final FirebaseFirestore _firestore = FirebaseFirestore.instance;
final FirebaseAuth _auth = FirebaseAuth.instance;

Future<void> signUpWithEmailPassword(
    String name,
    String email,
    String mobileNo,
    String age,
    String password,
    ) async {
  try {
    print("signUpWithEmailPassword called");
    UserCredential userCredential = await _auth
        .createUserWithEmailAndPassword(email: email, password: password);

    User? user = userCredential.user;
    if (user != null) {
      await addUser(user.uid, name, email, mobileNo, age, password);
      // Now sign the user out and go to login page
      await _auth.signOut();
      showSnackbar("Success", "Registered successfully. Please log in.");
      Get.offAllNamed(Routes.LOGIN_SCREEN); // <-- navigate to login
    } else {
      showSnackbar("Failed", "Failed to create new user. Try again.");
    }
  } on FirebaseAuthException catch (e) {
    if (e.code == 'email-already-in-use') {
      showSnackbar("Email Exists", "This email is already registered.");
    } else {
      showSnackbar("Error", e.message ?? "Registration failed");
    }
  } catch (e) {
    showSnackbar("Error", "An unexpected error occurred");
    print("Signup error: ${e.toString()}");
  }
}


Future<void> addUser(String uid, String name, String email, String mobileNo, String age, String password) async {
  try {
    CollectionReference users = _firestore.collection('users');
    await users.doc(uid).set({
      'uid': uid,
      'name': name,
      'email': email,
      'age': age,
      'mobileNo': mobileNo,
      'password': password,
      'createdAt': FieldValue.serverTimestamp(),
    });
  } catch (e) {
    // showSnackbar("Failed", e.toString());
    print("Firestore addUser error: $e");
  }
}

Future<List<Map<String, dynamic>>> getFeaturedAds(String collectionName) async {
  List<Map<String, dynamic>> item = [];
  try {
    QuerySnapshot querySnapshot = await _firestore
        .collection(collectionName)
        .get();

    for (var doc in querySnapshot.docs) {
      item.add(doc.data() as Map<String, dynamic>);
    }
    print("Fetched moods: $item");
  } catch (e) {
    print("Error saving mood: $e");
  }
  return item;
}


