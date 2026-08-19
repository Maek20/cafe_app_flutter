import 'package:cafe_app/views/request/verifyemail.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/authservice.dart';

class ForgotPasswdScreen extends StatefulWidget {
  const ForgotPasswdScreen({super.key});

  @override
  State<ForgotPasswdScreen> createState() => _ForgotPasswdScreenState();
}

class _ForgotPasswdScreenState extends State<ForgotPasswdScreen> {
  final emailController = TextEditingController();
  bool loading = false;

  Future<void> sendOtp() async {
    if (emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please enter your email",
            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 17),
          ),
          backgroundColor: Colors.orange,
        ),
      );

      return;
    }

    setState(() {
      loading = true;
    });

    final result = await AuthService.sentOtp(
      email: emailController.text.trim(),
    );

    setState(() {
      loading = false;
    });

    if (result["success"] == true) {
      Navigator.push(
        context,

        MaterialPageRoute(
          builder: (_) => VerifyEmail(email: emailController.text.trim()),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result["message"] ?? "Failed",
            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 17),
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,

        statusBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.black,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 30),
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },

                    icon: Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  SizedBox(width: 45),
                  Text(
                    "Forgot Password?",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15),
              Text(
                "Enter your email address connected to your account to recovery your password.",

                style: GoogleFonts.poppins(color: Colors.white, fontSize: 17),
              ),
              const SizedBox(height: 25),
              Text(
                "Email",

                style: GoogleFonts.poppins(
                  color: Colors.white,

                  fontSize: 17,

                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),
              Container(
                width: double.infinity,
                height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFF111827),
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Center(
                  child: TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(color: Colors.white),

                    decoration: InputDecoration(
                      hintText: "Email Address",
                      hintStyle: GoogleFonts.poppins(color: Colors.white70),
                      contentPadding: EdgeInsetsGeometry.symmetric(
                        vertical: 11,
                      ),
                      prefixIcon: Icon(Icons.email, color: Colors.white70),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              Container(
                width: double.infinity,

                height: 60,

                decoration: BoxDecoration(
                  color: Colors.green,

                  borderRadius: BorderRadius.circular(15),
                ),

                child: TextButton(
                  onPressed: loading ? null : sendOtp,

                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          "Get OTP",

                          style: GoogleFonts.poppins(
                            color: Colors.white,

                            fontSize: 20,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
