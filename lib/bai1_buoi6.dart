import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:video_player/video_player.dart';

class MediaPickerHome extends StatefulWidget {
  const MediaPickerHome({super.key});

  @override
  State<MediaPickerHome> createState() => _MediaPickerHomeState();
}

class _MediaPickerHomeState extends State<MediaPickerHome> {
  File? _mediaFile;

  VideoPlayerController? _videoController;

  final ImagePicker _picker = ImagePicker();

  // xin quyền
  Future<void> _requestPermission(Permission permission) async {
    if (await permission.isDenied) {
      await permission.request();
    }
  }

  // chọn media từ gallery
  Future<void> _pickMedia(bool isVideo) async {
    await _requestPermission(Permission.photos);

    XFile? pickedFile;

    if (isVideo) {
      pickedFile = await _picker.pickVideo(
        source: ImageSource.gallery,
      );
    } else {
      pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
        maxWidth: 1920,
        maxHeight: 1080,
      );
    }

    if (pickedFile != null) {
      _loadMedia(File(pickedFile.path), isVideo);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No media selected'),
        ),
      );
    }
  }

  // camera
  Future<void> _captureMedia(bool isVideo) async {
    await _requestPermission(Permission.camera);

    if (isVideo) {
      await _requestPermission(Permission.microphone);
    }

    XFile? capturedFile;

    if (isVideo) {
      capturedFile = await _picker.pickVideo(
        source: ImageSource.camera,
      );
    } else {
      capturedFile = await _picker.pickImage(
        source: ImageSource.camera,
      );
    }

    if (capturedFile != null) {
      _loadMedia(File(capturedFile.path), isVideo);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No media captured'),
        ),
      );
    }
  }

  // load image/video
  void _loadMedia(File file, bool isVideo) {
    setState(() {
      _mediaFile = file;
    });

    if (isVideo) {
      _videoController?.dispose();

      _videoController = VideoPlayerController.file(file)
        ..initialize().then((_) {
          setState(() {});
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Media Picker App'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),

            // hiển thị media
            _mediaFile == null
                ? const Text('Chưa chọn ảnh hoặc video')
                : _videoController != null &&
                        _videoController!.value.isInitialized
                    ? AspectRatio(
                        aspectRatio:
                            _videoController!.value.aspectRatio,
                        child: VideoPlayer(_videoController!),
                      )
                    : Image.file(
                        _mediaFile!,
                        height: 300,
                      ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () => _pickMedia(false),
              child: const Text('Chọn ảnh từ Gallery'),
            ),

            ElevatedButton(
              onPressed: () => _captureMedia(false),
              child: const Text('Chụp ảnh từ Camera'),
            ),

            ElevatedButton(
              onPressed: () => _pickMedia(true),
              child: const Text('Chọn video từ Gallery'),
            ),

            ElevatedButton(
              onPressed: () => _captureMedia(true),
              child: const Text('Quay video từ Camera'),
            ),
          ],
        ),
      ),
    );
  }
}