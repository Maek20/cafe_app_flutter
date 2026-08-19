import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../services/authservice.dart';
import '../../../auth/login.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  String email = '';

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedEmail = prefs.getString("email") ?? "";

    // print("Account email: $savedEmail");

    if (!mounted) return;

    setState(() {
      email = savedEmail;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8E8CC),
      appBar: AppBar(
        backgroundColor: Color(0xFFF8E8CC),
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        title: Text(
          'Admin Account',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 25),
        ),

        actions: [],
      ),

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 18),
            // PROFILE IMAGE
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: Image.asset(
                  "assets/images/admin.jpg",
                  width: 150,
                  height: 150,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // EMAIL
            Text(
              email.isEmpty ? 'No email' : email,

              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
            ),

            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),

              child: const Divider(height: 1),
            ),

            // MENU
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),

              child: Column(
                children: [
                  Material(
                    color: const Color(0xFFF8E8CC),
                    child: ListTile(
                      hoverColor: Colors.brown.shade50,
                      splashColor: Colors.brown.shade100,
                      onTap: () {},

                      leading: const Icon(Icons.person_pin, size: 32),

                      title: Text(
                        "My Profile",
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      trailing: const Icon(Icons.arrow_forward_ios_outlined),
                    ),
                  ),

                  Material(
                    color: const Color(0xFFF8E8CC),
                    child: ListTile(
                      hoverColor: Colors.brown.shade50,
                      splashColor: Colors.brown.shade100,
                      onTap: () {},

                      leading: const Icon(Icons.settings, size: 32),

                      title: Text(
                        "Setting",
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      trailing: const Icon(Icons.arrow_forward_ios_outlined),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 25,
                      vertical: 10,
                    ),

                    child: const Divider(height: 1),
                  ),
                  Material(
                    color: Color(0xFFF8E8CC),
                    child: Padding(
                      padding: const EdgeInsets.all(7.0),
                      child: ListTile(
                        onTap: () async {
                          final bool? confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) {
                              return AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),

                                title: const Text(
                                  "Logout",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),

                                content: const Text(
                                  "Are you sure you want to logout?",
                                ),

                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context, false);
                                    },
                                    child: const Text("No"),
                                  ),

                                  ElevatedButton.icon(
                                    onPressed: () {
                                      Navigator.pop(context, true);
                                    },

                                    icon: const Icon(Icons.logout),

                                    label: const Text("Yes"),

                                    style: ElevatedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      backgroundColor: Colors.redAccent,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              );
                            },
                          );

                          if (confirm == true) {
                            await AuthService.logout();

                            if (!context.mounted) return;

                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                              (route) => false,
                            );
                          }
                        },

                        leading: Icon(Icons.logout),
                        title: Text(
                          "Logout",
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
