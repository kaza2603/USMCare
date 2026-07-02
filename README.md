# 💙 USMCare

<div align="center">

### *Empowering the USM Community Through a Student Marketplace and Welfare Support Platform*

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart)](https://dart.dev/)
![Provider](https://img.shields.io/badge/State%20Management-Provider-success?style=for-the-badge)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-blue?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Prototype-orange?style=for-the-badge)

</div>

---

# 📖 About The Project

**USMCare** is a Flutter-based mobile application designed to improve student welfare within **Universiti Sains Malaysia (USM)** by providing a centralized platform where students can buy, sell, donate, and request essential items while connecting with welfare organizations.

The platform aims to reduce financial burdens among students, particularly **Asnaf** and financially challenged students, by creating a trusted university-exclusive marketplace integrated with donation initiatives and AI-assisted support.

USMCare promotes a stronger campus community through secure transactions, welfare assistance, and accessible digital services.

---

# 🎯 Objectives

- Provide a secure marketplace exclusively for USM students.
- Encourage the reuse and donation of second-hand items.
- Support financially disadvantaged students through community donations.
- Connect students with university welfare organizations.
- Simplify communication between buyers, sellers, and donors.
- Create a centralized platform for student welfare services.

---

# ✨ Features

## 🛍 Student Marketplace

- Browse available products
- Search products
- Filter by category
- Product detail pages
- Product listings
- Wishlist
- Shopping cart
- Recently viewed products

---

## ❤️ Donation Module

- Donate usable items
- Browse donated items
- Request donated products
- Support welfare initiatives
- Community sharing

---

## 🤖 AI Chatbot(Gemini API)

- AI-powered assistance
- Frequently Asked Questions
- Marketplace guidance
- Donation support
- Student help center

---

## 👤 User Account

- User Registration
- Login
- Forgot Password
- Guest Mode
- User Profile

---

## 🌙 User Experience

- Light Mode
- Dark Mode
- Responsive UI
- Smooth navigation
- Persistent theme settings

---

# 👥 Target Users

- 🎓 USM Students
- ❤️ Asnaf Students
- 🛒 Buyers
- 📦 Sellers
- 🎁 Donors
- Welfare Organizations
- Student Affairs Department

---

# 🏗 System Architecture

<img width="830" height="481" alt="image" src="https://github.com/user-attachments/assets/90c7ba95-1cc3-4b1c-a516-fc1aa8dcddca" />

```
                 Flutter Mobile App
                        │
                Provider State Management
                        │
       ┌─────────────────────────────────┐
       │ Product Provider                │
       │ Cart Provider                   │
       │ Wishlist Provider               │
       │ Theme Provider                  │
       │ Viewed Products Provider        │
       └─────────────────────────────────┘
                        │
                 Local Application State
```

---

# 🛠 Technology Stack

## Frontend

- Flutter
- Dart

## State Management

- Provider

## Local Storage

- SharedPreferences

## UI Libraries

- Card Swiper
- Shimmer
- Fancy Shimmer Image
- Flutter Iconly
- Ionicons

## Utilities

- UUID

---

# 📱 Current Modules

✅ Home Screen

✅ Product Listing

✅ Product Details

✅ Categories

✅ Search

✅ Shopping Cart

✅ Wishlist

✅ Recently Viewed

✅ Login

✅ Registration

✅ Forgot Password

✅ User Profile

✅ Theme Switching

---

# 🚧 Planned Features

- AI Chatbot Integration (Gemini API)
- Student Verification using USM Email
- Online Payment Gateway
- Real-time Chat
- Push Notifications
- Product Reviews
- Donation Request Management
- Order Tracking
- Backend Integration
- Cloud Database
- Admin Dashboard

---

# 📂 Project Structure

```
lib/
│
├── consts/
├── models/
├── providers/
├── screens/
│   ├── auth/
│   ├── cart/
│   ├── inner_screen/
│   └── ...
├── services/
├── widgets/
├── root_screen.dart
└── main.dart
```

---

# 📸 Screenshots
<img width="1851" height="598" alt="White and Blue Corporate Professional Project Plan Presentation" src="https://github.com/user-attachments/assets/6899272e-6538-48b3-b4d7-bf0eae3a0949" />
<img width="1590" height="779" alt="2" src="https://github.com/user-attachments/assets/03e6f0b0-86fc-46f4-9d99-604fea02dfb3" />
---

# 🚀 Installation

Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/USMCare.git
```

Navigate into the project

```bash
cd USMCare
```

Install dependencies

```bash
flutter pub get
```

Run the application

```bash
flutter run
```

---

# 💡 Challenges

During development, several challenges were identified:

- Designing a marketplace exclusively for the USM community.
- Creating a user-friendly interface suitable for students.
- Managing application state efficiently using Provider.
- Building reusable widgets for maintainable code.
- Planning scalable architecture for future backend integration.
- Incorporating welfare and donation features into a marketplace platform.

---

# 🚀 Future Improvements

- Firebase Authentication
- RESTful Backend API
- Cloud Firestore / MySQL
- Secure Payment Integration
- AI Chatbot using Gemini API
- QR Code Verification
- Real-time Messaging
- Donation Tracking
- Admin Web Dashboard
- Product Recommendation System
- Multi-language Support
- Analytics Dashboard

---

# 🧪 Testing

Current testing includes:

- Widget Testing
- UI Testing
- Manual Functional Testing

Future testing:

- Unit Testing
- Integration Testing
- Performance Testing
- User Acceptance Testing (UAT)

---

# 🤝 Collaboration

This project was developed as part of a Software Engineering course at **Universiti Sains Malaysia (USM)**.

The proposed platform aims to collaborate with:

- Universiti Sains Malaysia (USM)
- Student Development Affairs & Alumni Division (BHEPA)
- Tzu Chi Foundation
- Pusat Islam USM

to strengthen student welfare initiatives and community engagement.

---

# 🌟 Vision

USMCare envisions becoming a comprehensive digital ecosystem that empowers students through sustainable commerce, charitable giving, and accessible welfare services, fostering a supportive and connected university community.

---

# 📄 License

This project was developed for academic purposes as part of a Software Engineering course at Universiti Sains Malaysia.

Feel free to fork and explore the project for educational and learning purposes.
