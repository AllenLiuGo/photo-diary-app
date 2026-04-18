# 🔥 Firebase 配置指南

> 按照以下步骤完成 Firebase 配置，然后替换代码中的占位符。

## 步骤 1：创建 Firebase 项目

1. 访问 [Firebase Console](https://console.firebase.google.com/)
2. 点击「添加项目」→ 输入项目名称 → 关闭 Google Analytics（可选）→ 创建
3. 进入项目后，点击 ⚙️ 「项目设置」→ 找到 **Web 应用** → 注册 App（别名随意）

## 步骤 2：开启身份验证

1. 左侧菜单 → **构建** → **Authentication** → 开始使用
2. 点击「登录方式」→ 选择 **电子邮件/密码** → 启用 → 保存

## 步骤 3：创建 Firestore 数据库

1. 左侧菜单 → **构建** → **Firestore Database** → 创建数据库
2. 选择「以测试模式启动」→ 选择区域（推荐：asia-east1 或 us-central1）→ 创建
3. **重要**：添加安全规则，允许登录用户读写自己的数据：

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /diaries/{diaryId} {
      allow read, write: if request.auth != null && request.auth.uid == resource.data.userId;
    }
  }
}
```

## 步骤 4：开启 Storage

1. 左侧菜单 → **构建** → **Storage** → 开始使用
2. 选择「以测试模式启动」→ 选择区域 → 创建

## 步骤 5：复制配置信息

在 Firebase Console 首页，点击 ⚙️ → 向下滚动到「你的应用」→ 选择刚注册的 Web 应用，复制以下信息：

```json
{
  "apiKey": "AIzaSy_______________",
  "authDomain": "你的项目.firebaseapp.com",
  "projectId": "你的项目ID",
  "storageBucket": "你的项目.appspot.com",
  "messagingSenderId": "123456789",
  "appId": "1:123456789:web:abcdef123456"
}
```

## 步骤 6：填入代码

### Flutter APP（photo_diary_app）

编辑 `lib/main.dart`，替换 FirebaseOptions 中的占位符：

```dart
await Firebase.initializeApp(
  options: const FirebaseOptions(
    apiKey: '填入你的 apiKey',
    authDomain: '填入你的 authDomain',
    projectId: '填入你的 projectId',
    storageBucket: '填入你的 storageBucket',
    messagingSenderId: '填入你的 messagingSenderId',
    appId: '填入你的 appId',
  ),
);
```

### 网站（photo_diary_web）

编辑 `src/firebase/config.ts`，替换 FirebaseOptions：

```typescript
const firebaseConfig = {
  apiKey: '填入你的 apiKey',
  authDomain: '填入你的 authDomain',
  projectId: '填入你的 projectId',
  storageBucket: '填入你的 storageBucket',
  messagingSenderId: '填入你的 messagingSenderId',
  appId: '填入你的 appId',
};
```

## 步骤 7：重新构建

配置完成后，重新构建：

```bash
# Flutter
cd photo_diary_app
flutter pub get
flutter build apk --debug

# 网站
cd photo_diary_web
npm run build
```

## 常见问题

**Q: 提示 "Insecure login" 错误？**
→ 需要在 Firebase Console 的 Authentication → 登录方式 → 电子邮件/密码 中启用

**Q: Firestore 写入失败？**
→ 检查安全规则，确保已添加上述规则

**Q: Storage 上传失败？**
→ 检查 Storage 安全规则，测试模式下任何已登录用户都可以读写

---

配置完成后，APP 和网站即可正常注册、登录、发布日记和上传照片！
