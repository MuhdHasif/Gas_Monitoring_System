import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AcademicIntegrityPage extends StatelessWidget {
  const AcademicIntegrityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black87),
        title: Text(
          "Academic Integrity",
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [


            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: Offset(0, 5))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Plagiarism Declaration",
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Divider(height: 30, thickness: 1, color: Colors.grey.shade100),
                  Text(
                    "I hereby declare that this assessment and the mobile application project 'Gas Monitoring System / Automated Room Controller' is solely my own effort and original work. I have not engaged in wholesale copying of code or major features from any external resources. All shared ideas, borrowed intellectual property, and references have been properly cited below to avoid copyright infringement.",
                    style: TextStyle(fontSize: 14, color: Colors.black87, height: 1.5),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),


            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: Offset(0, 5))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "References",
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Divider(height: 30, thickness: 1, color: Colors.grey.shade100),
                  Text(
                    "• Flutter Official Documentation (flutter.dev)\n"
                        "• Firebase Realtime Database & Auth Documentation (firebase.google.com/docs)\n"
                        "• ESP32 Firebase Client Library Documentation\n"
                        "• AI Gemini\n",
                    style: TextStyle(fontSize: 14, color: Colors.black87, height: 1.5),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),


            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: Offset(0, 5))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Borrowed Intellectual Property",
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Divider(height: 30, thickness: 1, color: Colors.grey.shade100),
                  Text(
                    "1. UI/UX Typography: 'Montserrat' font provided by Google Fonts.\n\n"
                        "2. Login/SignUp Graphics: Animated GIFs and vectors sourced from Flaticon and Vecteezy under free use licenses.\n\n"
                        "3. Open Source Packages used (via pub.dev):\n"
                        "   • firebase_core\n"
                        "   • firebase_database\n"
                        "   • firebase_auth\n"
                        "   • cloud_firestore\n"
                        "   • google_fonts\n"
                        "   • flutter_local_notifications",
                    style: TextStyle(fontSize: 14, color: Colors.black87, height: 1.5),
                  ),
                ],
              ),
            ),
            SizedBox(height: 40),


            Center(
              child: Column(
                children: [
                  Text(
                    "Submitted by",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Muhammad Hasif Bin Shahrizal",
                    style: GoogleFonts.montserrat(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}