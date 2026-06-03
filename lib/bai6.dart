import 'package:flutter/material.dart';

class Bai6 extends StatelessWidget {
  const Bai6({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade700,
      appBar: AppBar(
        title: const Text("Ứng dụng nghe nhạc"),
        centerTitle: true,
        backgroundColor: Colors.pink.shade900,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [

              // Giao diện phát nhạc
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [

                    const Text(
                      "ALBUM",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        letterSpacing: 2,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.pink,
                          width: 6,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.play_circle_fill,
                          size: 70,
                          color: Colors.pink,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "SONG TITLE",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        letterSpacing: 2,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      "ARTIST",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 18,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceEvenly,
                      children: const [
                        Icon(Icons.skip_previous,
                            color: Colors.white, size: 35),
                        Icon(Icons.favorite,
                            color: Colors.pink, size: 35),
                        Icon(Icons.shuffle,
                            color: Colors.white, size: 35),
                        Icon(Icons.skip_next,
                            color: Colors.white, size: 35),
                      ],
                    ),

                    const SizedBox(height: 15),

                    Slider(
                      value: 40,
                      max: 100,
                      onChanged: (value) {},
                      activeColor: Colors.pink,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Danh sách bài hát
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: List.generate(
                    7,
                    (index) => ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        color: Colors.pink,
                      ),
                      title: Text(
                        "Title ${index + 1}",
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                      ),
                      subtitle: const Text(
                        "Artist",
                        style: TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                      trailing: const Text(
                        "3:00",
                        style: TextStyle(
                          color: Colors.pink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}