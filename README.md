# FaithConnect 🕊️

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Firestore%20Auth%20Storage-orange)](https://firebase.google.com)
[![Dart](https://img.shields.io/badge/Dart-3.x-blue)](https://dart.dev)

**FaithConnect** is a social platform connecting worshipers with religious leaders. Leaders share posts and short video reels. Worshipers follow, like, comment, and get notified about new content. Built for the **Humanity Founders Hackathon 2026**.

> *"A platform where Worshipers connect with their Religious Leaders."*

## ✨ **Demo Video**
[![Watch Demo](https://img.shields.io/badge/Watch-Demo-brightgreen)](https://youtu.be/demo-link)

## 📱 **Screenshots**
| Worshiper Home Feed | Leader Dashboard | Reels Feed |
|--------------------|------------------|------------|
| ![Home](screenshots/home.png) | ![Dashboard](screenshots/dashboard.png) | ![Reels](screenshots/reels.png) |

## 🚀 **Features**

### ✅ **COMPLETED (Production Ready)**

🔐 Authentication: Email/Password + User Roles (Worshiper/Leader)
🏠 Worshiper Home: Explore + Following feeds (Real-time)
👥 Leaders Discovery: Browse + Follow/Unfollow
👤 Leader Profiles: Posts + Reels tabs, Stats
🎥 Reels Feed: Vertical swipe, Auto-play, Likes/Comments
📱 Leader Dashboard: Content review + Create Post/Reel
🔔 Notifications: Likes, Comments, New Content (Real-time)
❤️ Likes: Posts + Reels (Real-time sync)
💬 Comments: Posts + Reels
📊 Firestore: Indexed queries, Security Rules
☁️ Cloudinary: Video hosting + Auto-thumbnails
🎨 MVVM Architecture: Clean separation of concerns


### 🔄 **IN PROGRESS / PLANNED**
💬 Messaging: 1:1 Chat UI (Data layer ready)
💾 Save Posts/Reels
📤 Share Functionality
👥 Leader Followers List
🔐 Google Sign-In


## 🛠️ **Tech Stack**
Frontend: Flutter 3.x + Dart 3.x + Provider
Backend: Firebase (Auth, Firestore, Storage)
Media: Cloudinary (Video hosting/thumbnails)
Architecture: MVVM + Repository Pattern
State: Streams + ChangeNotifier
Platform: iOS & Android

## 🎯 **User Flows**

### **Worshiper Journey**
1. Signup/Login → Home Feed (Explore/Following)
2. Browse Leaders → Follow → See in Following feed
3. Like/Comment Posts → Leader gets notified instantly
4. Watch Reels → Vertical swipe + Like/Comment
5. View Leader Profile → Posts + Reels tabs

### **Leader Journey**
1. Login → Dashboard (Posts/Reels tabs + Stats)
2. Create Post/Reel → Appears in feeds instantly
3. See real-time likes/comments via notifications 🔔
4. Review content performance (like counts)


## 📦 **Quick Start**

### **Prerequisites**
```bash
Flutter 3.16+ | Xcode 15+ | Android Studio
Firebase Project | Cloudinary Account
```

Clone & Run
git clone https://github.com/yourusername/faithconnect.git
cd faithconnect
flutter pub get

# Firebase: Add google-services.json & GoogleService-Info.plist
flutter run

🏗️ Project Structure
lib/
├── core/              # Theme, constants, utils
├── data/              # Models, repositories, services
│   ├── models/        # PostModel, ReelModel, UserModel
│   ├── repositories/  # PostRepository, ReelRepository
│   └── services/      # FirestoreService, CloudinaryService
├── presentation/      # Screens + ViewModels
│   ├── views/
│   │   ├── worshiper/ # HomeScreen, ReelsScreen
│   │   └── leader/    # LeaderDashboardScreen
│   └── viewmodels/
└── widgets/           # PostCard, ReelPlayer

🔥 Key Technical Highlights
Real-time Data (Firestore Streams)
.orderBy('createdAt', descending: true)
.limit(20)
.snapshots()
.map((snapshot) => snapshot.docs.map(PostModel.fromFirestore).toList())
```
Vertical Reels Feed
PageView.builder(
scrollDirection: Axis.vertical,
itemBuilder: (context, index) => ReelPlayerWidget(reel: reels[index])
)
```

Cloudinary Video Thumbnails
```
String thumbnailUrl = videoUrl
  .replaceAll('/video/upload/', '/video/upload/so_0/')
  .replaceAll('.mp4', '.jpg');
```

Per-user Notifications
users/{userId}/notifications/{notifId}
├── type: 'post_like' | 'reel_like'
├── actorId, actorName, isRead
└── createdAt (indexed)

🔒 Firestore Security Rules
```
match /users/{userId}/notifications/{notifId} {
  allow read: if request.auth.uid == userId;
  allow create: if request.auth != null;
}

match /reels/{reelId} {
  allow read: if request.auth != null;
  allow create: if request.auth.uid == request.resource.data.leaderId;
}

```

📊 Database Schema
```
users/{userId}
├── role, name, photoUrl, faith
├── postsCount, reelsCount, followersCount

posts/{postId}
├── leaderId, caption, imageUrl, likes[], createdAt

reels/{reelId}
├── leaderId, videoUrl (Cloudinary), likes[], caption

users/{userId}/notifications/{notifId}
├── type, actorId, actorName, postId/reelId

```

🤝 Contributing
1. Fork repo
2. `git checkout -b feature/your-feature`
3. `git commit -m "Add your feature"`
4. Push + PR

📄 License
MIT License © 2026 FaithConnect


⭐ Star if helpful! Built with ❤️ for spiritual connection.


***

## **🎯 DOWNLOAD & USE:**

