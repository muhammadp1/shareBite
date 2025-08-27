import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sharebite/database/shared_prefs.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String fullName = "";
  String email = "";
  Map<String, dynamic>? userData;
  int donationCount = 0;
  int requestCount = 0;
  int transactionCount = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfileData();
  }

  Future<void> loadProfileData() async {
    // Step 1: Load from SharedPrefs
    fullName = await SharedPrefs.getFullNameAsync();
    email = await SharedPrefs.getEmailAsync();

    // Step 2: Get user from 'users' collection
    final userQuery = await FirebaseFirestore.instance
        .collection("users")
        .where("full_name", isEqualTo: fullName)
        .where("email", isEqualTo: email)
        .limit(1)
        .get();

    if (userQuery.docs.isNotEmpty) {
      userData = userQuery.docs.first.data();
    }

    // Step 3: Count food_donations by contactPersonName
    final donations = await FirebaseFirestore.instance
        .collection("food_donations")
        .where("contactPersonName", isEqualTo: fullName)
        .get();
    donationCount = donations.docs.length;

    // Step 4: Count foodRequests by contactPersonName
    final requests = await FirebaseFirestore.instance
        .collection("foodRequests")
        .where("contactPersonName", isEqualTo: fullName)
        .get();
    requestCount = requests.docs.length;

    // Step 5: Count transactions (flag_1 == 1)
    final transactionQuery = await FirebaseFirestore.instance
        .collection("transactions")
        .where("contactPersonName", isEqualTo: fullName)
        .get();

    transactionCount = transactionQuery.docs.length;

    setState(() {
      isLoading = false;
    });
  }

  // ------------------ UI --------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : userData == null
              ? const Center(child: Text("User data not found"))
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Top Banner
                      Container(
                        width: double.infinity,
                        height: 150,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.deepPurple, Colors.purpleAccent],
                          ),
                        ),
                        child: Center(
                          child: CircleAvatar(
                            radius: 50,
                            backgroundImage: userData!["photoUrl"] != null
                                ? NetworkImage(userData!["photoUrl"])
                                : null,
                            child: userData!["photoUrl"] == null
                                ? const Icon(Icons.person, size: 50)
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),

                      // Name and Email
                      Text(
                        userData!["full_name"] ?? "Unknown Name",
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        userData!["email"] ?? "No Email",
                        style: const TextStyle(
                            color: Colors.grey, fontStyle: FontStyle.italic),
                      ),

                      const SizedBox(height: 20),

                      // Stats Row
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatCard(
                                "Donations", donationCount, Colors.green),
                            _buildStatCard(
                                "Requests", requestCount, Colors.orange),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      Center(
                        child: _buildStatCard(
                            "Transactions", transactionCount, Colors.blue),
                      ),

                      const SizedBox(height: 30),

                      // Action Buttons
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            _buildActionButton(
                              icon: Icons.list,
                              label: "My Listings",
                              onPressed: () {
                                Navigator.pushNamed(context, '/listing');
                                Fluttertoast.showToast(
                                  msg: "Listing clicked",
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.BOTTOM,
                                );
                              },
                            ),
                            const SizedBox(height: 10),
                            _buildActionButton(
                              icon: Icons.history,
                              label: "My Transactions",
                              onPressed: () {
                                // Navigate to transaction history
                                Navigator.pushNamed(context,
                                    '/transactions'); // Navigate to Transactions page
                              },
                            ),
                            const SizedBox(height: 10),
                            _buildActionButton(
                              icon: Icons.logout,
                              label: "Logout",
                              color: Colors.redAccent,
                              onPressed: () {
                                FirebaseAuth.instance.signOut();
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      const Text(
                        "\"Helping hands are better than praying lips.\"",
                        style: TextStyle(
                            fontStyle: FontStyle.italic, color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
    );
  }

  Widget _buildStatCard(String title, int count, Color color) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          children: [
            Text(count.toString(),
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(title, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    Color color = const Color.fromARGB(255, 174, 167, 184),
  }) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(45),
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
