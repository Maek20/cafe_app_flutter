import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cafe_app/views/auth/login.dart';

import '../../services/authservice.dart';


class SetNewPassword extends StatefulWidget {
  final String setEmail;
  final String setOtp;

  const SetNewPassword({
    super.key,
    required this.setEmail,
    required this.setOtp,
  });

  @override
  State<SetNewPassword> createState() => _SetNewPasswordState();
}

class _SetNewPasswordState extends State<SetNewPassword> {
  final passwordController = TextEditingController();

  final confirmPasswordController = TextEditingController();
  bool loading = false;
  bool hidePassword = true;
  bool hideConfirmPassword = true;

  Future<void> resetPassword() async {
    if (passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields"),

          backgroundColor: Colors.orange,
        ),
      );

      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Password does not match"),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );

      return;
    }
    setState(() {
      loading = true;
    });
    final result = await AuthService.resetPassword(
      email: widget.setEmail,
      otp: widget.setOtp,
      password: passwordController.text,
      passwordConfirmation: confirmPasswordController.text,
    );
    setState(() {
      loading = false;
    });
    if (result["success"] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Password changed successfully",style: TextStyle(fontWeight: FontWeight.w500,fontSize: 17),),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result["message"],style: TextStyle(fontWeight: FontWeight.w500,fontSize: 17),),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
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
              const SizedBox(height: 30),

              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },

                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),

                  const SizedBox(width: 40),

                  Text(
                    "Set New Password",

                    style: GoogleFonts.poppins(
                      color: Colors.white,

                      fontSize: 30,

                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Text(
                "Create a new password for your account.",
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 17),
              ),
              SizedBox(height: 25),
              Text(
                "Password",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              SizedBox(height: 15),
              Container(
                height: 60,
                decoration: BoxDecoration(
                  color: Color(0xFF111827),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Center(
                  child: TextField(
                    controller: passwordController,
                    obscureText: hidePassword,
                    style: TextStyle(color: Colors.white),

                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(vertical: 13,horizontal: 15),
                      hintText: "Password",
                      hintStyle: GoogleFonts.poppins(color: Colors.white70),
                      suffixIcon: IconButton(
                        icon: Icon(
                          hidePassword ? Icons.visibility_off : Icons.visibility,
                          color: Colors.white70,
                        ),
                        onPressed: () {
                          setState(() {
                            hidePassword = !hidePassword;
                          });
                        },
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Text(
                "Confirm Password",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              SizedBox(height: 15),
              Container(
                height: 60,
                decoration: BoxDecoration(
                  color: Color(0xFF111827),
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Center(
                  child: TextField(
                    controller: confirmPasswordController,
                    obscureText: hideConfirmPassword,
                    style:TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(vertical: 12,horizontal: 15),
                      hintText: "Confirm Password",
                      hintStyle: GoogleFonts.poppins(color: Colors.white70),

                      suffixIcon: IconButton(
                        icon: Icon(
                          hideConfirmPassword
                              ? Icons.visibility_off
                              : Icons.visibility,

                          color: Colors.white70,
                        ),

                        onPressed: () {
                          setState(() {
                            hideConfirmPassword = !hideConfirmPassword;
                          });
                        },
                      ),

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
                  onPressed: loading ? null : resetPassword,

                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          "Reset Password",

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
