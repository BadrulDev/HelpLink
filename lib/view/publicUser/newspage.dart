import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:typed_data';

import '../../controller/newspage_controller.dart';
import '../../model/newspage_model.dart';
import '../bottomnavbar.dart';
import 'newsdetail.dart';

class NewsPage extends StatefulWidget {
  final int selectedIconIndex;

  const NewsPage({super.key, required this.selectedIconIndex});

  @override
  NewsPageState createState() => NewsPageState();
}

class NewsPageState extends State<NewsPage> {
  final NewspageController controller = NewspageController(newspageModel());
  late int _selectedIconIndex;

  @override
  void initState() {
    super.initState();
    _selectedIconIndex = widget.selectedIconIndex;
    controller.getNewsFromAWS();
    controller.getAnnouncementFromAWS();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 50),
              const Text(
                'News and Events',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Inter'),
              ),
              const SizedBox(height: 16),
              const Text(
                'Recent Events',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,
                    fontFamily: 'Inter'),
              ),
              const SizedBox(height: 8),
              SizedBox(
                  height: 200,
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: controller.getNewsFromAWS(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                _buildEventTile('...', '...', null,'...', 0,'...',),
                              ],
                            ),
                          );
                        } else if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Error: ${snapshot.error}',
                              style: const TextStyle(color: Colors.red),
                            ),
                          );
                        } else if (!snapshot.hasData ||
                            snapshot.data!.isEmpty) {
                          return const Center(child: Text('No Recent News.'));
                        } else {
                          final newsList = snapshot.data!;
                          return Center(
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: newsList.map<Widget>((news) {
                                final Uint8List? newsImage = news['news_image'];
                                return _buildEventTile(
                                  news['newstitle'] ?? 'No Title',
                                  news['description'] ?? 'No Description',
                                  newsImage,
                                  news['newsdate'] ?? 'No Date',
                                  news['severity'] ?? 0,
                                  news['subcategory_name'] ?? 'No subcategory name',
                                );
                              }).toList(),
                            ),
                          );
                        }
                      })),
              const SizedBox(height: 20),
              const Text(
                'Worth Reading',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,fontFamily: 'Inter'),
              ),
              const SizedBox(height: 8),
              _buildReadingTile(
                'Natural Disaster Survival 101: Key Strategies for Safety and Preparedness',
                'Lisa Greene',
                'https://www.survivalworld.com/preparedness/natural-disaster-survival-101/',
              ),
              _buildReadingTile(
                'What to Do If a Natural Disaster Happens During Your Vacation',
                'Serena Tara',
                'https://www.msn.com/en-us/travel/news/what-to-do-if-a-natural-disaster-happens-during-your-vacation/ar-BB1rb6UB?ocid=socialshare',
              ),
              const SizedBox(height: 16),
              const Text(
                'Authority Announcement',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,fontFamily: 'Inter'),
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<Map<String, dynamic>>>(
                  future: controller.getAnnouncementFromAWS(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Container(
                        height: 200,
                        color: Colors.grey[300],
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    } else if (snapshot.hasError) {
                      return Container(
                        height: 400,
                        color: Colors.grey[300],
                        child: const Center(
                          child: Text('Image Corrupted',style: TextStyle(fontFamily: 'Inter')),
                        ),
                      );
                    } else if (snapshot.hasData) {
                      final announcement = snapshot.data!.first;
                      final Uint8List? image = announcement['news_image'];
                      return Container(
                          height: 600,
                          color: Colors.grey[300],
                          child: Center(
                            child: image != null
                                ? Image.memory(image, fit: BoxFit.cover)
                                : Image.asset(
                                    'assets/logo.png',
                                    fit: BoxFit.cover,
                                  ),
                          ));
                    } else {
                      return const Center(
                        child: Text('An unexpected Error Occur',style: TextStyle(fontFamily: 'Inter')),
                      );
                    }
                  })
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        selectedIconIndex: _selectedIconIndex,
        onIconSelected: (index) {
          setState(() {
            _selectedIconIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildEventTile(String title, String description, Uint8List? image, String date, int severity, String subcategoryName) {
    String truncatedDescription = _truncateText(description, 20);
    return GestureDetector(
      onTap: () {
        Navigator.push(
            context, MaterialPageRoute(
              builder: (context) => NewsDetails(
                title: title,
                date: date,
                image: image,
                description: description,
                severity: severity,
                subName: subcategoryName,
              ),
            )
        );
      },
      child: Container(
        width: 200,
        height: 300,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(10)),
              child: image != null && image.isNotEmpty
                  ? Image.memory(
                      image,
                      height: 100,
                      width: 250,
                      fit: BoxFit.cover,
                    )
                  : Image.asset(
                      'assets/logo.png', // Fallback image
                      height: 100,
                      width: 250,
                      fit: BoxFit.cover,
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style:
                          const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      truncatedDescription,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    )
                  ]),
            ),
          ],
        ),
      ),
    );
  }

  String _truncateText(String text, int maxChars) {
    if (text.length > maxChars) {
      return '${text.substring(0, maxChars)}...';
    }
    return text;
  }

  Widget _buildReadingTile(String title, String author, String link) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
                fontFamily: 'Inter'),
          ),
          const SizedBox(height: 8),
          Text(author),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () async {
              final Uri url = Uri.parse(link);
              final bool canLaunch = await canLaunchUrl(url);
              print('Can launch URL: $canLaunch'); // Log the result
              if (canLaunch) {
                await launchUrl(url,
                    mode: LaunchMode.inAppWebView); //open in app
                // await launchUrl(url, mode: LaunchMode.externalApplication); // Opens the URL in Chrome
              } else {
                print('Cannot launch URL');
              }
            },
            child: const Icon(Icons.open_in_new),
          ),
        ],
      ),
    );
  }
}
