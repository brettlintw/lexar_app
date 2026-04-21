import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() => runApp(const MaterialApp(
      home: LexarNASManager(),
      debugShowCheckedModeBanner: false,
    ));

class LexarNASManager extends StatefulWidget {
  const LexarNASManager({super.key});
  @override
  State<LexarNASManager> createState() => _LexarNASManagerState();
}

class _LexarNASManagerState extends State<LexarNASManager> {
  String _currentPath = '/';
  String _status = "系統監控：V6.2.3 座標校準中";
  bool _isLoading = false;
  List<FileSystemEntity> _allFiles = [];

  @override
  void initState() {
    super.initState();
    _fetchData('/');
  }

  // --- 核心修正：導航防重疊邏輯 ---
  void _navigateTo(String folderName) {
    // 如果路徑結尾已經是該資料夾，就不重複進入
    if (_currentPath.endsWith('/$folderName/')) return;
    
    String newPath = _currentPath == '/' ? '/$folderName/' : '$_currentPath$folderName/';
    _fetchData(newPath);
  }

  Future<void> _fetchData(String path) async {
    setState(() {
      _currentPath = path;
      _isLoading = true;
      _status = "正在讀取座標：$path";
    });

    await Future.delayed(const Duration(milliseconds: 300));

    // 模擬不同資料夾顯示不同內容 (這能避免看起來像沒反應)
    List<FileSystemEntity> mockData;
    if (path == '/') {
      mockData = [
        FileSystemEntity(name: "2026_業務合約_Brett.pdf", isDirectory: false),
        FileSystemEntity(name: "三峽基地監視器_0421.mp4", isDirectory: false),
        FileSystemEntity(name: "Python_RAG_系統核心", isDirectory: true),
        FileSystemEntity(name: "專案備份_NAS_Config", isDirectory: true),
      ];
    } else {
      mockData = [
        FileSystemEntity(name: "README_核心說明.txt", isDirectory: false),
        FileSystemEntity(name: "main_config.py", isDirectory: false),
        FileSystemEntity(name: "返回上層目錄", isDirectory: true), // 增加一個視覺提示
      ];
    }

    setState(() {
      _allFiles = mockData;
      _status = "座標鎖定：V6.2.3 ACTIVE";
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: const Color(0xFF030303),
      appBar: AppBar(
        title: const Text("K.I.T.T. MOBILE COMMAND", style: TextStyle(letterSpacing: 3, fontSize: 13, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildStatusCard(),
          _buildBreadcrumbs(),
          Expanded(child: _buildGrid(screenWidth)),
          _buildDefenseButton(screenWidth),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1B2A),
        border: Border.all(color: Colors.blueAccent.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          const Icon(Icons.radar, color: Colors.blueAccent, size: 20),
          const SizedBox(width: 15),
          Expanded(child: Text(_status, style: const TextStyle(color: Colors.white, fontSize: 11, overflow: TextOverflow.ellipsis))),
        ],
      ),
    );
  }

  Widget _buildBreadcrumbs() {
    List<String> parts = _currentPath.split('/').where((s) => s.isNotEmpty).toList();
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          IconButton(onPressed: () => _fetchData('/'), icon: const Icon(Icons.home, color: Colors.blueAccent, size: 18), padding: EdgeInsets.zero),
          for (var i = 0; i < parts.length; i++) ...[
            const Icon(Icons.chevron_right, color: Colors.white24, size: 14),
            TextButton(
              onPressed: () => _fetchData('/' + parts.sublist(0, i + 1).join('/') + '/'),
              child: Text(parts[i], style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGrid(double width) {
    if (_isLoading) return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
    return ListView.builder( // 在手機上用 ListView 比 Grid 更容易點擊
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _allFiles.length,
      itemBuilder: (context, i) {
        final item = _allFiles[i];
        return Card(
          color: Colors.white.withOpacity(0.05),
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            onTap: () {
              if (item.isDirectory) {
                if (item.name == "返回上層目錄") {
                  _fetchData('/');
                } else {
                  _navigateTo(item.name);
                }
              }
            },
            leading: Icon(item.isDirectory ? Icons.folder_open : Icons.description_outlined, color: item.isDirectory ? Colors.amber : Colors.blueAccent),
            title: Text(item.name, style: const TextStyle(color: Colors.white, fontSize: 14)),
            trailing: item.isDirectory ? const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 12) : null,
          ),
        );
      },
    );
  }

  Widget _buildDefenseButton(double width) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 10, 20, width < 600 ? 30 : 20),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red[900],
          minimumSize: const Size(double.infinity, 55), // 稍微加大一點，手機好按
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 5,
        ),
        onPressed: () {
          setState(() => _status = "⚠️ 防禦啟動：三峽基地掃描中...");
        },
        icon: const Icon(Icons.security, color: Colors.white),
        label: const Text("啟動三峽基地防禦", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2)),
      ),
    );
  }
}

class FileSystemEntity {
  final String name;
  final bool isDirectory;
  FileSystemEntity({required this.name, required this.isDirectory});
}