import 'package:flutter/material.dart';
import '../models/video_model.dart';
import '../widgets/custom_button.dart';

class VideoFormDetailScreen extends StatefulWidget {
  const VideoFormDetailScreen({super.key});

  @override
  State<VideoFormDetailScreen> createState() => _VideoFormDetailScreenState();
}

class _VideoFormDetailScreenState extends State<VideoFormDetailScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController durationController = TextEditingController();
  final TextEditingController topicsController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  bool isLoaded = false;
  bool isEdit = false;
  bool isReviewed = false;
  LearningVideo? video;
  String userEmail = '';

  String? titleError;
  String? subjectError;
  String? durationError;
  String? topicsError;
  String? descriptionError;

  @override
  void dispose() {
    titleController.dispose();
    subjectController.dispose();
    durationController.dispose();
    topicsController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void loadArguments(Object? args) {
    if (args is LearningVideo) {
      video = args;
    } else if (args is Map && args['isEdit'] == true) {
      isEdit = true;
      video = args['video'] as LearningVideo;
      titleController.text = video!.title;
      subjectController.text = video!.subject;
      durationController.text = video!.duration;
      topicsController.text = video!.topics.join(', ');
      descriptionController.text = video!.description;
    } else if (args is String) {
      userEmail = args;
    }
    isLoaded = true;
  }

  void saveForm() {
    List<String> topicList = topicsController.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    setState(() {
      titleError = titleController.text.trim().isEmpty
          ? 'Judul tidak boleh kosong'
          : null;
      subjectError = subjectController.text.trim().isEmpty
          ? 'Mata pelajaran tidak boleh kosong'
          : null;
      durationError = durationController.text.trim().isEmpty
          ? 'Durasi tidak boleh kosong'
          : null;
      topicsError = topicList.isEmpty ? 'Topik tidak boleh kosong' : null;
      descriptionError = descriptionController.text.trim().isEmpty
          ? 'Deskripsi tidak boleh kosong'
          : null;
    });

    if (titleError != null ||
        subjectError != null ||
        durationError != null ||
        topicsError != null ||
        descriptionError != null) {
      return;
    }

    String teacherName;
    String id;
    if (isEdit) {
      teacherName = video!.teacherName;
      id = video!.id;
    } else {
      String namePart = userEmail.split('@')[0];
      if (namePart.isEmpty) {
        namePart = 'Guru';
      }
      teacherName = namePart[0].toUpperCase() + namePart.substring(1);
      id = DateTime.now().millisecondsSinceEpoch.toString();
    }

    LearningVideo videoData = LearningVideo(
      id: id,
      title: titleController.text.trim(),
      subject: subjectController.text.trim(),
      teacherName: teacherName,
      duration: durationController.text.trim(),
      description: descriptionController.text.trim(),
      topics: topicList,
    );

    Navigator.pop(context, videoData);
  }

  Widget buildField(
    String label,
    TextEditingController controller,
    String? errorText, {
    int maxLines = 1,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          errorText: errorText,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget buildDetail(LearningVideo detail) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF8F00).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  detail.subject,
                  style: const TextStyle(
                    color: Color(0xFFFF8F00),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                detail.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.person, size: 18, color: Colors.black54),
                  const SizedBox(width: 6),
                  Expanded(child: Text('Pengajar: ${detail.teacherName}')),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.access_time, size: 18, color: Colors.black54),
                  const SizedBox(width: 6),
                  Text('Durasi: ${detail.duration}'),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Deskripsi',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(detail.description),
              const SizedBox(height: 16),
              Text(
                'Daftar Topik (${detail.topics.length})',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              for (int i = 0; i < detail.topics.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: const Color(0xFF6A1B9A),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(detail.topics[i])),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        CustomButton(
          text: isReviewed ? 'Sudah Ditinjau' : 'Tandai Selesai Ditinjau',
          icon: isReviewed ? Icons.check_circle : Icons.check,
          color: isReviewed ? Colors.green : const Color(0xFFFF8F00),
          onPressed: () {
            setState(() {
              isReviewed = !isReviewed;
            });
          },
        ),
      ],
    );
  }

  Widget buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildField('Judul Video', titleController, titleError),
        buildField(
          'Mata Pelajaran',
          subjectController,
          subjectError,
          hint: 'Contoh: Matematika',
        ),
        buildField(
          'Durasi',
          durationController,
          durationError,
          hint: 'Contoh: 45 menit',
        ),
        buildField(
          'Topik (pisahkan dengan koma)',
          topicsController,
          topicsError,
          hint: 'Contoh: Aljabar, Persamaan, Fungsi',
        ),
        buildField(
          'Deskripsi',
          descriptionController,
          descriptionError,
          maxLines: 4,
        ),
        CustomButton(
          text: isEdit ? 'Simpan Perubahan' : 'Upload Video',
          icon: isEdit ? Icons.save : Icons.upload,
          onPressed: saveForm,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!isLoaded) {
      loadArguments(ModalRoute.of(context)!.settings.arguments);
    }

    final bool isDetail = video != null && !isEdit;
    final String pageTitle = isDetail
        ? 'Detail Video'
        : (isEdit ? 'Edit Video' : 'Upload Video Baru');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          pageTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: isDetail ? buildDetail(video!) : buildForm(),
      ),
    );
  }
}
