import 'dart:io';
import 'package:better_player_enhanced/better_player.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pathway/global.dart';
import 'package:pathway/home/upload_video.dart/upload_controller.dart';
import 'package:pathway/widgets/input_text_widget.dart';
import 'package:simple_circular_progress_bar/simple_circular_progress_bar.dart';

class UploadForm extends StatefulWidget {
  final File videoFile;
  final String videoPath;

  const UploadForm({
    super.key,
    required this.videoFile,
    required this.videoPath,
  });

  @override
  State<UploadForm> createState() => _UploadFormState();
}

class _UploadFormState extends State<UploadForm> {
  UploadController uploadVideoController = Get.put(UploadController());
  late BetterPlayerController _betterPlayerController;
  final TextEditingController artistSongController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();

    final dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.file,
      widget.videoFile.path,
    );

    _betterPlayerController = BetterPlayerController(
      BetterPlayerConfiguration(
        autoPlay: true,
        looping: true,
        aspectRatio: 9 / 16,
        fit: BoxFit.cover,
        controlsConfiguration: const BetterPlayerControlsConfiguration(
          enableFullscreen: false,
          enableProgressBar: false,
          enableProgressText: false,
          enablePlayPause: false,
          enableSkips: false,
          enableMute: false,
        ),
      ),
      betterPlayerDataSource: dataSource,
    );
  }

  @override
  void dispose() {
    _betterPlayerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Fullscreen video
          Positioned.fill(
            child: BetterPlayer(controller: _betterPlayerController),
          ),

          // Overlay bottom section (progress or input fields)
          Align(
            alignment: Alignment.bottomCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5), // semi-transparent
                  ),
                  child: showProgressBar == true
                      ? const Center(
                          child: SimpleCircularProgressBar(
                            size: 70,
                            progressColors: [
                              Colors.blue,
                              Colors.green,
                              Colors.yellow,
                              Colors.orange,
                              Colors.red,
                            ],
                            backColor: Colors.grey,
                            animationDuration: 20,
                          ),
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InputTextWidget(
                              textEditingController: artistSongController,
                              icon: Icons.music_note,
                              labelString: "Artist - Song",
                              isObscure: false,
                            ),
                            const SizedBox(height: 12),
                            InputTextWidget(
                              textEditingController: descriptionController,
                              icon: Icons.slideshow_sharp,
                              labelString: "Description - Tags",
                              isObscure: false,
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: MediaQuery.of(context).size.width - 38,
                  height: 54,
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                  ),
                  child: InkWell(
                    onTap: () {
                      if (artistSongController.text.isEmpty ||
                          descriptionController.text.isEmpty) {
                      } else {
                        uploadVideoController
                            .saveVideoInformationToFirestoreDatabase(
                              artistSongController.text,
                              descriptionController.text,
                              widget.videoPath,
                              context,
                            );
                      }
                      setState(() {
                        showProgressBar = true;
                      });
                    },
                    child: const Center(
                      child: Text(
                        "Upload Now",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
