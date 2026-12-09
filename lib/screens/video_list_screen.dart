import 'package:flutter/material.dart';
import '../models/video_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/video_card.dart';

class VideoListScreen extends StatefulWidget {
  const VideoListScreen({super.key});

  @override
  State<VideoListScreen> createState() => _VideoListScreenState();
}

class _VideoListScreenState extends State<VideoListScreen> {
  final TextEditingController searchController = TextEditingController();
  String searchText = '';
  String selectedSubject = 'Semua';

  List<LearningVideo> videoList = [
    LearningVideo(
      id: '1',
      title: 'Aljabar Dasar: Operasi dan Persamaan Linear',
      subject: 'Matematika',
      teacherName: 'Budi Santoso',
      duration: '45 menit',
      description:
          'Video pengantar aljabar yang membahas operasi bilangan, variabel, dan cara menyelesaikan persamaan linear satu variabel.',
      topics: [
        'Operasi Bilangan',
        'Variabel dan Konstanta',
        'Persamaan Linear Satu Variabel',
      ],
    ),
    LearningVideo(
      id: '2',
      title: 'Peluang dan Statistik Dasar',
      subject: 'Matematika',
      teacherName: 'Budi Santoso',
      duration: '38 menit',
      description:
          'Video ini menjelaskan konsep peluang kejadian sederhana serta ukuran pemusatan data seperti mean, median, dan modus.',
      topics: ['Ruang Sampel', 'Peluang Kejadian', 'Mean, Median, Modus'],
    ),
    LearningVideo(
      id: '3',
      title: 'Hukum Newton Tentang Gerak',
      subject: 'Fisika',
      teacherName: 'Siti Rahma',
      duration: '50 menit',
      description:
          'Pembahasan tiga hukum Newton beserta contoh penerapannya dalam kehidupan sehari-hari.',
      topics: ['Hukum Newton I', 'Hukum Newton II', 'Hukum Newton III'],
    ),
  ];

  Map<String, List<LearningVideo>> get groupedVideosBySubject {
    Map<String, List<LearningVideo>> result = {};
    for (var video in videoList) {
      if (result.containsKey(video.subject)) {
        result[video.subject]!.add(video);
      } else {
        result[video.subject] = [video];
      }
    }
    return result;
  }

  List<LearningVideo> get filteredVideos {
    List<LearningVideo> result = [];
    String keyword = searchText.toLowerCase();
    for (var video in videoList) {
      bool matchSearch = video.title.toLowerCase().contains(keyword) ||
          video.subject.toLowerCase().contains(keyword);
      bool matchSubject =
          selectedSubject == 'Semua' || video.subject == selectedSubject;
      if (matchSearch && matchSubject) {
        result.add(video);
      }
    }
    return result;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> openDetail(LearningVideo video) async {
    await Navigator.pushNamed(context, '/video-form', arguments: video);
  }

  Future<void> addVideo(String userEmail) async {
    final result = await Navigator.pushNamed(
      context,
      '/video-form',
      arguments: userEmail,
    );
    if (result is LearningVideo) {
      setState(() {
        videoList.add(result);
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Video "${result.title}" berhasil ditambahkan')),
      );
    }
  }

  Future<void> editVideo(LearningVideo video) async {
    final result = await Navigator.pushNamed(
      context,
      '/video-form',
      arguments: {'video': video, 'isEdit': true},
    );
    if (result is LearningVideo) {
      int index = videoList.indexOf(video);
      if (index != -1) {
        setState(() {
          videoList[index] = result;
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Video "${result.title}" berhasil diperbarui'),
          ),
        );
      }
    }
  }

  Future<void> deleteVideo(LearningVideo video) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Video?'),
          content: Text('Video "${video.title}" akan dihapus dari daftar.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      int index = videoList.indexOf(video);
      setState(() {
        videoList.removeAt(index);
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Video "${video.title}" dihapus'),
          action: SnackBarAction(
            label: 'BATAL',
            onPressed: () {
              setState(() {
                videoList.insert(index, video);
              });
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Object? args = ModalRoute.of(context)!.settings.arguments;
    final String userEmail = args is String ? args : 'guru@eduflex.com';

    final Map<String, List<LearningVideo>> grouped = groupedVideosBySubject;
    if (selectedSubject != 'Semua' && !grouped.containsKey(selectedSubject)) {
      selectedSubject = 'Semua';
    }
    final List<LearningVideo> shownVideos = filteredVideos;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Video Center',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Control Learning Video',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6A1B9A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Total ${videoList.length} video dalam ${grouped.length} kategori',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari judul atau mata pelajaran',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                ChoiceChip(
                  label: Text('Semua (${videoList.length})'),
                  selected: selectedSubject == 'Semua',
                  selectedColor: const Color(0xFFFF8F00).withOpacity(0.3),
                  onSelected: (value) {
                    setState(() {
                      selectedSubject = 'Semua';
                    });
                  },
                ),
                for (var entry in grouped.entries)
                  ChoiceChip(
                    label: Text('${entry.key} (${entry.value.length})'),
                    selected: selectedSubject == entry.key,
                    selectedColor: const Color(0xFFFF8F00).withOpacity(0.3),
                    onSelected: (value) {
                      setState(() {
                        selectedSubject = entry.key;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: '+ Upload Video',
              color: const Color(0xFFFF8F00),
              onPressed: () {
                addVideo(userEmail);
              },
            ),
            const SizedBox(height: 16),
            shownVideos.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: Text('Video tidak ditemukan')),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: shownVideos.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: constraints.maxWidth >= 600 ? 2 : 1,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 180,
                        ),
                        itemBuilder: (context, index) {
                          final LearningVideo video = shownVideos[index];
                          return VideoCard(
                            video: video,
                            onTap: () => openDetail(video),
                            onEdit: () => editVideo(video),
                            onDelete: () => deleteVideo(video),
                          );
                        },
                      );
                    },
                  ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: const Color(0xFF6A1B9A),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(
              context,
              '/dashboard',
              arguments: userEmail,
            );
          } else if (index == 2) {
            Navigator.pushReplacementNamed(
              context,
              '/profile',
              arguments: userEmail,
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.video_library),
            label: 'Video Center',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
