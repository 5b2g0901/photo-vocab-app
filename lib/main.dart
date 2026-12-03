import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/firebase_options.dart';
import 'package:flutter_application_1/models/vocab_item.dart';
import 'package:flutter_application_1/screens/camera_screen.dart';
import 'package:flutter_application_1/screens/home_screen.dart';
import 'package:flutter_application_1/screens/login_screen.dart';
import 'package:flutter_application_1/screens/profile_screen.dart';
import 'package:flutter_application_1/widgets/bottom_nav_bar.dart';
import 'package:flutter_application_1/widgets/common_widgets.dart';

// 應用程式進入點：先初始化 Firebase 再啟動應用程式
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const PhotoVocabApp());
}

class PhotoVocabApp extends StatelessWidget {
  const PhotoVocabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Photo Vocab',
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromRGBO(128, 171, 215, 1),
          primary: AppColors.accent,
        ),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

// 登入後的主畫面外框：管理三個分頁切換與底部工具列
class MainShell extends StatefulWidget {
  final String userEmail;

  const MainShell({super.key, required this.userEmail});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0; // 目前選中的底部按鈕索引
  final List<VocabItem> _vocabList = initialVocabList; // 共用單字資料清單

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        vocabList: _vocabList,
        onOpenCameraTab: () => setState(() => _currentIndex = 1),
        onDataChanged: () => setState(() {}),
      ),
      CameraScreen(
        vocabList: _vocabList,
        onDataChanged: () => setState(() {}),
      ),
      ProfileScreen(
        userEmail: widget.userEmail,
        vocabList: _vocabList,
        onOpenCameraTab: () => setState(() => _currentIndex = 1),
        onDataChanged: () => setState(() {}),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}