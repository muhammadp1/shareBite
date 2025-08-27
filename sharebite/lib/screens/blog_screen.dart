import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:sharebite/database/shared_prefs.dart';
import 'package:sharebite/screens/AddBlogScreen.dart';
import 'package:sharebite/widgets/comment_modal.dart';
import '../widgets/footer_taskbar.dart';
import '../widgets/floating_action_button_menu.dart';

class BlogScreen extends StatefulWidget {
  const BlogScreen({Key? key}) : super(key: key);

  @override
  State<BlogScreen> createState() => _BlogScreenState();
}

class _BlogScreenState extends State<BlogScreen> {
  String fullName = "User_b";
  String email = "No Email";
  Map<String, bool> expandedCards = {};
  Future<void> loadUserDetails() async {
    String storedFullName = await SharedPrefs.getFullNameAsync();
    String storedEmail = await SharedPrefs.getEmailAsync();

    setState(() {
      fullName = storedFullName;
      email = storedEmail;
    });
  }

  void _onAddBlog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddBlogModal(),
    );
  }

  void initState() {
    super.initState();
    loadUserDetails();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Blogs"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "Add Blog",
            onPressed: () => _onAddBlog(context),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection("blogs").snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No blogs found."));
          }

          return ListView(
            padding: const EdgeInsets.all(10),
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return _buildBlogCard(
                blogId: doc.id,
                title: data['title'] ?? '',
                author: data['username'] ?? 'Unknown',
                date: (data['timestamp'] as Timestamp?) != null
                    ? _formatFullDateTime(
                        (data['timestamp'] as Timestamp).toDate().toLocal())
                    : 'Unknown date',
                content: data['content'] ?? '',
                mediaUrl: data['file_url'],
                mediaType: _detectMediaType(data['file_url']),
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: const FloatingActionButtonMenu(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: const FooterTaskbar(),
    );
  }

  String _getMonthName(int month) {
    const months = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month];
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  String _formatHour(int hour) {
    int h = hour % 12;
    return h == 0 ? '12' : h.toString();
  }

  String _formatTimeZone(Duration offset) {
    final sign = offset.isNegative ? '-' : '+';
    final hours = offset.inHours.abs().toString().padLeft(2, '0');
    final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    return "$sign$hours:$minutes";
  }

  String _formatFullDateTime(DateTime dt) {
    String date = "${_getMonthName(dt.month)} ${dt.day}, ${dt.year}";
    String time =
        "${_formatHour(dt.hour)}:${_twoDigits(dt.minute)} ${dt.hour >= 12 ? 'PM' : 'AM'}";
    //String tz = "UTC${_formatTimeZone(dt.timeZoneOffset)}";
    return "$date, $time";
  }

  String? _detectMediaType(String? url) {
    if (url == null) return null;
    final lowerUrl = url.toLowerCase();

    if (lowerUrl.endsWith('.jpg') ||
        lowerUrl.endsWith('.jpeg') ||
        lowerUrl.endsWith('.png')) {
      return 'image';
    } else if (lowerUrl.endsWith('.mp4') || lowerUrl.endsWith('.mov')) {
      return 'video';
    } else if (lowerUrl.endsWith('.mp3') || lowerUrl.endsWith('.wav')) {
      return 'audio';
    }
    return null;
  }

  void _toggleLike(String blogId, bool currentlyLiked) async {
    final userEmail = email;
    final username = fullName;

    final likesCollection = FirebaseFirestore.instance.collection('likes');

    if (currentlyLiked) {
      // Unlike
      final snapshot = await likesCollection
          .where('blog_id', isEqualTo: blogId)
          .where('useremail', isEqualTo: userEmail)
          .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
    } else {
      // Like
      await likesCollection.add({
        'blog_id': blogId,
        'username': username,
        'useremail': userEmail,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }

  Widget _buildBlogCard({
    required String blogId,
    required String title,
    required String author,
    required String date,
    required String content,
    String? mediaUrl,
    String? mediaType,
  }) {
    Widget mediaWidget = const SizedBox();

    if (mediaUrl != null && mediaType != null) {
      switch (mediaType) {
        case 'image':
          mediaWidget = ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              mediaUrl,
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          );
          break;
        case 'video':
          mediaWidget = Container(
            height: 250,
            color: Colors.black12,
            child: const Center(child: Icon(Icons.videocam, size: 50)),
          );
          break;
        case 'audio':
          mediaWidget = Container(
            height: 80,
            color: Colors.black12,
            child: const Center(child: Icon(Icons.audiotrack, size: 40)),
          );
          break;
      }
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Username & Date
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.grey,
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(author,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(date),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () {}, // Optional: show more options
            ),
          ),
          // Media
          mediaWidget,
          const SizedBox(height: 8),
          // Actions: Like, Comment, Share
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('likes')
                  .where('blog_id', isEqualTo: blogId)
                  .snapshots(),
              builder: (context, likeSnapshot) {
                if (!likeSnapshot.hasData) {
                  return const SizedBox();
                }

                final likes = likeSnapshot.data!.docs;
                final currentUserLiked =
                    likes.any((doc) => doc['useremail'] == email);

                return Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        currentUserLiked
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: currentUserLiked ? Colors.red : Colors.black54,
                      ),
                      onPressed: () {
                        _toggleLike(blogId, currentUserLiked);
                      },
                    ),
                    Text('${likes.length}'),
                    IconButton(
                      icon: const Icon(Icons.comment_outlined),
                      onPressed: () {
                        // Handle comment
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => CommentModal(
                            blogId:
                                blogId, // You will need to pass `doc` to `_buildBlogCard`
                            username: fullName,
                            useremail: email,
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.share),
                      onPressed: () {
                        // Handle share
                      },
                    ),
                  ],
                );
              },
            ),
          ),

          // Title + content snippet
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Builder(builder: (context) {
              String cardKey = "$title|$author|$date";
              bool isExpanded = expandedCards[cardKey] ?? false;

              final bool isLong = content.length > 90;
              final String displayText = isExpanded || !isLong
                  ? content
                  : content.substring(0, 90) + "...";

              return RichText(
                text: TextSpan(
                  style: const TextStyle(color: Colors.black87),
                  children: [
                    TextSpan(text: displayText),
                    if (isLong)
                      TextSpan(
                        text: isExpanded ? " Read Less" : " Read More",
                        style: const TextStyle(
                            color: Colors.blue, fontWeight: FontWeight.bold),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            setState(() {
                              expandedCards[cardKey] = !isExpanded;
                            });
                          },
                      ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
