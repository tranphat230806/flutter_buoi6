import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';

/// Widget chính để gọi từ main.dart
class MediaPickerApp extends StatelessWidget {
  const MediaPickerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Media Picker & Player',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MediaPickerHome(),
    );
  }
}

/// Widget quản lý trạng thái media
class MediaPickerHome extends StatefulWidget {
  const MediaPickerHome({super.key});

  @override
  State<MediaPickerHome> createState() => _MediaPickerHomeState();
}

class _MediaPickerHomeState extends State<MediaPickerHome> {
  File? _mediaFile;
  VideoPlayerController? _videoController;
  final ImagePicker _picker = ImagePicker();

  /// Yêu cầu quyền
  Future<void> _requestPermission(Permission permission) async {
    if (!await permission.isGranted) {
      await permission.request();
    }
  }

  /// Chọn media từ gallery
  Future<void> _pickMedia({required bool isVideo}) async {
    await _requestPermission(Permission.photos); // iOS
    await _requestPermission(Permission.storage); // Android

    XFile? pickedFile;
    if (isVideo) {
      pickedFile = await _picker.pickVideo(source: ImageSource.gallery);
    } else {
      pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
        maxWidth: 1920,
        maxHeight: 1080,
      );
    }

    if (pickedFile != null) {
      _loadMedia(File(pickedFile.path), isVideo: isVideo);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No media selected')),
      );
    }
  }

  /// Quay/capture media từ camera
  Future<void> _captureMedia({required bool isVideo}) async {
    await _requestPermission(Permission.camera);
    if (isVideo) {
      await _requestPermission(Permission.microphone);
    }

    XFile? capturedFile;
    if (isVideo) {
      capturedFile = await _picker.pickVideo(source: ImageSource.camera);
    } else {
      capturedFile = await _picker.pickImage(source: ImageSource.camera);
    }

    if (capturedFile != null) {
      _loadMedia(File(capturedFile.path), isVideo: isVideo);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No media captured')),
      );
    }
  }

  /// Load media file vào state và video controller
  void _loadMedia(File file, {required bool isVideo}) {
    setState(() {
      _mediaFile = file;
    });

    if (isVideo) {
      _videoController?.dispose();
      _videoController = VideoPlayerController.file(file)
        ..initialize().then((_) {
          setState(() {}); // Refresh UI
          _videoController!.play();
        });
    } else {
      _videoController?.dispose();
      _videoController = null;
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  /// Xem media fullscreen (ảnh/video)
  void _showFullScreenMedia() {
    if (_mediaFile != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => FullScreenMedia(
            mediaFile: _mediaFile!,
            isVideo: _videoController != null,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Media Picker App')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Media preview
            _mediaFile == null
                ? const Text('Chưa chọn ảnh hoặc video')
                : GestureDetector(
                    onTap: _showFullScreenMedia,
                    child: _videoController != null &&
                            _videoController!.value.isInitialized
                        ? AspectRatio(
                            aspectRatio: _videoController!.value.aspectRatio,
                            child: VideoPlayer(_videoController!),
                          )
                        : Image.file(_mediaFile!, height: 300),
                  ),
            const SizedBox(height: 20),

            // Buttons
            ElevatedButton(
              onPressed: () => _pickMedia(isVideo: false),
              child: const Text('Chọn ảnh từ Gallery'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _captureMedia(isVideo: false),
              child: const Text('Chụp ảnh từ Camera'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _pickMedia(isVideo: true),
              child: const Text('Chọn video từ Gallery'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _captureMedia(isVideo: true),
              child: const Text('Quay video từ Camera'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fullscreen media viewer
class FullScreenMedia extends StatelessWidget {
  final File mediaFile;
  final bool isVideo;

  const FullScreenMedia({
    super.key,
    required this.mediaFile,
    required this.isVideo,
  });

  @override
  Widget build(BuildContext context) {
    VideoPlayerController? videoController;
    if (isVideo) {
      videoController = VideoPlayerController.file(mediaFile)
        ..initialize().then((_) => videoController!.play());
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Xem trước')),
      body: Center(
        child: isVideo
            ? videoController != null && videoController.value.isInitialized
                ? AspectRatio(
                    aspectRatio: videoController.value.aspectRatio,
                    child: VideoPlayer(videoController),
                  )
                : const CircularProgressIndicator()
            : Image.file(mediaFile),
      ),
    );
  }
}