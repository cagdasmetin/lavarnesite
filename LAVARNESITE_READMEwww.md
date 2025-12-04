Aşağıdaki listeyi adım adım uygula.

# Lavarnesite - Saha Yönetimi Uygulaması

## 📋 İçindekiler

1. [Proje Genel Bakış](#1-proje-genel-bakış)
2. [Mimari Genel Bakış](#2-mimari-genel-bakış)
3. [Firebase Backend Tasarımı](#3-firebase-backend-tasarımı)
4. [Veri Modelleri Spesifikasyonu](#4-veri-modelleri-spesifikasyonu)
5. [Kimlik Doğrulama ve Yetkilendirme](#5-kimlik-doğrulama-ve-yetkilendirme)
6. [Temel Özellikler Spesifikasyonu](#6-temel-özellikler-spesifikasyonu)
7. [UI/UX Tasarım Kılavuzu](#7-uiux-tasarım-kılavuzu)
8. [Aşama Aşama Uygulama Yol Haritası](#8-aşama-aşama-uygulama-yol-haritası)
9. [Kurulum Talimatları](#9-kurulum-talimatları)
10. [Cheap Mode Optimizasyon Stratejileri](#10-cheap-mode-optimizasyon-stratejileri)

---

## 1. Proje Genel Bakış

### Uygulama Adı
**Lavarnesite**

### Açıklama
Lavarnesite, Fieldwire ve PlanRadar benzeri özelliklere sahip, inşaat ve saha yönetimi için geliştirilmiş bir Flutter uygulamasıdır. Uygulama, proje yönetimi, görev takibi, plan üzerinde pin'leme, doküman yönetimi ve form/checklist işlevlerini tek bir platformda birleştirir.

### Temel Özellikler

#### 🏗️ Proje Yönetimi
- Proje oluşturma ve yönetimi
- Üye davet sistemi (rol bazlı)
- Proje kapsamlı içerik organizasyonu

#### 📄 Doküman Yönetimi (Notion-like)
- Metin + resim içerikli hafif dokümanlar
- Public/Private görünürlük kontrolü
- Çoklu resim yükleme (galeri/kamera)
- Basit rich text editör

#### 📐 Plan Yönetimi (Fieldwire-like)
- PDF/resim tabanlı plan yükleme
- Revizyon takibi
- İnteraktif plan görüntüleyici
- Plan üzerinde görev pin'leme (x/y koordinatları)

#### ✅ Görev Yönetimi
- Kanban board (status bazlı)
- Liste görünümü (filtreler ile)
- Plan görünümü (pin'ler ile)
- Görev detayları: başlık, açıklama, öncelik, durum, atanan kişi, son tarih, fotoğraflar, konum

#### 📋 Form & Checklist (Gelecek Faz)
- Daily report
- Safety checklist
- Inspection formları
- Özelleştirilebilir form şablonları

### Teknoloji Stack

| Katman | Teknoloji |
|--------|-----------|
| **Frontend** | Flutter (Android öncelikli, iOS/Web gelecekte) |
| **Backend** | Firebase (Auth, Firestore, Storage) |
| **State Management** | Provider / Riverpod |
| **Kimlik Doğrulama** | Firebase Auth (Email/Password) |
| **Veritabanı** | Cloud Firestore |
| **Dosya Depolama** | Firebase Storage |
| **Resim İşleme** | image_picker, image compression |

### Hedef Platformlar
- **Birincil**: Android
- **Gelecek**: iOS, Web

---

## 2. Mimari Genel Bakış

### Sistem Tasarımı

```
┌─────────────────────────────────────────────────────────────┐
│                     Flutter Frontend                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   UI Layer   │  │ State Mgmt   │  │  Services    │      │
│  │   (Widgets)  │◄─┤  (Provider)  │◄─┤  (Firebase)  │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                     Firebase Backend                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │     Auth     │  │  Firestore   │  │   Storage    │      │
│  │ (Email/Pass) │  │ (NoSQL DB)   │  │  (Files)     │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
```

### Katman Yapısı

#### Frontend (Flutter)
```
lib/
├── main.dart
├── models/              # Veri modelleri (AppUser, Project, Task, etc.)
├── services/            # Firebase servisleri (auth, firestore, storage)
├── providers/           # State management (Provider/Riverpod)
├── screens/             # UI sayfaları
│   ├── auth/           # Login, Register
│   ├── projects/       # Project list, detail
│   ├── documents/      # Document list, editor
│   ├── tasks/          # Task board, list, detail
│   ├── plans/          # Plan list, viewer
│   └── more/           # Settings, forms, profile
├── widgets/             # Reusable widgets
├── utils/               # Helper functions, constants
└── theme/               # App theme (dark, minimalist)
```

#### Backend (Firebase)
- **Firebase Auth**: Email/password tabanlı kullanıcı kimlik doğrulama
- **Cloud Firestore**: NoSQL veritabanı (users, projects, documents, tasks, plans)
- **Firebase Storage**: Dosya depolama (resimler, PDF'ler)
- **Security Rules**: Rol bazlı erişim kontrolü

### Veri Akışı

```
User Action (UI)
    ↓
State Management (Provider)
    ↓
Firebase Service (auth/firestore/storage)
    ↓
Firebase Backend
    ↓
Security Rules Check
    ↓
Data Response
    ↓
State Update
    ↓
UI Rebuild
```

---

## 3. Firebase Backend Tasarımı

### 3.1 Firestore Koleksiyonları Şeması

#### 📁 `users/{userId}`
Kullanıcı profil bilgileri.

| Alan | Tip | Açıklama |
|------|-----|----------|
| `email` | string | Kullanıcı email adresi |
| `displayName` | string | Görünen ad |
| `photoUrl` | string (nullable) | Profil fotoğrafı URL |
| `createdAt` | timestamp | Hesap oluşturma tarihi |

**Örnek Doküman:**
```json
{
  "email": "ahmet@example.com",
  "displayName": "Ahmet Yılmaz",
  "photoUrl": "https://pbs.twimg.com/profile_images/1967952713062244352/I6TPwyvC.jpg",
  "createdAt": "2025-12-03T10:00:00Z"
}
```

---

#### 📁 `projects/{projectId}`
Proje ana bilgileri.

| Alan | Tip | Açıklama |
|------|-----|----------|
| `name` | string | Proje adı |
| `description` | string | Proje açıklaması |
| `createdBy` | string (userId) | Projeyi oluşturan kullanıcı ID |
| `createdAt` | timestamp | Proje oluşturma tarihi |

**Örnek Doküman:**
```json
{
  "name": "Yeni Konut Projesi",
  "description": "İstanbul Kadıköy'de 50 daireli konut projesi",
  "createdBy": "user123",
  "createdAt": "2025-12-01T09:00:00Z"
}
```

---

#### 📁 `projects/{projectId}/members/{userId}`
Proje üyeleri ve rolleri (subcollection).

| Alan | Tip | Açıklama |
|------|-----|----------|
| `role` | string | Kullanıcı rolü: `admin`, `supervisor`, `worker`, `viewer` |

**Örnek Doküman:**
```json
{
  "role": "supervisor"
}
```

**Erişim Mantığı:**
- Sadece bu koleksiyonda kayıtlı kullanıcılar projeye erişebilir
- Rol, kullanıcının proje içindeki yetkilerini belirler

---

#### 📁 `projects/{projectId}/plans/{planId}`
Proje planları (çizimler, PDF'ler).

| Alan | Tip | Açıklama |
|------|-----|----------|
| `name` | string | Plan adı |
| `fileUrl` | string | Firebase Storage'daki dosya URL |
| `revision` | string | Revizyon numarası (örn: "R01", "R02") |
| `uploadedAt` | timestamp | Yükleme tarihi |

**Örnek Doküman:**
```json
{
  "name": "Zemin Kat Planı",
  "fileUrl": "https://storage.googleapis.com/plans/project123/plan456.pdf",
  "revision": "R03",
  "uploadedAt": "2025-12-02T14:30:00Z"
}
```

---

#### 📁 `projects/{projectId}/tasks/{taskId}`
Proje görevleri (punch list, defect, iş kalemleri).

| Alan | Tip | Açıklama |
|------|-----|----------|
| `title` | string | Görev başlığı |
| `description` | string | Detaylı açıklama |
| `priority` | string | Öncelik: `low`, `medium`, `high`, `critical` |
| `status` | string | Durum: `open`, `inProgress`, `completed`, `verified`, `closed` |
| `createdBy` | string (userId) | Görevi oluşturan kullanıcı |
| `assigneeId` | string (userId, nullable) | Atanan kullanıcı |
| `planId` | string (nullable) | Bağlı plan ID (plan üzerinde pin varsa) |
| `x` | double (nullable) | Plan üzerinde X koordinatı (0.0-1.0 normalize) |
| `y` | double (nullable) | Plan üzerinde Y koordinatı (0.0-1.0 normalize) |
| `photoUrls` | array[string] | Görev fotoğrafları URL listesi |
| `location` | string (nullable) | Konum açıklaması (örn: "Zemin Kat, Oda 101") |
| `dueDate` | timestamp (nullable) | Son tarih |
| `createdAt` | timestamp | Oluşturma tarihi |

**Örnek Doküman:**
```json
{
  "title": "Duvar boyası çatlağı",
  "description": "Salon duvarında 15cm çatlak tespit edildi",
  "priority": "high",
  "status": "open",
  "createdBy": "user123",
  "assigneeId": "user456",
  "planId": "plan789",
  "x": 0.45,
  "y": 0.62,
  "photoUrls": [
    "https://i.pinimg.com/236x/06/af/76/06af76a487e36e2424314f4fa2129250.jpg"
  ],
  "location": "Zemin Kat, Salon",
  "dueDate": "2025-12-10T17:00:00Z",
  "createdAt": "2025-12-03T11:00:00Z"
}
```

---

#### 📁 `documents/{docId}`
Global veya proje bazlı dokümanlar (Notion-like).

| Alan | Tip | Açıklama |
|------|-----|----------|
| `projectId` | string (nullable) | Bağlı proje ID (null ise global doküman) |
| `title` | string | Doküman başlığı |
| `content` | string | Metin içerik (markdown veya plain text) |
| `visibility` | string | Görünürlük: `public`, `private` |
| `createdBy` | string (userId) | Oluşturan kullanıcı |
| `createdAt` | timestamp | Oluşturma tarihi |
| `lastEditedAt` | timestamp | Son düzenleme tarihi |
| `imageUrls` | array[string] | Doküman içindeki resim URL'leri |

**Örnek Doküman:**
```json
{
  "projectId": null,
  "title": "Güvenlik Prosedürleri",
  "content": "# Güvenlik Kuralları\n\n1. Baret zorunludur\n2. Reflektör yelek giyilmelidir",
  "visibility": "public",
  "createdBy": "user123",
  "createdAt": "2025-12-01T08:00:00Z",
  "lastEditedAt": "2025-12-03T10:30:00Z",
  "imageUrls": [
    "https://storage.googleapis.com/documents/doc123/image1.jpg"
  ]
}
```

**Görünürlük Kuralları:**
- **public**: Tüm login kullanıcılar okuyabilir ve düzenleyebilir
- **private**: Sadece `createdBy` kullanıcısı ve admin erişebilir

---

### 3.2 Firebase Storage Yapısı

```
storage/
├── images/
│   ├── documents/
│   │   └── {docId}/
│   │       ├── image1.jpg
│   │       └── image2.jpg
│   └── tasks/
│       └── {taskId}/
│           ├── photo1.jpg
│           └── photo2.jpg
├── plans/
│   └── {projectId}/
│       ├── {planId}.pdf
│       └── {planId}_snapshot.jpg
└── profiles/
    └── {userId}/
        └── avatar.jpg
```

**Yükleme Akışı:**
1. Kullanıcı resim/dosya seçer (ImagePicker)
2. Dosya compress edilir (image compression)
3. Firebase Storage'a yüklenir
4. Download URL alınır
5. Firestore'da ilgili doküman güncellenir

---

### 3.3 Security Rules

#### Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(userId) {
      return request.auth.uid == userId;
    }
    
    function isProjectMember(projectId) {
      return exists(/databases/$(database)/documents/projects/$(projectId)/members/$(request.auth.uid));
    }
    
    function getProjectRole(projectId) {
      return get(/databases/$(database)/documents/projects/$(projectId)/members/$(request.auth.uid)).data.role;
    }
    
    function isAdmin(projectId) {
      return getProjectRole(projectId) == 'admin';
    }
    
    function isSupervisorOrAdmin(projectId) {
      let role = getProjectRole(projectId);
      return role == 'admin' || role == 'supervisor';
    }
    
    // Users collection
    match /users/{userId} {
      allow read: if isAuthenticated();
      allow write: if isOwner(userId);
    }
    
    // Documents collection
    match /documents/{docId} {
      allow read: if isAuthenticated() && (
        resource.data.visibility == 'public' ||
        (resource.data.visibility == 'private' && isOwner(resource.data.createdBy))
      );
      
      allow create: if isAuthenticated();
      
      allow update, delete: if isAuthenticated() && (
        resource.data.visibility == 'public' ||
        (resource.data.visibility == 'private' && isOwner(resource.data.createdBy))
      );
    }
    
    // Projects collection
    match /projects/{projectId} {
      allow read: if isAuthenticated() && isProjectMember(projectId);
      allow create: if isAuthenticated();
      allow update, delete: if isAuthenticated() && isAdmin(projectId);
      
      // Project members subcollection
      match /members/{userId} {
        allow read: if isAuthenticated() && isProjectMember(projectId);
        allow write: if isAuthenticated() && isAdmin(projectId);
      }
      
      // Plans subcollection
      match /plans/{planId} {
        allow read: if isAuthenticated() && isProjectMember(projectId);
        allow create, update: if isAuthenticated() && isSupervisorOrAdmin(projectId);
        allow delete: if isAuthenticated() && isAdmin(projectId);
      }
      
      // Tasks subcollection
      match /tasks/{taskId} {
        allow read: if isAuthenticated() && isProjectMember(projectId);
        allow create: if isAuthenticated() && isProjectMember(projectId);
        
        allow update: if isAuthenticated() && (
          isSupervisorOrAdmin(projectId) ||
          isOwner(resource.data.assigneeId)
        );
        
        allow delete: if isAuthenticated() && isSupervisorOrAdmin(projectId);
      }
    }
  }
}
```

#### Storage Security Rules

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(userId) {
      return request.auth.uid == userId;
    }
    
    // Document images
    match /images/documents/{docId}/{imageId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated();
    }
    
    // Task photos
    match /images/tasks/{taskId}/{photoId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated();
    }
    
    // Plans
    match /plans/{projectId}/{planId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated();
    }
    
    // Profile photos
    match /profiles/{userId}/{imageId} {
      allow read: if isAuthenticated();
      allow write: if isOwner(userId);
    }
  }
}
```

---

## 4. Veri Modelleri Spesifikasyonu

### 4.1 Dart Sınıfları

#### AppUser Model

```dart
class AppUser {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.createdAt,
  });

  factory AppUser.fromFirestore(Map<String, dynamic> data, String id) {
    return AppUser(
      id: id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      photoUrl: data['photoUrl'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
```

---

#### Project Model

```dart
class Project {
  final String id;
  final String name;
  final String description;
  final String createdBy;
  final DateTime createdAt;

  Project({
    required this.id,
    required this.name,
    required this.description,
    required this.createdBy,
    required this.createdAt,
  });

  factory Project.fromFirestore(Map<String, dynamic> data, String id) {
    return Project(
      id: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
```

---

#### Document Model

```dart
enum DocumentVisibility {
  public,
  private;

  String toFirestore() => name;

  static DocumentVisibility fromFirestore(String value) {
    return DocumentVisibility.values.firstWhere(
      (e) => e.name == value,
      orElse: () => DocumentVisibility.private,
    );
  }
}

class DocumentFile {
  final String id;
  final String? projectId;
  final String title;
  final String content;
  final DocumentVisibility visibility;
  final String createdBy;
  final DateTime createdAt;
  final DateTime lastEditedAt;
  final List<String> imageUrls;

  DocumentFile({
    required this.id,
    this.projectId,
    required this.title,
    required this.content,
    required this.visibility,
    required this.createdBy,
    required this.createdAt,
    required this.lastEditedAt,
    this.imageUrls = const [],
  });

  factory DocumentFile.fromFirestore(Map<String, dynamic> data, String id) {
    return DocumentFile(
      id: id,
      projectId: data['projectId'],
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      visibility: DocumentVisibility.fromFirestore(data['visibility'] ?? 'private'),
      createdBy: data['createdBy'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastEditedAt: (data['lastEditedAt'] as Timestamp).toDate(),
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'projectId': projectId,
      'title': title,
      'content': content,
      'visibility': visibility.toFirestore(),
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastEditedAt': Timestamp.fromDate(lastEditedAt),
      'imageUrls': imageUrls,
    };
  }
}
```

---

#### Plan Model

```dart
class PlanDrawing {
  final String id;
  final String projectId;
  final String name;
  final String fileUrl;
  final String revision;
  final DateTime uploadedAt;

  PlanDrawing({
    required this.id,
    required this.projectId,
    required this.name,
    required this.fileUrl,
    required this.revision,
    required this.uploadedAt,
  });

  factory PlanDrawing.fromFirestore(Map<String, dynamic> data, String id) {
    return PlanDrawing(
      id: id,
      projectId: data['projectId'] ?? '',
      name: data['name'] ?? '',
      fileUrl: data['fileUrl'] ?? '',
      revision: data['revision'] ?? 'R01',
      uploadedAt: (data['uploadedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'projectId': projectId,
      'name': name,
      'fileUrl': fileUrl,
      'revision': revision,
      'uploadedAt': Timestamp.fromDate(uploadedAt),
    };
  }
}
```

---

#### Task Model

```dart
enum TaskPriority {
  low,
  medium,
  high,
  critical;

  String toFirestore() => name;

  static TaskPriority fromFirestore(String value) {
    return TaskPriority.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskPriority.medium,
    );
  }

  String get displayName {
    switch (this) {
      case TaskPriority.low:
        return 'Düşük';
      case TaskPriority.medium:
        return 'Orta';
      case TaskPriority.high:
        return 'Yüksek';
      case TaskPriority.critical:
        return 'Kritik';
    }
  }
}

enum TaskStatus {
  open,
  inProgress,
  completed,
  verified,
  closed;

  String toFirestore() => name;

  static TaskStatus fromFirestore(String value) {
    return TaskStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskStatus.open,
    );
  }

  String get displayName {
    switch (this) {
      case TaskStatus.open:
        return 'Açık';
      case TaskStatus.inProgress:
        return 'Devam Ediyor';
      case TaskStatus.completed:
        return 'Tamamlandı';
      case TaskStatus.verified:
        return 'Doğrulandı';
      case TaskStatus.closed:
        return 'Kapatıldı';
    }
  }
}

class Task {
  final String id;
  final String projectId;
  final String? planId;
  final String title;
  final String description;
  final TaskPriority priority;
  final TaskStatus status;
  final String createdBy;
  final String? assigneeId;
  final DateTime createdAt;
  final DateTime? dueDate;
  final List<String> photoUrls;
  final String? location;
  final double? x;
  final double? y;

  Task({
    required this.id,
    required this.projectId,
    this.planId,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    required this.createdBy,
    this.assigneeId,
    required this.createdAt,
    this.dueDate,
    this.photoUrls = const [],
    this.location,
    this.x,
    this.y,
  });

  factory Task.fromFirestore(Map<String, dynamic> data, String id) {
    return Task(
      id: id,
      projectId: data['projectId'] ?? '',
      planId: data['planId'],
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      priority: TaskPriority.fromFirestore(data['priority'] ?? 'medium'),
      status: TaskStatus.fromFirestore(data['status'] ?? 'open'),
      createdBy: data['createdBy'] ?? '',
      assigneeId: data['assigneeId'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      dueDate: data['dueDate'] != null ? (data['dueDate'] as Timestamp).toDate() : null,
      photoUrls: List<String>.from(data['photoUrls'] ?? []),
      location: data['location'],
      x: data['x']?.toDouble(),
      y: data['y']?.toDouble(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'projectId': projectId,
      'planId': planId,
      'title': title,
      'description': description,
      'priority': priority.toFirestore(),
      'status': status.toFirestore(),
      'createdBy': createdBy,
      'assigneeId': assigneeId,
      'createdAt': Timestamp.fromDate(createdAt),
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate!) : null,
      'photoUrls': photoUrls,
      'location': location,
      'x': x,
      'y': y,
    };
  }

  bool get hasPlanPin => planId != null && x != null && y != null;
}
```

---

### 4.2 Enums Özeti

| Enum | Değerler | Açıklama |
|------|----------|----------|
| `DocumentVisibility` | `public`, `private` | Doküman görünürlük seviyesi |
| `TaskPriority` | `low`, `medium`, `high`, `critical` | Görev öncelik seviyesi |
| `TaskStatus` | `open`, `inProgress`, `completed`, `verified`, `closed` | Görev durum akışı |
| `ProjectRole` | `admin`, `supervisor`, `worker`, `viewer` | Proje üye rolleri |

---

## 5. Kimlik Doğrulama ve Yetkilendirme

### 5.1 Authentication Flow

#### Email-Only Authentication
**ÖNEMLİ**: Telefon numarası ile kayıt/giriş arayüzü YOKTUR. Sadece email/password kullanılır.

```dart
// Firebase Auth Service Example
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Register with email
  Future<AppUser?> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      User? user = result.user;
      if (user != null) {
        // Create user document in Firestore
        AppUser appUser = AppUser(
          id: user.uid,
          email: email,
          displayName: displayName,
          photoUrl: null,
          createdAt: DateTime.now(),
        );
        
        await _firestore.collection('users').doc(user.uid).set(appUser.toFirestore());
        return appUser;
      }
      return null;
    } catch (e) {
      print('Register error: $e');
      return null;
    }
  }

  // Sign in with email
  Future<AppUser?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      User? user = result.user;
      if (user != null) {
        DocumentSnapshot doc = await _firestore.collection('users').doc(user.uid).get();
        return AppUser.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Sign in error: $e');
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get current user
  Stream<AppUser?> get currentUser {
    return _auth.authStateChanges().asyncMap((User? user) async {
      if (user != null) {
        DocumentSnapshot doc = await _firestore.collection('users').doc(user.uid).get();
        return AppUser.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    });
  }
}
```

---

### 5.2 Role-Based Authorization

#### Rol Tanımları ve Yetkiler

| Rol | Açıklama | Yetkiler |
|-----|----------|----------|
| **ProjectOwner/Admin** | Proje sahibi veya admin | • Proje oluşturma/silme<br>• Üye davet etme ve rol atama<br>• Plan yükleme ve revizyon yönetimi<br>• Tüm görevleri görüntüleme/düzenleme<br>• Form şablonları oluşturma |
| **Supervisor/Foreman** | Saha sorumlusu/şef | • Görev oluşturma ve atama<br>• Plan üzerinde pin ekleme<br>• Form doldurma<br>• Task board yönetimi<br>• Tüm görevleri görüntüleme |
| **Worker/Subcontractor** | Çalışan/taşeron | • Atanan görevleri görüntüleme/güncelleme<br>• Görevlere fotoğraf/not ekleme<br>• Kendine atanan formları doldurma |
| **Viewer** | Salt okunur görüntüleyici | • Proje içeriğini görüntüleme<br>• Düzenleme/silme yetkisi YOK |

---

#### Rol Kontrolü Örneği

```dart
class PermissionService {
  // Check if user is project admin
  Future<bool> isProjectAdmin(String projectId, String userId) async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('projects')
        .doc(projectId)
        .collection('members')
        .doc(userId)
        .get();
    
    if (!doc.exists) return false;
    return doc.get('role') == 'admin';
  }

  // Check if user can edit task
  Future<bool> canEditTask(Task task, String userId) async {
    // Admin or supervisor can edit any task
    String? role = await getProjectRole(task.projectId, userId);
    if (role == 'admin' || role == 'supervisor') return true;
    
    // Worker can edit assigned tasks
    if (role == 'worker' && task.assigneeId == userId) return true;
    
    return false;
  }

  // Get user's role in project
  Future<String?> getProjectRole(String projectId, String userId) async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('projects')
        .doc(projectId)
        .collection('members')
        .doc(userId)
        .get();
    
    if (!doc.exists) return null;
    return doc.get('role');
  }

  // Check if user can upload plans
  Future<bool> canUploadPlans(String projectId, String userId) async {
    String? role = await getProjectRole(projectId, userId);
    return role == 'admin' || role == 'supervisor';
  }
}
```

---

### 5.3 Document Permissions

#### Public Documents
- **Okuma**: Tüm login kullanıcılar
- **Yazma**: Tüm login kullanıcılar (collaborative editing)
- **Kullanım Senaryosu**: Şirket prosedürleri, güvenlik kuralları, genel bilgiler

#### Private Documents
- **Okuma/Yazma**: Sadece `createdBy` kullanıcısı + admin
- **Kullanım Senaryosu**: Kişisel notlar, taslak dokümanlar, hassas bilgiler

```dart
class DocumentPermissionService {
  Future<bool> canReadDocument(DocumentFile doc, String userId) async {
    if (doc.visibility == DocumentVisibility.public) return true;
    if (doc.createdBy == userId) return true;
    
    // Check if user is admin (global admin check can be added)
    return false;
  }

  Future<bool> canEditDocument(DocumentFile doc, String userId) async {
    if (doc.visibility == DocumentVisibility.public) return true;
    if (doc.createdBy == userId) return true;
    
    return false;
  }
}
```

---

## 6. Temel Özellikler Spesifikasyonu

### 6.1 Document Management (Notion-like)

#### Özellikler
- ✅ Metin + resim içerikli hafif dokümanlar
- ✅ Public/Private görünürlük kontrolü
- ✅ Çoklu resim yükleme (galeri/kamera)
- ✅ Basit rich text editör (opsiyonel)
- ✅ Doküman listesi (public/private toggle)
- ✅ Doküman arama ve filtreleme

#### Kullanıcı Akışı

```
1. DocumentsPage açılır
   ├─ Toggle: [Public] / [Benim Dokümanlarım]
   └─ Liste: Doküman kartları (başlık, oluşturan, ikon)

2. Yeni Doküman butonu (+)
   └─ DocumentEditorPage açılır

3. DocumentEditorPage
   ├─ TextField: Başlık
   ├─ TextField: İçerik (multiline)
   ├─ Image Grid: Yüklenen resimler
   ├─ IconButton: Resim ekle (galeri/kamera)
   └─ Switch: Public/Private

4. Kaydet butonu
   ├─ Resimler Storage'a yüklenir
   ├─ URL'ler alınır
   └─ Firestore'a doküman kaydedilir
```

#### UI Bileşenleri

```dart
// Document List Item Widget
class DocumentListItem extends StatelessWidget {
  final DocumentFile document;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        document.visibility == DocumentVisibility.public
            ? Icons.public
            : Icons.lock,
        color: Colors.grey,
      ),
      title: Text(
        document.title,
        style: TextStyle(color: Colors.white),
      ),
      subtitle: Text(
        'Oluşturan: ${document.createdBy}',
        style: TextStyle(color: Colors.grey),
      ),
      trailing: Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}
```

---

### 6.2 Project Management

#### Özellikler
- ✅ Proje oluşturma (ad, açıklama)
- ✅ Üye davet sistemi (email ile)
- ✅ Rol atama (admin, supervisor, worker, viewer)
- ✅ Proje listesi
- ✅ Proje detay sayfası (üyeler, roller)
- ✅ Proje seçimi (global state)

#### Kullanıcı Akışı

```
1. ProjectsPage açılır
   └─ Liste: Kullanıcının üyesi olduğu projeler

2. Yeni Proje butonu (+)
   └─ CreateProjectPage açılır
       ├─ TextField: Proje adı
       ├─ TextField: Açıklama
       └─ Oluştur butonu

3. Proje kartına tıklama
   └─ ProjectDetailPage açılır
       ├─ Proje bilgileri
       ├─ Üye listesi (ad, rol)
       └─ Üye ekle butonu (admin için)

4. Üye ekle (admin)
   └─ AddMemberDialog
       ├─ TextField: Email
       ├─ Dropdown: Rol seçimi
       └─ Davet et butonu
```

---

### 6.3 Task Management

#### Özellikler
- ✅ Görev oluşturma (başlık, açıklama, öncelik, durum, atanan, son tarih)
- ✅ Kanban board (status sütunları)
- ✅ Liste görünümü (filtreler)
- ✅ Plan görünümü (pin'ler)
- ✅ Görev detay sayfası
- ✅ Fotoğraf ekleme
- ✅ Durum güncelleme
- ✅ Atama değiştirme

#### Görünümler

##### 1. Kanban Board View

```
┌─────────────────────────────────────────────────────────┐
│  [Proje Seçici ▼]  [Filtreler]                         │
├─────────────────────────────────────────────────────────┤
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐│
│  │  Açık    │  │ Devam    │  │Tamamlandı│  │ Kapatıldı││
│  ├──────────┤  ├──────────┤  ├──────────┤  ├──────────┤│
│  │ Task 1   │  │ Task 3   │  │ Task 5   │  │ Task 7   ││
│  │ [High]   │  │ [Medium] │  │ [Low]    │  │ [High]   ││
│  ├──────────┤  ├──────────┤  └──────────┘  └──────────┘│
│  │ Task 2   │  │ Task 4   │                             │
│  │ [Critical]│  │ [High]   │                             │
│  └──────────┘  └──────────┘                             │
└─────────────────────────────────────────────────────────┘
```

##### 2. List View

```
┌─────────────────────────────────────────────────────────┐
│  [Proje ▼] [Atanan ▼] [Öncelik ▼] [Son Tarih ▼]       │
├─────────────────────────────────────────────────────────┤
│  ☐ Duvar boyası çatlağı                    [Yüksek]    │
│     Atanan: Ahmet Yılmaz  |  Son: 10.12.2025           │
├─────────────────────────────────────────────────────────┤
│  ☐ Elektrik panosu kontrolü                [Kritik]    │
│     Atanan: Mehmet Demir  |  Son: 05.12.2025           │
└─────────────────────────────────────────────────────────┘
```

##### 3. Plan View (Pin'ler)

```
┌─────────────────────────────────────────────────────────┐
│  [Plan: Zemin Kat Planı - R03]                         │
├─────────────────────────────────────────────────────────┤
│                                                         │
│         [Plan Resmi]                                    │
│            📍 (Task 1)                                  │
│                                                         │
│                      📍 (Task 2)                        │
│                                                         │
│  [FAB: + Yeni Görev]                                   │
└─────────────────────────────────────────────────────────┘
```

#### Görev Oluşturma Akışı

```dart
// Create Task Flow
class CreateTaskPage extends StatefulWidget {
  final String projectId;
  final String? planId;
  final double? x;
  final double? y;

  @override
  _CreateTaskPageState createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends State<CreateTaskPage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  TaskPriority _priority = TaskPriority.medium;
  TaskStatus _status = TaskStatus.open;
  String? _assigneeId;
  DateTime? _dueDate;
  List<String> _photoUrls = [];

  Future<void> _createTask() async {
    Task task = Task(
      id: '', // Firestore will generate
      projectId: widget.projectId,
      planId: widget.planId,
      title: _titleController.text,
      description: _descriptionController.text,
      priority: _priority,
      status: _status,
      createdBy: FirebaseAuth.instance.currentUser!.uid,
      assigneeId: _assigneeId,
      createdAt: DateTime.now(),
      dueDate: _dueDate,
      photoUrls: _photoUrls,
      x: widget.x,
      y: widget.y,
    );

    await FirebaseFirestore.instance
        .collection('projects')
        .doc(widget.projectId)
        .collection('tasks')
        .add(task.toFirestore());

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Yeni Görev'),
        actions: [
          IconButton(
            icon: Icon(Icons.check),
            onPressed: _createTask,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Başlık',
                labelStyle: TextStyle(color: Colors.grey),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              style: TextStyle(color: Colors.white),
              maxLines: 5,
              decoration: InputDecoration(
                labelText: 'Açıklama',
                labelStyle: TextStyle(color: Colors.grey),
              ),
            ),
            // Priority, Status, Assignee, Due Date, Photos...
          ],
        ),
      ),
    );
  }
}
```

---

### 6.4 Plan Management

#### Özellikler
- ✅ PDF/resim yükleme
- ✅ Revizyon takibi (R01, R02, R03...)
- ✅ Plan listesi
- ✅ İnteraktif plan görüntüleyici (zoom, pan)
- ✅ Görev pin'leme (x/y koordinatları)
- ✅ Pin'e tıklayınca görev detayı

#### Plan Viewer Implementasyonu

```dart
class PlanViewerPage extends StatefulWidget {
  final PlanDrawing plan;
  final List<Task> tasks;

  @override
  _PlanViewerPageState createState() => _PlanViewerPageState();
}

class _PlanViewerPageState extends State<PlanViewerPage> {
  final TransformationController _transformationController = TransformationController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('${widget.plan.name} - ${widget.plan.revision}'),
      ),
      body: InteractiveViewer(
        transformationController: _transformationController,
        minScale: 0.5,
        maxScale: 4.0,
        child: Stack(
          children: [
            // Plan image
            Image.network(
              widget.plan.fileUrl,
              fit: BoxFit.contain,
            ),
            
            // Task pins
            ...widget.tasks.where((task) => task.hasPlanPin).map((task) {
              return Positioned(
                left: task.x! * MediaQuery.of(context).size.width,
                top: task.y! * MediaQuery.of(context).size.height,
                child: GestureDetector(
                  onTap: () => _showTaskDetail(task),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: _getPriorityColor(task.priority),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        '${widget.tasks.indexOf(task) + 1}',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        child: Icon(Icons.add, color: Colors.black),
        onPressed: () => _createTaskOnPlan(),
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return Colors.grey;
      case TaskPriority.medium:
        return Colors.grey[700]!;
      case TaskPriority.high:
        return Colors.grey[400]!;
      case TaskPriority.critical:
        return Colors.white;
    }
  }

  void _showTaskDetail(Task task) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      builder: (context) => TaskDetailSheet(task: task),
    );
  }

  void _createTaskOnPlan() {
    // Show dialog to place pin on plan
    // User taps on plan to set x/y coordinates
    // Navigate to CreateTaskPage with coordinates
  }
}
```

---

## 7. UI/UX Tasarım Kılavuzu

### 7.1 Tema: Siyah-Beyaz Minimalist

#### Renk Paleti

| Kullanım | Renk | Hex Code |
|----------|------|----------|
| **Arka Plan** | Siyah | `#000000` |
| **Birincil Metin** | Beyaz | `#FFFFFF` |
| **İkincil Metin** | Açık Gri | `#BDBDBD` |
| **Vurgu/Border** | Orta Gri | `#757575` |
| **Disabled** | Koyu Gri | `#424242` |
| **Card Background** | Çok Koyu Gri | `#121212` |

#### Flutter Theme Konfigürasyonu

```dart
class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.black,
      primaryColor: Colors.white,
      
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
      ),
      
      cardTheme: CardTheme(
        color: Color(0xFF121212),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      
      textTheme: TextTheme(
        displayLarge: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
        displayMedium: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        bodyLarge: TextStyle(color: Colors.white, fontSize: 16),
        bodyMedium: TextStyle(color: Colors.white, fontSize: 14),
        bodySmall: TextStyle(color: Colors.grey, fontSize: 12),
      ),
      
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFF1E1E1E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[700]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.white, width: 2),
        ),
        labelStyle: TextStyle(color: Colors.grey),
        hintStyle: TextStyle(color: Colors.grey[600]),
      ),
      
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),
      
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
    );
  }
}
```

---

### 7.2 Navigation Yapısı

#### BottomNavigationBar

```dart
class MainShell extends StatefulWidget {
  @override
  _MainShellState createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    ProjectsPage(),
    DocumentsPage(),
    TasksPage(),
    PlansPage(),
    MorePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.folder),
            label: 'Projeler',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: 'Dokümanlar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task),
            label: 'Görevler',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Planlar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.more_horiz),
            label: 'Daha Fazla',
          ),
        ],
      ),
    );
  }
}
```

---

### 7.3 Sayfa Layoutları

#### DocumentsPage

```dart
class DocumentsPage extends StatefulWidget {
  @override
  _DocumentsPageState createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  bool _showPublic = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Dokümanlar'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DocumentEditorPage()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Toggle: Public / Private
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => _showPublic = true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _showPublic ? Colors.white : Colors.grey[800],
                      foregroundColor: _showPublic ? Colors.black : Colors.white,
                    ),
                    child: Text('Public'),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => _showPublic = false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !_showPublic ? Colors.white : Colors.grey[800],
                      foregroundColor: !_showPublic ? Colors.black : Colors.white,
                    ),
                    child: Text('Benim'),
                  ),
                ),
              ],
            ),
          ),
          
          // Document List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _getDocumentsStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }
                
                List<DocumentFile> documents = snapshot.data!.docs
                    .map((doc) => DocumentFile.fromFirestore(
                          doc.data() as Map<String, dynamic>,
                          doc.id,
                        ))
                    .toList();
                
                return ListView.builder(
                  itemCount: documents.length,
                  itemBuilder: (context, index) {
                    return DocumentListItem(
                      document: documents[index],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DocumentEditorPage(document: documents[index]),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Stream<QuerySnapshot> _getDocumentsStream() {
    String userId = FirebaseAuth.instance.currentUser!.uid;
    
    if (_showPublic) {
      return FirebaseFirestore.instance
          .collection('documents')
          .where('visibility', isEqualTo: 'public')
          .orderBy('lastEditedAt', descending: true)
          .snapshots();
    } else {
      return FirebaseFirestore.instance
          .collection('documents')
          .where('createdBy', isEqualTo: userId)
          .orderBy('lastEditedAt', descending: true)
          .snapshots();
    }
  }
}
```

---

#### DocumentEditorPage

```dart
class DocumentEditorPage extends StatefulWidget {
  final DocumentFile? document;

  DocumentEditorPage({this.document});

  @override
  _DocumentEditorPageState createState() => _DocumentEditorPageState();
}

class _DocumentEditorPageState extends State<DocumentEditorPage> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  DocumentVisibility _visibility = DocumentVisibility.public;
  List<String> _imageUrls = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.document != null) {
      _titleController.text = widget.document!.title;
      _contentController.text = widget.document!.content;
      _visibility = widget.document!.visibility;
      _imageUrls = List.from(widget.document!.imageUrls);
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      setState(() => _isLoading = true);
      
      // Upload to Firebase Storage
      String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      String docId = widget.document?.id ?? 'temp_${DateTime.now().millisecondsSinceEpoch}';
      Reference ref = FirebaseStorage.instance
          .ref()
          .child('images/documents/$docId/$fileName');
      
      await ref.putFile(File(image.path));
      String downloadUrl = await ref.getDownloadURL();
      
      setState(() {
        _imageUrls.add(downloadUrl);
        _isLoading = false;
      });
    }
  }

  Future<void> _saveDocument() async {
    setState(() => _isLoading = true);
    
    String userId = FirebaseAuth.instance.currentUser!.uid;
    DateTime now = DateTime.now();
    
    DocumentFile doc = DocumentFile(
      id: widget.document?.id ?? '',
      projectId: null,
      title: _titleController.text,
      content: _contentController.text,
      visibility: _visibility,
      createdBy: widget.document?.createdBy ?? userId,
      createdAt: widget.document?.createdAt ?? now,
      lastEditedAt: now,
      imageUrls: _imageUrls,
    );
    
    if (widget.document == null) {
      await FirebaseFirestore.instance
          .collection('documents')
          .add(doc.toFirestore());
    } else {
      await FirebaseFirestore.instance
          .collection('documents')
          .doc(widget.document!.id)
          .update(doc.toFirestore());
    }
    
    setState(() => _isLoading = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.document == null ? 'Yeni Doküman' : 'Düzenle'),
        actions: [
          IconButton(
            icon: Icon(Icons.check),
            onPressed: _isLoading ? null : _saveDocument,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  TextField(
                    controller: _titleController,
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      hintText: 'Başlık',
                      border: InputBorder.none,
                    ),
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Content
                  TextField(
                    controller: _contentController,
                    style: TextStyle(color: Colors.white, fontSize: 16),
                    maxLines: null,
                    decoration: InputDecoration(
                      hintText: 'İçerik yazın...',
                      border: InputBorder.none,
                    ),
                  ),
                  
                  SizedBox(height: 24),
                  
                  // Images
                  if (_imageUrls.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _imageUrls.map((url) {
                        return Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                url,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() => _imageUrls.remove(url));
                                },
                                child: Container(
                                  padding: EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.7),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.close, color: Colors.white, size: 16),
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  
                  SizedBox(height: 16),
                  
                  // Add Image Button
                  OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: Icon(Icons.image, color: Colors.white),
                    label: Text('Resim Ekle', style: TextStyle(color: Colors.white)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey),
                    ),
                  ),
                  
                  SizedBox(height: 24),
                  
                  // Visibility Switch
                  Row(
                    children: [
                      Icon(
                        _visibility == DocumentVisibility.public ? Icons.public : Icons.lock,
                        color: Colors.grey,
                      ),
                      SizedBox(width: 8),
                      Text(
                        _visibility == DocumentVisibility.public ? 'Public' : 'Private',
                        style: TextStyle(color: Colors.white),
                      ),
                      Spacer(),
                      Switch(
                        value: _visibility == DocumentVisibility.public,
                        onChanged: (value) {
                          setState(() {
                            _visibility = value ? DocumentVisibility.public : DocumentVisibility.private;
                          });
                        },
                        activeColor: Colors.white,
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
```

---

#### TasksPage (Kanban Board)

```dart
class TasksPage extends StatefulWidget {
  @override
  _TasksPageState createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  String? _selectedProjectId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Görevler'),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: () {
              // Show filter dialog
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Project Selector
          Padding(
            padding: EdgeInsets.all(16),
            child: StreamBuilder<QuerySnapshot>(
              stream: _getUserProjectsStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return SizedBox();
                
                List<Project> projects = snapshot.data!.docs
                    .map((doc) => Project.fromFirestore(
                          doc.data() as Map<String, dynamic>,
                          doc.id,
                        ))
                    .toList();
                
                return DropdownButton<String>(
                  value: _selectedProjectId,
                  hint: Text('Proje Seçin', style: TextStyle(color: Colors.grey)),
                  isExpanded: true,
                  dropdownColor: Colors.grey[900],
                  style: TextStyle(color: Colors.white),
                  items: projects.map((project) {
                    return DropdownMenuItem(
                      value: project.id,
                      child: Text(project.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedProjectId = value);
                  },
                );
              },
            ),
          ),
          
          // Kanban Board
          if (_selectedProjectId != null)
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('projects')
                    .doc(_selectedProjectId)
                    .collection('tasks')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(child: CircularProgressIndicator());
                  }
                  
                  List<Task> tasks = snapshot.data!.docs
                      .map((doc) => Task.fromFirestore(
                            doc.data() as Map<String, dynamic>,
                            doc.id,
                          ))
                      .toList();
                  
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: TaskStatus.values.map((status) {
                        List<Task> statusTasks = tasks.where((t) => t.status == status).toList();
                        return KanbanColumn(
                          status: status,
                          tasks: statusTasks,
                          projectId: _selectedProjectId!,
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      floatingActionButton: _selectedProjectId != null
          ? FloatingActionButton(
              child: Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateTaskPage(projectId: _selectedProjectId!),
                  ),
                );
              },
            )
          : null,
    );
  }

  Stream<QuerySnapshot> _getUserProjectsStream() {
    String userId = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collectionGroup('members')
        .where(FieldPath.documentId, isEqualTo: userId)
        .snapshots()
        .asyncMap((snapshot) async {
      List<String> projectIds = snapshot.docs
          .map((doc) => doc.reference.parent.parent!.id)
          .toList();
      
      if (projectIds.isEmpty) return FirebaseFirestore.instance.collection('projects').limit(0).get();
      
      return FirebaseFirestore.instance
          .collection('projects')
          .where(FieldPath.documentId, whereIn: projectIds)
          .get();
    });
  }
}

class KanbanColumn extends StatelessWidget {
  final TaskStatus status;
  final List<Task> tasks;
  final String projectId;

  KanbanColumn({
    required this.status,
    required this.tasks,
    required this.projectId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      margin: EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Column Header
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Text(
                  status.displayName,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${tasks.length}',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          
          SizedBox(height: 8),
          
          // Task Cards
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                return TaskCard(task: tasks[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class TaskCard extends StatelessWidget {
  final Task task;

  TaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TaskDetailPage(task: task),
            ),
          );
        },
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                task.title,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              
              SizedBox(height: 8),
              
              // Priority Badge
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getPriorityColor(task.priority),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  task.priority.displayName,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              
              SizedBox(height: 8),
              
              // Due Date
              if (task.dueDate != null)
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                    SizedBox(width: 4),
                    Text(
                      '${task.dueDate!.day}.${task.dueDate!.month}.${task.dueDate!.year}',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              
              // Photo Count
              if (task.photoUrls.isNotEmpty)
                Row(
                  children: [
                    Icon(Icons.photo, size: 12, color: Colors.grey),
                    SizedBox(width: 4),
                    Text(
                      '${task.photoUrls.length}',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return Colors.grey[600]!;
      case TaskPriority.medium:
        return Colors.grey[400]!;
      case TaskPriority.high:
        return Colors.grey[300]!;
      case TaskPriority.critical:
        return Colors.white;
    }
  }
}
```

---

## 8. Aşama Aşama Uygulama Yol Haritası

### Phase 1: Foundation (Temel - 2 hafta)

#### Hedefler
- ✅ Firebase projesi kurulumu
- ✅ Authentication (login/register)
- ✅ App shell ve navigation
- ✅ Tema kurulumu
- ✅ Document management (tam CRUD)
- ✅ Basit user profile

#### Görevler

| # | Görev | Açıklama | Tahmini Süre |
|---|-------|----------|--------------|
| 1.1 | Firebase Setup | Firebase projesi oluştur, Auth/Firestore/Storage aktif et | 2 saat |
| 1.2 | Flutter Project Init | Flutter projesi oluştur, dependencies ekle | 1 saat |
| 1.3 | Firebase Config | `google-services.json` ekle, Firebase init | 1 saat |
| 1.4 | Auth Service | `AuthService` sınıfı: register, login, logout | 3 saat |
| 1.5 | Login/Register UI | `LoginPage`, `RegisterPage` tasarımı | 4 saat |
| 1.6 | App Theme | `AppTheme` sınıfı, dark theme konfigürasyonu | 2 saat |
| 1.7 | Main Shell | `BottomNavigationBar` ile ana navigasyon | 3 saat |
| 1.8 | Document Model | `DocumentFile` model sınıfı | 1 saat |
| 1.9 | Document Service | Firestore CRUD operasyonları | 3 saat |
| 1.10 | DocumentsPage | Liste görünümü, public/private toggle | 4 saat |
| 1.11 | DocumentEditorPage | Başlık, içerik, resim yükleme, visibility | 6 saat |
| 1.12 | Image Upload | ImagePicker + Storage upload | 3 saat |
| 1.13 | User Profile | Basit profil sayfası (ad, email, fotoğraf) | 2 saat |

**Toplam**: ~35 saat (1 hafta full-time)

---

### Phase 2: Projects (Projeler - 1.5 hafta)

#### Hedefler
- ✅ Project CRUD
- ✅ Member management
- ✅ Role assignment
- ✅ Project selection
- ✅ Project-scoped navigation

#### Görevler

| # | Görev | Açıklama | Tahmini Süre |
|---|-------|----------|--------------|
| 2.1 | Project Model | `Project` model sınıfı | 1 saat |
| 2.2 | Project Service | Firestore CRUD, member management | 4 saat |
| 2.3 | ProjectsPage | Proje listesi UI | 3 saat |
| 2.4 | CreateProjectPage | Yeni proje oluşturma formu | 3 saat |
| 2.5 | ProjectDetailPage | Proje detayları, üye listesi | 4 saat |
| 2.6 | AddMemberDialog | Email ile üye davet, rol seçimi | 3 saat |
| 2.7 | Role Management | Rol bazlı UI kontrolü | 3 saat |
| 2.8 | Project Selector | Global state ile proje seçimi | 2 saat |
| 2.9 | Security Rules | Firestore rules: projects, members | 3 saat |
| 2.10 | Testing | Proje oluşturma, üye ekleme testleri | 2 saat |

**Toplam**: ~28 saat

---

### Phase 3: Tasks (Görevler - 2 hafta)

#### Hedefler
- ✅ Task model ve CRUD
- ✅ Kanban board view
- ✅ List view with filters
- ✅ Task detail page
- ✅ Photo attachments
- ✅ Assignee ve status management

#### Görevler

| # | Görev | Açıklama | Tahmini Süre |
|---|-------|----------|--------------|
| 3.1 | Task Model | `Task` model, enums (Priority, Status) | 2 saat |
| 3.2 | Task Service | Firestore CRUD operasyonları | 4 saat |
| 3.3 | TasksPage Shell | Proje seçici, filtre butonları | 2 saat |
| 3.4 | Kanban Board | Yatay scrollable sütunlar | 6 saat |
| 3.5 | KanbanColumn Widget | Status bazlı sütun | 3 saat |
| 3.6 | TaskCard Widget | Görev kartı tasarımı | 3 saat |
| 3.7 | CreateTaskPage | Yeni görev formu | 5 saat |
| 3.8 | TaskDetailPage | Görev detayları, düzenleme | 5 saat |
| 3.9 | Photo Upload | Task'a fotoğraf ekleme | 3 saat |
| 3.10 | Assignee Picker | Proje üyelerinden atama seçimi | 3 saat |
| 3.11 | Status Update | Durum değiştirme UI | 2 saat |
| 3.12 | Filters | Assignee, priority, due date filtreleri | 4 saat |
| 3.13 | Security Rules | Task erişim kuralları | 2 saat |
| 3.14 | Testing | Task CRUD, Kanban testleri | 3 saat |

**Toplam**: ~47 saat (1.5 hafta)

---

### Phase 4: Plans (Planlar - 2 hafta)

#### Hedefler
- ✅ Plan upload ve storage
- ✅ Plan list
- ✅ Interactive plan viewer
- ✅ Pin placement (x/y coordinates)
- ✅ Link tasks to plan pins
- ✅ Pin tap interaction

#### Görevler

| # | Görev | Açıklama | Tahmini Süre |
|---|-------|----------|--------------|
| 4.1 | Plan Model | `PlanDrawing` model sınıfı | 1 saat |
| 4.2 | Plan Service | Firestore CRUD, Storage upload | 4 saat |
| 4.3 | PlansPage | Plan listesi UI | 3 saat |
| 4.4 | UploadPlanPage | PDF/resim yükleme, revizyon | 4 saat |
| 4.5 | PlanViewerPage Shell | AppBar, FAB | 2 saat |
| 4.6 | InteractiveViewer | Zoom, pan implementasyonu | 4 saat |
| 4.7 | Plan Image Display | Network image loading | 2 saat |
| 4.8 | Task Pins Overlay | Stack ile pin'leri gösterme | 5 saat |
| 4.9 | Pin Placement | Tap to place pin, koordinat kaydetme | 5 saat |
| 4.10 | Pin Tap Interaction | BottomSheet ile task detayı | 3 saat |
| 4.11 | Link Task to Plan | Task oluştururken planId, x, y kaydetme | 3 saat |
| 4.12 | Pin Styling | Priority bazlı renklendirme | 2 saat |
| 4.13 | Security Rules | Plan erişim kuralları | 2 saat |
| 4.14 | Testing | Plan upload, pin placement testleri | 3 saat |

**Toplam**: ~43 saat (1.5 hafta)

---

### Phase 5: Forms/Checklists (Gelecek - 2+ hafta)

#### Hedefler
- ✅ Form templates
- ✅ Field types (text, number, date, checkbox, photo)
- ✅ Form entries
- ✅ Daily reports
- ✅ Safety checklists
- ✅ Inspections

#### Görevler

| # | Görev | Açıklama | Tahmini Süre |
|---|-------|----------|--------------|
| 5.1 | Form Models | `FormTemplate`, `FormFieldDefinition`, `FormEntry` | 3 saat |
| 5.2 | Form Service | Firestore CRUD | 4 saat |
| 5.3 | FormTemplatesPage | Şablon listesi | 3 saat |
| 5.4 | CreateFormTemplatePage | Şablon oluşturma, field ekleme | 6 saat |
| 5.5 | FormFieldBuilder | Dynamic field rendering | 5 saat |
| 5.6 | FormEntryPage | Form doldurma UI | 5 saat |
| 5.7 | FormEntriesPage | Doldurulmuş formlar listesi | 3 saat |
| 5.8 | Daily Report Template | Hazır şablon | 2 saat |
| 5.9 | Safety Checklist Template | Hazır şablon | 2 saat |
| 5.10 | Inspection Template | Hazır şablon | 2 saat |
| 5.11 | Security Rules | Form erişim kuralları | 2 saat |
| 5.12 | Testing | Form CRUD, entry testleri | 3 saat |

**Toplam**: ~40 saat

---

### Toplam Geliştirme Süresi
- **Phase 1**: 35 saat (1 hafta)
- **Phase 2**: 28 saat (1 hafta)
- **Phase 3**: 47 saat (1.5 hafta)
- **Phase 4**: 43 saat (1.5 hafta)
- **Phase 5**: 40 saat (1.5 hafta)

**MVP (Phase 1-4)**: ~153 saat (~4-5 hafta full-time)
**Tam Özellikli (Phase 1-5)**: ~193 saat (~6-7 hafta full-time)

---

## 9. Kurulum Talimatları

### 9.1 Firebase Projesi Oluşturma

#### Adım 1: Firebase Console
1. [Firebase Console](https://console.firebase.google.com/) adresine git
2. "Add project" butonuna tıkla
3. Proje adı: `lavarnesite` (veya istediğin ad)
4. Google Analytics: İsteğe bağlı (önerilir)
5. Projeyi oluştur

#### Adım 2: Authentication Aktif Et
1. Sol menüden **Build > Authentication** seç
2. "Get started" butonuna tıkla
3. **Sign-in method** sekmesine git
4. **Email/Password** seçeneğini aktif et
5. **Enable** toggle'ını aç, kaydet

#### Adım 3: Firestore Database Oluştur
1. Sol menüden **Build > Firestore Database** seç
2. "Create database" butonuna tıkla
3. **Start in production mode** seç (security rules sonra eklenecek)
4. Location: `eur3 (europe-west)` (veya yakın lokasyon)
5. Enable

#### Adım 4: Storage Aktif Et
1. Sol menüden **Build > Storage** seç
2. "Get started" butonuna tıkla
3. **Start in production mode** seç
4. Location: Firestore ile aynı
5. Done

---

### 9.2 Flutter Projesi Kurulumu

#### Adım 1: Flutter Projesi Oluştur

```bash
flutter create lavarnesite
cd lavarnesite
```

#### Adım 2: Dependencies Ekle

`pubspec.yaml` dosyasını düzenle:

```yaml
name: lavarnesite
description: Saha yönetimi uygulaması
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  
  # Firebase
  firebase_core: ^2.24.2
  firebase_auth: ^4.16.0
  cloud_firestore: ^4.14.0
  firebase_storage: ^11.6.0
  
  # State Management
  provider: ^6.1.1
  
  # Image Handling
  image_picker: ^1.0.7
  image: ^4.1.7
  
  # UI
  intl: ^0.18.1
  
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_launchers: ^0.13.1

flutter:
  uses-material-design: true
```

#### Adım 3: Dependencies Yükle

```bash
flutter pub get
```

---

### 9.3 Firebase Konfigürasyonu

#### Android Konfigürasyonu

1. **Firebase Console'da Android App Ekle**
   - Project Overview > Add app > Android
   - Android package name: `com.example.lavarnesite` (veya kendi package name'in)
   - App nickname: `Lavarnesite Android`
   - Register app

2. **google-services.json İndir**
   - İndirilen `google-services.json` dosyasını `android/app/` klasörüne kopyala

3. **build.gradle Düzenle**

`android/build.gradle`:
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

`android/app/build.gradle`:
```gradle
plugins {
    id "com.android.application"
    id "kotlin-android"
    id "dev.flutter.flutter-gradle-plugin"
    id "com.google.gms.google-services"  // Bu satırı ekle
}

android {
    compileSdkVersion 34
    
    defaultConfig {
        applicationId "com.example.lavarnesite"
        minSdkVersion 21
        targetSdkVersion 34
        multiDexEnabled true
    }
}
```

4. **AndroidManifest.xml Düzenle**

`android/app/src/main/AndroidManifest.xml`:
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.CAMERA"/>
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
    
    <application
        android:label="Lavarnesite"
        android:icon="@mipmap/ic_launcher">
        <!-- ... -->
    </application>
</manifest>
```

---

#### iOS Konfigürasyonu (Gelecek)

1. **Firebase Console'da iOS App Ekle**
   - Project Overview > Add app > iOS
   - iOS bundle ID: `com.example.lavarnesite`
   - Register app

2. **GoogleService-Info.plist İndir**
   - İndirilen dosyayı `ios/Runner/` klasörüne ekle (Xcode ile)

3. **Info.plist Düzenle**

`ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>Görevlere fotoğraf eklemek için kamera erişimi gerekli</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Görevlere fotoğraf eklemek için galeri erişimi gerekli</string>
```

---

### 9.4 Firebase Initialization

`lib/main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lavarnesite',
      theme: AppTheme.darkTheme,
      home: AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: AuthService().currentUser,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasData) {
          return MainShell();
        }
        
        return LoginPage();
      },
    );
  }
}
```

---

### 9.5 Firestore Security Rules Deployment

Firebase Console > Firestore Database > Rules sekmesine git ve aşağıdaki kuralları yapıştır:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(userId) {
      return request.auth.uid == userId;
    }
    
    function isProjectMember(projectId) {
      return exists(/databases/$(database)/documents/projects/$(projectId)/members/$(request.auth.uid));
    }
    
    function getProjectRole(projectId) {
      return get(/databases/$(database)/documents/projects/$(projectId)/members/$(request.auth.uid)).data.role;
    }
    
    function isAdmin(projectId) {
      return getProjectRole(projectId) == 'admin';
    }
    
    function isSupervisorOrAdmin(projectId) {
      let role = getProjectRole(projectId);
      return role == 'admin' || role == 'supervisor';
    }
    
    match /users/{userId} {
      allow read: if isAuthenticated();
      allow write: if isOwner(userId);
    }
    
    match /documents/{docId} {
      allow read: if isAuthenticated() && (
        resource.data.visibility == 'public' ||
        (resource.data.visibility == 'private' && isOwner(resource.data.createdBy))
      );
      
      allow create: if isAuthenticated();
      
      allow update, delete: if isAuthenticated() && (
        resource.data.visibility == 'public' ||
        (resource.data.visibility == 'private' && isOwner(resource.data.createdBy))
      );
    }
    
    match /projects/{projectId} {
      allow read: if isAuthenticated() && isProjectMember(projectId);
      allow create: if isAuthenticated();
      allow update, delete: if isAuthenticated() && isAdmin(projectId);
      
      match /members/{userId} {
        allow read: if isAuthenticated() && isProjectMember(projectId);
        allow write: if isAuthenticated() && isAdmin(projectId);
      }
      
      match /plans/{planId} {
        allow read: if isAuthenticated() && isProjectMember(projectId);
        allow create, update: if isAuthenticated() && isSupervisorOrAdmin(projectId);
        allow delete: if isAuthenticated() && isAdmin(projectId);
      }
      
      match /tasks/{taskId} {
        allow read: if isAuthenticated() && isProjectMember(projectId);
        allow create: if isAuthenticated() && isProjectMember(projectId);
        
        allow update: if isAuthenticated() && (
          isSupervisorOrAdmin(projectId) ||
          isOwner(resource.data.assigneeId)
        );
        
        allow delete: if isAuthenticated() && isSupervisorOrAdmin(projectId);
      }
    }
  }
}
```

**Publish** butonuna tıkla.

---

### 9.6 Storage Security Rules Deployment

Firebase Console > Storage > Rules sekmesine git:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(userId) {
      return request.auth.uid == userId;
    }
    
    match /images/documents/{docId}/{imageId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated();
    }
    
    match /images/tasks/{taskId}/{photoId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated();
    }
    
    match /plans/{projectId}/{planId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated();
    }
    
    match /profiles/{userId}/{imageId} {
      allow read: if isAuthenticated();
      allow write: if isOwner(userId);
    }
  }
}
```

**Publish** butonuna tıkla.

---

### 9.7 İlk Çalıştırma

```bash
# Android emulator veya cihaz bağlı olduğundan emin ol
flutter devices

# Uygulamayı çalıştır
flutter run
```

---

## 10. Cheap Mode Optimizasyon Stratejileri

### 10.1 Firebase Free Tier Limitleri

| Servis | Free Tier Limit | Optimizasyon Stratejisi |
|--------|-----------------|-------------------------|
| **Firestore Reads** | 50,000/gün | • Pagination kullan<br>• Local cache aktif et<br>• Gereksiz query'leri önle |
| **Firestore Writes** | 20,000/gün | • Batch write kullan<br>• Gereksiz update'leri önle |
| **Storage** | 5 GB | • Resimleri compress et<br>• Thumbnail kullan |
| **Storage Download** | 1 GB/gün | • Cache stratejisi<br>• Lazy loading |
| **Authentication** | Unlimited | Limit yok |

---

### 10.2 Firestore Read Optimizasyonu

#### 1. Pagination

```dart
class TaskService {
  static const int PAGE_SIZE = 20;

  Stream<List<Task>> getTasksPaginated(String projectId, {DocumentSnapshot? lastDoc}) {
    Query query = FirebaseFirestore.instance
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .orderBy('createdAt', descending: true)
        .limit(PAGE_SIZE);
    
    if (lastDoc != null) {
      query = query.startAfterDocument(lastDoc);
    }
    
    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Task.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }
}
```

#### 2. Local Cache

```dart
// Firestore cache settings
FirebaseFirestore.instance.settings = Settings(
  persistenceEnabled: true,
  cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
);
```

#### 3. Selective Queries

```dart
// ❌ BAD: Tüm task'ları çek, sonra filtrele
Stream<List<Task>> getAllTasks() {
  return FirebaseFirestore.instance
      .collectionGroup('tasks')
      .snapshots()
      .map((snapshot) => snapshot.docs.map(...).toList());
}

// ✅ GOOD: Sadece gerekli task'ları çek
Stream<List<Task>> getMyTasks(String userId) {
  return FirebaseFirestore.instance
      .collectionGroup('tasks')
      .where('assigneeId', isEqualTo: userId)
      .limit(50)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(...).toList());
}
```

---

### 10.3 Image Compression

```dart
import 'package:image/image.dart' as img;
import 'dart:io';

class ImageCompressionService {
  static Future<File> compressImage(File file) async {
    // Read image
    img.Image? image = img.decodeImage(file.readAsBytesSync());
    if (image == null) return file;
    
    // Resize if too large
    if (image.width > 1920 || image.height > 1920) {
      image = img.copyResize(
        image,
        width: image.width > image.height ? 1920 : null,
        height: image.height > image.width ? 1920 : null,
      );
    }
    
    // Compress
    List<int> compressed = img.encodeJpg(image, quality: 85);
    
    // Save to temp file
    String tempPath = '${file.parent.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';
    File compressedFile = File(tempPath);
    await compressedFile.writeAsBytes(compressed);
    
    return compressedFile;
  }
}

// Usage
Future<String> uploadImage(File imageFile) async {
  // Compress before upload
  File compressedFile = await ImageCompressionService.compressImage(imageFile);
  
  // Upload
  String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
  Reference ref = FirebaseStorage.instance.ref().child('images/$fileName');
  await ref.putFile(compressedFile);
  
  // Clean up temp file
  await compressedFile.delete();
  
  return await ref.getDownloadURL();
}
```

---

### 10.4 Batch Operations

```dart
// ❌ BAD: Her task için ayrı write
Future<void> createMultipleTasks(List<Task> tasks) async {
  for (Task task in tasks) {
    await FirebaseFirestore.instance
        .collection('projects')
        .doc(task.projectId)
        .collection('tasks')
        .add(task.toFirestore());
  }
}

// ✅ GOOD: Batch write
Future<void> createMultipleTasksBatch(List<Task> tasks) async {
  WriteBatch batch = FirebaseFirestore.instance.batch();
  
  for (Task task in tasks) {
    DocumentReference ref = FirebaseFirestore.instance
        .collection('projects')
        .doc(task.projectId)
        .collection('tasks')
        .doc();
    
    batch.set(ref, task.toFirestore());
  }
  
  await batch.commit();
}
```

---

### 10.5 Minimal Dependencies

#### Önerilen Paketler (Minimal)

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # Firebase (zorunlu)
  firebase_core: ^2.24.2
  firebase_auth: ^4.16.0
  cloud_firestore: ^4.14.0
  firebase_storage: ^11.6.0
  
  # State Management (hafif)
  provider: ^6.1.1
  
  # Image (zorunlu)
  image_picker: ^1.0.7
  image: ^4.1.7
  
  # Utility
  intl: ^0.18.1
```

#### Kaçınılması Gereken Paketler

- ❌ `cloud_functions` (pahalı, client-driven flow tercih et)
- ❌ `firebase_analytics` (free tier'da sorun yok ama gereksizse ekleme)
- ❌ Ağır UI kütüphaneleri (flutter_svg, lottie vb. - gereksizse)
- ❌ Ücretli 3rd party servisler (Algolia, Stripe vb. - MVP'de gerek yok)

---

### 10.6 Client-Driven Flows

#### ❌ Cloud Functions (Pahalı)

```javascript
// Cloud Function (ücretli, cold start problemi)
exports.onTaskCreated = functions.firestore
  .document('projects/{projectId}/tasks/{taskId}')
  .onCreate(async (snap, context) => {
    // Send notification
    // Update counters
  });
```

#### ✅ Client-Side Logic (Ücretsiz)

```dart
// Client-side (ücretsiz, anında)
Future<void> createTask(Task task) async {
  // Create task
  await FirebaseFirestore.instance
      .collection('projects')
      .doc(task.projectId)
      .collection('tasks')
      .add(task.toFirestore());
  
  // Update counter (client-side)
  await FirebaseFirestore.instance
      .collection('projects')
      .doc(task.projectId)
      .update({
    'taskCount': FieldValue.increment(1),
  });
  
  // Send notification (client-side, FCM free tier)
  // await NotificationService.sendTaskNotification(task);
}
```

---

### 10.7 Caching Stratejisi

```dart
class CachedDataService {
  static final Map<String, dynamic> _cache = {};
  static final Map<String, DateTime> _cacheTimestamps = {};
  static const Duration CACHE_DURATION = Duration(minutes: 5);

  static Future<T?> getCached<T>(
    String key,
    Future<T> Function() fetchFunction,
  ) async {
    // Check cache
    if (_cache.containsKey(key)) {
      DateTime? timestamp = _cacheTimestamps[key];
      if (timestamp != null && DateTime.now().difference(timestamp) < CACHE_DURATION) {
        return _cache[key] as T;
      }
    }
    
    // Fetch fresh data
    T data = await fetchFunction();
    
    // Update cache
    _cache[key] = data;
    _cacheTimestamps[key] = DateTime.now();
    
    return data;
  }

  static void clearCache() {
    _cache.clear();
    _cacheTimestamps.clear();
  }
}

// Usage
Future<List<Project>> getProjects() async {
  return await CachedDataService.getCached(
    'user_projects',
    () async {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('projects')
          .get();
      return snapshot.docs.map((doc) => Project.fromFirestore(...)).toList();
    },
  ) ?? [];
}
```

---

### 10.8 Lazy Loading

```dart
class LazyImageWidget extends StatefulWidget {
  final String imageUrl;

  @override
  _LazyImageWidgetState createState() => _LazyImageWidgetState();
}

class _LazyImageWidgetState extends State<LazyImageWidget> {
  bool _isVisible = false;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key(widget.imageUrl),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.1 && !_isVisible) {
          setState(() => _isVisible = true);
        }
      },
      child: _isVisible
          ? Image.network(
              widget.imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Center(child: CircularProgressIndicator());
              },
            )
          : Container(
              color: Colors.grey[900],
              child: Center(child: Icon(Icons.image, color: Colors.grey)),
            ),
    );
  }
}
```

---

## 📚 Ek Kaynaklar

### Firebase Dokümantasyonu
- [Firebase Auth](https://firebase.google.com/docs/auth)
- [Cloud Firestore](https://firebase.google.com/docs/firestore)
- [Firebase Storage](https://firebase.google.com/docs/storage)
- [Security Rules](https://firebase.google.com/docs/rules)

### Flutter Dokümantasyonu
- [Flutter Docs](https://docs.flutter.dev/)
- [Provider Package](https://pub.dev/packages/provider)
- [Image Picker](https://pub.dev/packages/image_picker)

### Referans Uygulamalar
- [Fieldwire](https://www.fieldwire.com/)
- [PlanRadar](https://www.planradar.com/)

---

## 🎯 Sonraki Adımlar

1. **Phase 1'i Tamamla**: Document management ile başla
2. **Test Et**: Her özelliği gerçek cihazda test et
3. **Feedback Topla**: Kullanıcılardan geri bildirim al
4. **İtere Et**: Kullanıcı ihtiyaçlarına göre özellik ekle
5. **Optimize Et**: Performance ve maliyet optimizasyonu yap

---

## 📝 Notlar

- **Email-only auth**: Telefon numarası ile kayıt/giriş arayüzü YOK
- **Minimalist tema**: Siyah-beyaz-gri, renkli accent YOK
- **Cheap mode**: Firebase free tier limitlerini aşma
- **MVP öncelikli**: Phase 1-4'ü tamamla, sonra Phase 5'e geç
- **Fieldwire/PlanRadar benzeri**: Plan üzerinde pin'leme, task board, doküman yönetimi

---

**Geliştirici**: Lavarnesite Team  
**Versiyon**: 1.0.0  
**Son Güncelleme**: 3 Aralık 2025  
**Lisans**: Proprietary

---

