import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';

class VideoRecorderApp extends StatelessWidget {
  const VideoRecorderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Video Recorder & Playback',
      theme: ThemeData(primarySwatch: Colors.purple),
      home: const VideoRecorderHome(),
    );
  }
}

class VideoRecorderHome extends StatefulWidget {
  const VideoRecorderHome({super.key});

  @override
  State<VideoRecorderHome> createState() => _VideoRecorderHomeState();
}

class _VideoRecorderHomeState extends State<VideoRecorderHome> {
  File? _videoFile;
  VideoPlayerController? _videoController;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  // Request permission chuẩn Android 13+
  Future<bool> _request(Permission permission) async {
    final status = await permission.request();
    return status.isGranted;
  }

  // Load video
  Future<void> _loadVideo(File file) async {
    _videoController?.dispose();

    final controller = VideoPlayerController.file(file);
    await controller.initialize();

    setState(() {
      _videoFile = file;
      _videoController = controller;
    });

    controller.play();
  }

  // Pick from gallery
  Future<void> _pickVideoFromGallery() async {
    bool ok = await _request(Permission.photos);

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Không có quyền photos")),
      );
      return;
    }

    final XFile? file = await _picker.pickVideo(
      source: ImageSource.gallery,
    );

    if (file != null) {
      await _loadVideo(File(file.path));
    }
  }

  // Record video
  Future<void> _recordVideoFromCamera() async {
    bool cam = await _request(Permission.camera);
    bool mic = await _request(Permission.microphone);

    if (!cam || !mic) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Thiếu quyền camera/micro")),
      );
      return;
    }

    final XFile? file = await _picker.pickVideo(
      source: ImageSource.camera,
    );

    if (file != null) {
      await _loadVideo(File(file.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Video Recorder & Playback')),
      body: Column(
        children: [
          const SizedBox(height: 20),

          // VIDEO PLAYER
          Container(
            height: 250,
            color: Colors.black12,
            child: (_videoController != null &&
                    _videoController!.value.isInitialized)
                ? AspectRatio(
                    aspectRatio: _videoController!.value.aspectRatio,
                    child: VideoPlayer(_videoController!),
                  )
                : const Center(
                    child: Text('Chưa có video'),
                  ),
          ),

          const SizedBox(height: 20),

          // CONTROL BUTTON
          if (_videoController != null)
            IconButton(
              iconSize: 40,
              onPressed: () {
                setState(() {
                  _videoController!.value.isPlaying
                      ? _videoController!.pause()
                      : _videoController!.play();
                });
              },
              icon: Icon(
                _videoController!.value.isPlaying
                    ? Icons.pause
                    : Icons.play_arrow,
              ),
            ),

          const SizedBox(height: 10),

          // BUTTONS
          ElevatedButton(
            onPressed: _pickVideoFromGallery,
            child: const Text('Chọn video từ Gallery'),
          ),

          ElevatedButton(
            onPressed: _recordVideoFromCamera,
            child: const Text('Quay video từ Camera'),
          ),
        ],
      ),
    );
  }
}