import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const SocialMediaApp());
}

class SocialMediaApp extends StatelessWidget {
  const SocialMediaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFF00A1D6),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00A1D6),
          primary: const Color(0xFF00A1D6),
          secondary: const Color(0xFFFB7299),
        ),
        scaffoldBackgroundColor: const Color(0xFFF0F2F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 1,
          centerTitle: false,
          iconTheme: IconThemeData(color: Colors.black87),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// --- Models ---
class ContentPost {
  final int id;
  final String title;
  final String author;
  final String body;
  final String thumbnailUrl;
  final String views;
  final String duration;
  final String category;
  final String uploadTime;

  ContentPost({
    required this.id,
    required this.title,
    required this.author,
    required this.body,
    required this.thumbnailUrl,
    required this.views,
    required this.duration,
    required this.category,
    required this.uploadTime,
  });

  factory ContentPost.fromJson(Map<String, dynamic> json) {
    List<dynamic> genres = json['genres'] ?? [];
    String genre = genres.isNotEmpty ? genres[0]['name'] : 'Anime';

    return ContentPost(
      id: json['mal_id'] ?? 0,
      title: json['title'] ?? 'Unknown Title',
      author: json['source'] ?? 'Original',
      body: json['synopsis'] ?? 'No synopsis available.',
      thumbnailUrl: json['images']['jpg']['large_image_url'] ?? '',
      views: "${json['score'] ?? 'N/A'}",
      duration: json['duration'] ?? 'Unknown',
      category: genre,
      uploadTime: "${json['year'] ?? json['status'] ?? 'Recently'}",
    );
  }
}

// --- Screens ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Future<List<ContentPost>> _contentFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _contentFuture = _fetchContent();
  }

  Future<List<ContentPost>> _fetchContent() async {
    final response = await http.get(Uri.parse('https://api.jikan.moe/v4/top/anime?limit=20'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> animeList = data['data'];
      return animeList.map((item) => ContentPost.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load anime content');
    }
  }

  // --- Create Post Method ---
  void _showCreatePostSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () {
                    // Handle Post Logic here
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Post published!')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00A1D6),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('Post'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  backgroundImage: NetworkImage('https://robohash.org/user?set=set3'),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: TextField(
                    autofocus: true,
                    maxLines: null,
                    decoration: const InputDecoration(
                      hintText: "What's happening?",
                      border: InputBorder.none,
                    ),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Row(
              children: [
                IconButton(onPressed: () {}, icon: const Icon(Icons.image_outlined, color: Color(0xFF00A1D6))),
                IconButton(onPressed: () {}, icon: const Icon(Icons.gif_box_outlined, color: Color(0xFF00A1D6))),
                IconButton(onPressed: () {}, icon: const Icon(Icons.poll_outlined, color: Color(0xFF00A1D6))),
                IconButton(onPressed: () {}, icon: const Icon(Icons.location_on_outlined, color: Color(0xFF00A1D6))),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SOCMED',
          style: TextStyle(color: Color(0xFF00A1D6), fontWeight: FontWeight.bold, fontSize: 22, letterSpacing: 1.2),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF00A1D6),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF00A1D6),
          indicatorSize: TabBarIndicatorSize.label,
          tabs: const [
            Tab(text: 'For You'),
            Tab(text: 'Trending'),
            Tab(text: 'Top Rated'),
          ],
        ),
      ),
      drawer: const AppDrawer(),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFeed(type: 'social'),
          _buildFeed(type: 'video'),
          _buildFeed(type: 'ranked'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreatePostSheet,
        backgroundColor: const Color(0xFF00A1D6),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }

  Widget _buildFeed({required String type}) {
    return FutureBuilder<List<ContentPost>>(
      future: _contentFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No content found.'));
        } else {
          final items = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: items.length,
            itemBuilder: (context, index) {
              if (type == 'social') return SocialPostCard(post: items[index]);
              if (type == 'video') return VideoCard(video: items[index]);
              return RankedAnimeCard(post: items[index], rank: index + 1);
            },
          );
        }
      },
    );
  }
}

// --- Components ---

class SocialPostCard extends StatelessWidget {
  final ContentPost post;
  const SocialPostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundImage: NetworkImage('https://robohash.org/${post.id}?set=set3'),
            ),
            title: Row(
              children: [
                Expanded(child: Text(post.author, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                const Icon(Icons.verified, size: 14, color: Color(0xFF00A1D6)),
              ],
            ),
            subtitle: Text("${post.uploadTime} • ${post.category}"),
            trailing: const Icon(Icons.more_horiz),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              post.body,
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                post.thumbnailUrl,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 0.5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBtn(Icons.favorite_border, "Like"),
              _buildBtn(Icons.chat_bubble_outline, "Comment"),
              _buildBtn(Icons.share_outlined, "Share"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBtn(IconData icon, String label) {
    return TextButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 20, color: Colors.grey[700]),
      label: Text(label, style: TextStyle(color: Colors.grey[700])),
    );
  }
}

class VideoCard extends StatelessWidget {
  final ContentPost video;
  const VideoCard({super.key, required this.video});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth > 600;

        Widget thumbnail = Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  video.thumbnailUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const Positioned.fill(
              child: Center(
                child: Icon(Icons.play_circle_fill, color: Colors.white70, size: 48),
              ),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  video.duration,
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ),
          ],
        );

        Widget details = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              video.title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, height: 1.3),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (!isWide)
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: NetworkImage('https://robohash.org/${video.id}?set=set3'),
                  ),
                if (!isWide) const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(video.author, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFB7299).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Text(
                              video.category,
                              style: const TextStyle(color: Color(0xFFFB7299), fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "★ ${video.views} • ${video.uploadTime}",
                            style: const TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(12),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 250, child: thumbnail),
                    const SizedBox(width: 16),
                    Expanded(child: details),
                    const Icon(Icons.more_vert, size: 18, color: Colors.grey),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    thumbnail,
                    const SizedBox(height: 12),
                    details,
                  ],
                ),
        );
      },
    );
  }
}

class RankedAnimeCard extends StatelessWidget {
  final ContentPost post;
  final int rank;
  const RankedAnimeCard({super.key, required this.post, required this.rank});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE), width: 1)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 45,
              alignment: Alignment.center,
              child: Text(
                '$rank',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[600]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  post.thumbnailUrl,
                  width: 50,
                  height: 70,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    post.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2255AA)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${post.category} (${post.duration})",
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  Text(
                    "${post.uploadTime} • ${post.author}",
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Icon(Icons.star, color: Color(0xFFFFAE00), size: 16),
                  const SizedBox(width: 4),
                  Text(
                    post.views,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFFFB7299)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                CircleAvatar(radius: 30, backgroundColor: Colors.white, child: Icon(Icons.person, size: 35)),
                SizedBox(height: 12),
                Text('User', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Text('Member', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          ListTile(leading: const Icon(Icons.star_border), title: const Text('Favorites'), onTap: () {}),
          const Divider(),
          ListTile(leading: const Icon(Icons.settings), title: const Text('Settings'), onTap: () {}),
        ],
      ),
    );
  }
}

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: 0,
      selectedItemColor: const Color(0xFF00A1D6),
      unselectedItemColor: Colors.grey,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.play_circle_outline), label: 'Anime'),
        BottomNavigationBarItem(icon: Icon(Icons.book_outlined), label: 'Manga'),
        BottomNavigationBarItem(icon: Icon(Icons.groups_outlined), label: 'Community'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
      ],
    );
  }
}
