import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'song.dart';

class MusicPlayerScreen extends StatefulWidget {
  const MusicPlayerScreen({super.key});

  @override
  State<MusicPlayerScreen> createState() => _MusicPlayerScreenState();
}

class _MusicPlayerScreenState extends State<MusicPlayerScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  int currentIndex = 0;
  bool isPlaying = false;
  Duration currentPosition = Duration.zero;
  Duration totalDuration = Duration.zero;

  final List<Song> playlist = [
    Song(
      title: "Oniket Prantor",
      artist: "Artcell",
      url: "https://www.sample-videos.com/audio/mp3/crowd-cheering.mp3",
      durationSeconds: 160,
    ),
    Song(
      title: "Local Train",
      artist: "Khairul",
      url: "https://www.sample-videos.com/audio/mp3/wave.mp3",
      durationSeconds: 140,
    ),
    Song(
      title: "Ovimani",
      artist: "ARB",
      url: "https://www.sample-videos.com/audio/mp3/india-national-anthem.mp3",
      durationSeconds: 120,
    ),
  ];

  @override
  void initState() {
    super.initState();

    _audioPlayer.onPositionChanged.listen((pos) {
      setState(() {
        currentPosition = pos;
      });
    });

    _audioPlayer.onDurationChanged.listen((d) {
      setState(() {
        totalDuration = d;
      });
    });
  }

  Future<void> playSong(int index) async {
    currentIndex = index;
    await _audioPlayer.play(UrlSource(playlist[index].url));
    isPlaying = true;
    setState(() {});
  }

  void playPause() async {
    if (isPlaying) {
      await _audioPlayer.pause();
      isPlaying = false;
    } else {
      await _audioPlayer.resume();
      isPlaying = true;
    }
    setState(() {});
  }

  void nextSong() {
    int next = (currentIndex + 1) % playlist.length;
    playSong(next);
  }

  void previousSong() {
    int prev = (currentIndex - 1 + playlist.length) % playlist.length;
    playSong(prev);
  }

  String formatTime(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(d.inMinutes)}:${twoDigits(d.inSeconds % 60)}";
  }

  @override
  Widget build(BuildContext context) {
    final currentSong = playlist[currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Simple Music Player"),
        centerTitle: true,
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          // -------- TOP PLAYER -------- //
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  currentSong.title,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text(
                  currentSong.artist,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),

                // Slider
                Slider(
                  min: 0,
                  max: totalDuration.inSeconds.toDouble(),
                  value: currentPosition.inSeconds.toDouble(),
                  onChanged: (value) async {
                    await _audioPlayer.seek(Duration(seconds: value.toInt()));
                  },
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formatTime(currentPosition)),
                    Text(formatTime(totalDuration)),
                  ],
                ),

                const SizedBox(height: 20),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      iconSize: 40,
                      onPressed: previousSong,
                      icon: const Icon(Icons.skip_previous),
                    ),
                    IconButton(
                      iconSize: 55,
                      onPressed: playPause,
                      icon: Icon(isPlaying ? Icons.pause_circle : Icons.play_circle),
                    ),
                    IconButton(
                      iconSize: 40,
                      onPressed: nextSong,
                      icon: const Icon(Icons.skip_next),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(),

          // -------- SONG LIST -------- //
          Expanded(
            child: ListView.builder(
              itemCount: playlist.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: Text("${index + 1}"),
                  title: Text(playlist[index].title),
                  subtitle: Text(playlist[index].artist),
                  onTap: () => playSong(index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
