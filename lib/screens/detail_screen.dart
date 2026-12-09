import 'package:flutter/material.dart';
import '../models/video_model.dart';
import '../widgets/custom_button.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final video = ModalRoute.of(context)!.settings.arguments as LearningVideo;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Video')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${video.subject} • ${video.duration}',
              style: const TextStyle(
                color: Color(0xFFFF8F00),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              video.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Daftar Topik:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            ...video.topics.map(
              (topic) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.check_circle, color: Colors.purple),
                title: Text(topic),
              ),
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: 'Kembali',
              color: const Color(0xFF6A1B9A),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}