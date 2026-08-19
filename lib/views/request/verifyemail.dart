import 'dart:async';

import 'package:cafe_app/views/request/setnewpassword.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../services/authservice.dart';

class VerifyEmail extends StatefulWidget {
  final String email;
  const VerifyEmail({super.key, required this.email});
  @override
  State<VerifyEmail> createState() => _VerifyEmailState();
}

class _VerifyEmailState extends State<VerifyEmail> {
  final otpController = TextEditingController();
  Timer? timer;
  int seconds = 60;
  bool canResend = false;
  bool loading = false;
  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    timer?.cancel();
    setState(() {
      seconds =60;
      canResend = false;
    });
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (seconds > 0) {
        setState(() {
          seconds--;
        });
      } else {
        setState(() {
          canResend = true;
        });
        timer.cancel();
      }
    });
  }

  Future<void> verifyOtp() async {
    if (otpController.text.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Enter 6 digit OTP"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() {
      loading = true;
    });
    final result = await AuthService.verifyOtp(
      email: widget.email,
      otp: otpController.text.trim(),
    );
    setState(() {
      loading = false;
    });
    if (result["success"] == true) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SetNewPassword(
            setEmail: widget.email,
            setOtp: otpController.text.trim(),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result["message"]), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> resendOtp() async {
    if (!canResend) return;

    final result = await AuthService.resendOtp(email: widget.email);

    if (result["success"] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("OTP sent again"),
          backgroundColor: Colors.green,
        ),
      );
      startTimer();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result["message"]), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    timer?.cancel();

    otpController.dispose();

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

                  const SizedBox(width: 25),

                  Text(
                    "Verify Email Address",

                    style: GoogleFonts.poppins(
                      color: Colors.white,

                      fontSize: 30,

                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Text(
                "We've sent an OTP to your email. Enter the OTP to recover your password.",
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 17),
              ),

              const SizedBox(height: 25),

              Text(
                "Enter OTP",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),

              const SizedBox(height: 15),

              Container(
                height: 60,

                decoration: BoxDecoration(
                  color: const Color(0xFF111827),

                  borderRadius: BorderRadius.circular(15),

                  border: Border.all(color: Colors.green),
                ),

                child: Center(
                  child: TextField(
                    obscureText: true, //dak hide
                    controller: otpController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 20),
                    decoration: InputDecoration(
                      hintText: "Code OTP",
                      hintStyle: TextStyle(color: Colors.white54),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Text(
                    "Didn't get the code?",

                    style: GoogleFonts.poppins(color: Colors.white),
                  ),

                  TextButton(
                    onPressed: canResend ? resendOtp : null,

                    child: Text(
                      canResend ? "Resend" : "Resend ${seconds}s",

                      style: GoogleFonts.poppins(
                        color: Colors.orange,

                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Container(
                width: double.infinity,

                height: 60,

                decoration: BoxDecoration(
                  color: Colors.green,

                  borderRadius: BorderRadius.circular(15),
                ),

                child: TextButton(
                  onPressed: loading ? null : verifyOtp,

                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          "Verify",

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
