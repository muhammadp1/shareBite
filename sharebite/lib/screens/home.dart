import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sharebite/database/shared_prefs.dart';
import 'package:sharebite/screens/blog_screen.dart';
import 'package:sharebite/widgets/donation_form.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/location_header.dart';
import '../widgets/footer_taskbar.dart';
import '../widgets/floating_action_button_menu.dart';
import 'package:flutter/widgets.dart';
import 'package:sharebite/database/database.dart';
import 'package:carousel_slider/carousel_slider.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> userDetails;

  const HomeScreen({Key? key, required this.userDetails}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: LocationHeader(userDetails: widget.userDetails),
      ),
      body: HomeContent(userDetails: widget.userDetails),
      bottomNavigationBar: const FooterTaskbar(),
      floatingActionButton: const FloatingActionButtonMenu(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}

class HomeContent extends StatefulWidget {
  final Map<String, dynamic> userDetails;

  const HomeContent({Key? key, required this.userDetails}) : super(key: key);

  @override
  _HomeContentState createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  List<dynamic> stories = [];
  List<dynamic> cards = [];
  bool isLoading = true;
  String fullName = "User_h";
  String email = "No Email";

  @override
  void initState() {
    super.initState();
    fetchData();
    loadUserDetails();
    fetchData();
  }

  Future<void> loadUserDetails() async {
    String storedFullName = await SharedPrefs.getFullNameAsync();
    String storedEmail = await SharedPrefs.getEmailAsync();
    int storedID = await SharedPrefs.getUserIdAsync();

    print("Loaded Full Name on HomeScreen: $storedFullName"); // Debugging
    print("Loaded Email on HomeScreen: $storedEmail");
    print("Loaded ID on HomeScreen: $storedID");

    setState(() {
      fullName = storedFullName;
      email = storedEmail;
    });
  }

  Future<void> fetchData() async {
    try {
      await Future.delayed(const Duration(seconds: 2)); // Simulate API call

      List<Map<String, dynamic>> fetchedDonations =
          await DatabaseMethods().fetchFoodDonations();

      List<Map<String, dynamic>> fetchedBlogs =
          await DatabaseMethods().fetchAllBlogs(); // Fetch blog data

      print("Fetched Donations: $fetchedDonations");
      print("Fetched Blogs: $fetchedBlogs");

      setState(() {
        stories = fetchedBlogs.map((blog) {
          return {
            'image': blog['file_url'], // Cloudinary image URL
            'blog_id': blog['blog_id'],
            'title': blog['title'],
            'username': blog['username'],
            'content': blog['content'],
            'useremail': blog['useremail'],
          };
        }).toList();

        cards = fetchedDonations.isNotEmpty
            ? fetchedDonations
            : [
                {
                  'image': 'assets/card_0.jpg',
                  'title': 'Card 0',
                  'description': 'Description 0'
                },
                {
                  'image': 'assets/card_1.jpg',
                  'title': 'Card 1',
                  'description': 'Description 1'
                },
                {
                  'image': 'assets/card_2.jpg',
                  'title': 'Card 2',
                  'description': 'Description 2'
                },
              ];
        isLoading = false;
      });
    } catch (error) {
      print("Error in fetchData: $error");
      setState(() => isLoading = false);
      Fluttertoast.showToast(msg: "Error loading data: $error");
    }
  }

  Widget _buildStep(IconData icon, String title) {
    return Expanded(
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: Colors.orange[100],
            child: Icon(icon, color: Colors.deepOrange),
          ),
          SizedBox(height: 6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.05),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Stories Section
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: stories.length,
                itemBuilder: (context, index) {
                  final story = stories[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BlogScreen(),
                          ));
                    },
                    child: Container(
                      width: 70,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.pinkAccent, width: 3),
                              image: DecorationImage(
                                image: NetworkImage(story['image']),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            story['username'] ?? '',
                            style: const TextStyle(fontSize: 10),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: MediaQuery.of(context).size.height * 0.03),

            // 🔹 Intro Banner
            Text(
              "Welcome to ShareBite 🍽️",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              "Helping hands to feed the needy. Donate or request food with ease!",
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),
            SizedBox(height: 20),
            Image.asset(
              'assets/images/donation_food.png', // Make sure this asset exists
              height: 180,
              width: double.infinity,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 30),

            // 🔹 How It Works
            Text(
              "How it Works",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStep(Icons.food_bank, "Donate Food"),
                _buildStep(Icons.location_on, "Set Location"),
                _buildStep(Icons.delivery_dining, "Pickup/Delivery"),
                _buildStep(Icons.favorite, "Help the Needy"),
              ],
            ),
            SizedBox(height: 30),
            // Stories Section has been shifted in top

            SizedBox(height: MediaQuery.of(context).size.height * 0.03),
            // Welcome Message
            Text(
              "Welcome,  $fullName!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: MediaQuery.of(context).size.height * 0.02),
            // Cards Section
            ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: cards.length,
              itemBuilder: (context, index) {
                final card = cards[index];
                bool isVeg = card['isVeg'] ?? true; // Default to Veg
                bool selfDelivery =
                    card['selfDelivery'] ?? true; // Default to Self-Delivery

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Stack(
                      children: [
                        // Background Image
                        Image.network(
                          card['image'] ?? 'https://via.placeholder.com/200',
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset('assets/images/placeholder.png');
                          },
                        ),

                        // Dark Gradient Overlay
                        Container(
                          height: 200,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withOpacity(0.7),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),

                        // **Veg / Non-Veg Symbol** - Top Left Corner
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Icon(
                              isVeg
                                  ? Icons.eco
                                  : Icons.no_food, // Veg or Non-Veg Icon
                              color: isVeg ? Colors.green : Colors.red,
                              size: 24,
                            ),
                          ),
                        ),

                        // **Self-Delivery / Need Volunteer** - Top Right Corner
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: selfDelivery
                                  ? Colors.blue.withOpacity(0.8)
                                  : Colors.orange.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  selfDelivery
                                      ? Icons.delivery_dining
                                      : Icons.volunteer_activism,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  selfDelivery
                                      ? "Self Delivery"
                                      : "Need Volunteer",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Title & Description - Bottom Text Overlay
                        Positioned(
                          left: 16,
                          bottom: 16,
                          right: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                card['title'] ?? "No Title",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                card['description'] ?? "No Description",
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
