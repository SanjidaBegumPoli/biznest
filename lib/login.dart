import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'HomePage.dart'; // Import your HomePage

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();

  bool isLoginPage = true;
  final Color primary = const Color(0xFF343341);
  final Color alternate = const Color(0xFFE0E3E7);

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // Google Sign-In
  Future<void> _signupWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential = await _auth.signInWithCredential(credential);

      _showMsg("Signed in with Google!");

      // Navigate to HomePage with back callback
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomePage(
            userName: userCredential.user?.displayName ?? "User",
            onBack: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
          ),
        ),
      );
    } catch (e) {
      _showMsg("Google Sign-In Failed: $e");
    }
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.white,
    );
  }

  void _navigateToHome(String userName) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomePage(
          userName: userName,
          onBack: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginPage()),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),

                      // Back Button
                      Align(
                        alignment: Alignment.centerLeft,
                        child: InkWell(
                          onTap: () {
                            if (!isLoginPage) {
                              setState(() => isLoginPage = true);
                            } else {
                              Navigator.pop(context);
                            }
                          },
                          child: Container(
                            height: 47,
                            width: 47,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: alternate, width: 1.5),
                            ),
                            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Logo
                      Center(
                        child: Container(
                          height: 90,
                          width: 90,
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(360),
                          ),
                          child: const Center(
                            child: Text(
                              "ExpertLink",
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Ubuntu',
                                  color: Colors.blue),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Title
                      Text(
                        isLoginPage ? "Login" : "Sign Up",
                        style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Ubuntu'),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        isLoginPage
                            ? "Login to continue with ExpertLink"
                            : "Sign up to create an account in ExpertLink",
                        style: const TextStyle(
                            fontSize: 16,
                            color: Colors.blueGrey,
                            fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 15),

                      // Card with fields
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade300,
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!isLoginPage) ...[
                                TextFormField(
                                  controller: _nameController,
                                  decoration: _inputDecoration("Full Name", Icons.person),
                                ),
                                const SizedBox(height: 8),
                              ],

                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: _inputDecoration("Email", Icons.alternate_email),
                              ),
                              const SizedBox(height: 8),

                              TextFormField(
                                controller: _passController,
                                obscureText: true,
                                decoration: _inputDecoration("Password", Icons.password),
                              ),
                              const SizedBox(height: 8),

                              if (!isLoginPage)
                                TextFormField(
                                  controller: _confirmPassController,
                                  obscureText: true,
                                  decoration: _inputDecoration("Confirm Password", Icons.password),
                                ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // Login / Signup button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              if (isLoginPage) {
                                try {
                                  UserCredential userCredential =
                                  await _auth.signInWithEmailAndPassword(
                                      email: _emailController.text.trim(),
                                      password: _passController.text.trim());

                                  _showMsg("Successfully logged in!");
                                  _navigateToHome(userCredential.user?.displayName ?? "User");
                                } on FirebaseAuthException catch (e) {
                                  _showMsg(e.message ?? "Login failed");
                                }
                              } else {
                                try {
                                  UserCredential userCredential =
                                  await _auth.createUserWithEmailAndPassword(
                                      email: _emailController.text.trim(),
                                      password: _passController.text.trim());

                                  // Set display name
                                  await userCredential.user?.updateDisplayName(_nameController.text);

                                  _showMsg("Successfully signed up!");
                                  _navigateToHome(_nameController.text);
                                } on FirebaseAuthException catch (e) {
                                  _showMsg(e.message ?? "Signup failed");
                                }
                              }
                            }
                          },
                          child: Text(isLoginPage ? "Login" : "Sign Up",
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Google Signup as text link
                      if (!isLoginPage)
                        InkWell(
                          onTap: _signupWithGoogle,
                          child: Text(
                            "Continue with Google",
                            style: TextStyle(
                                color: Colors.red.shade600,
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                        ),

                      const SizedBox(height: 10),

                      // Switch Login / Signup
                      Center(
                        child: InkWell(
                          onTap: () => setState(() => isLoginPage = !isLoginPage),
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: isLoginPage
                                      ? "Don't have an account? "
                                      : "Already have an account? ",
                                  style: TextStyle(
                                      color: primary,
                                      fontSize: 16,
                                      fontFamily: 'Ubuntu',
                                      fontWeight: FontWeight.w500),
                                ),
                                TextSpan(
                                  text: isLoginPage ? "Sign Up" : "Login",
                                  style: TextStyle(
                                      color: Colors.blue.shade900,
                                      fontSize: 16,
                                      fontFamily: 'Ubuntu',
                                      fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
