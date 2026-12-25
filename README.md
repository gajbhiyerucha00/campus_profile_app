CampusProfile (Android App)

A student profile system for VIT, built with Flutter. Students maintain their profiles, and faculty search and view them. The app shares a Cloud Firestore backend with the CampusProfile website.

Features

Sign-up and login

6-digit OTP email verification (5-minute expiry, single use, 60-second resend cooldown)
Restricted to @vit.edu email addresses
Login with email or PRN
Validation for PRN, mobile number and password, with duplicate PRN and mobile checks

Student dashboard

Editable sections for certifications, hackathons, sports, skills, career interests and medical information
Profile completion score based on 10 criteria

Faculty dashboard

Search across 10+ attributes such as skills, certifications and blood type
Filters for 7 departments and 4 academic years
Full student profile view
Tech stack

Flutter, Dart, Firebase Authentication, Cloud Firestore, EmailJS REST API

Run locally
bash
git clone https://github.com/gajbhiyerucha00/campus_profile_app.git
cd campus_profile_app
flutter pub get
flutter run

To use your own backend, configure your Firebase project with flutterfire configure and update the EmailJS settings.
