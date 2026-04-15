# 📖 照片日记 — Photo Diary App

> 记录生活，留住回忆。照片 + 日记，打造最私人的数字记忆空间。

## 🏗️ 技术栈

| 层级 | 技术 |
|------|------|
| **APP (Flutter)** | Flutter 3.41 / Dart 3.11 / Riverpod |
| **后端 (BaaS)** | Firebase (Auth + Firestore + Storage) |
| **网站 (React)** | React 18 / TypeScript / Vite / Framer Motion |
| **部署** | Firebase Hosting (网站) / Google Play (APP) |

## 📁 项目结构

```
photo-diary/
├── photo_diary_app/          # Flutter APP
│   ├── lib/
│   │   ├── main.dart               # 入口
│   │   ├── core/
│   │   │   ├── theme/app_theme.dart    # 主题配置
│   │   │   └── router/app_router.dart   # 路由配置 (GoRouter)
│   │   └── features/
│   │       ├── auth/               # 登录/注册
│   │       ├── diary/              # 日记管理
│   │       └── photos/             # 照片相册
│   └── pubspec.yaml
│
└── photo_diary_web/          # 配套网站
    ├── src/
    │   ├── App.tsx                  # 路由配置
    │   ├── pages/
    │   │   ├── LandingPage.tsx      # 登录/注册页
    │   │   ├── DashboardPage.tsx    # 日记仪表盘
    │   │   └── DiaryReaderPage.tsx  # 日记阅读器
    │   └── firebase/config.ts       # Firebase 配置
    └── dist/                        # 构建输出
```

## ⚡ 快速开始

### 1. 配置 Firebase

1. 访问 [Firebase Console](https://console.firebase.google.com/)
2. 创建项目 → 开启 **Authentication**（Email/Password）
3. 开启 **Firestore Database**（测试模式）
4. 开启 **Storage**
5. 复制配置信息，替换以下文件中的占位符：

```
photo_diary_app/lib/main.dart           ← Flutter APP
photo_diary_web/src/firebase/config.ts  ← 网站
```

### 2. 运行 APP

```bash
cd photo_diary_app
flutter pub get
flutter run
```

### 3. 运行网站

```bash
cd photo_diary_web
npm install
npm run dev      # 开发模式
npm run build    # 生产构建
```

## 🎨 功能

- ✅ 用户注册 / 登录（Firebase Auth）
- ✅ 写日记（标题、内容、心情、标签）
- ✅ 照片上传（Firebase Storage）
- ✅ 日记列表（按时间倒序）
- ✅ 日记搜索（按标签筛选）
- ✅ 配套网站查看日记
- ✅ 数据云端同步

## 🔧 环境要求

- Flutter 3.41+
- Dart 3.11+
- Node.js 18+
- Android SDK 36 / Build-Tools 28.0.3
- Java 17+

## 📡 API 配置占位符

```dart
// photo_diary_app/lib/main.dart
const FirebaseOptions(
  apiKey: 'YOUR_API_KEY',
  projectId: 'YOUR_PROJECT_ID',
  storageBucket: 'YOUR_BUCKET.appspot.com',
  messagingSenderId: 'YOUR_SENDER_ID',
  appId: 'YOUR_APP_ID',
);
```

## 🚀 部署

### 网站 → Firebase Hosting
```bash
npm install -g firebase-tools
firebase init hosting
firebase deploy
```

### APP → Google Play
```bash
cd photo_diary_app
flutter build appbundle --release
# 上传 build/app/outputs/bundle/release/app-release.aab
```

## 📝 许可证

MIT License · 2025
