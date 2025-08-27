import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sharebite/database/shared_prefs.dart';
import 'package:sharebite/widgets/transaction_detail_modal.dart';
import '../widgets/footer_taskbar.dart';
import '../widgets/floating_action_button_menu.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({Key? key}) : super(key: key);

  @override
  _TransactionsScreenState createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String fullName = "User_t";
  String email = "No Email";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    loadUserDetails();
  }

  Future<void> loadUserDetails() async {
    String storedFullName = await SharedPrefs.getFullNameAsync();
    String storedEmail = await SharedPrefs.getEmailAsync();

    setState(() {
      fullName = storedFullName;
      email = storedEmail;
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Transactions"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Requests"),
            Tab(text: "Donations"),
            Tab(text: "History"),
          ],
        ),
      ),
      body: fullName.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildTransactionList("foodRequests"),
                _buildTransactionList("food_donations"),
                _buildHistoryList(), // ✅ FIXED: Fetching correctly for history
              ],
            ),
      floatingActionButton: const FloatingActionButtonMenu(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: const FooterTaskbar(),
    );
  }

  Widget _buildTransactionList(String collectionName) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection(collectionName)
          .where("contactPersonName", isEqualTo: fullName)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No transactions found."));
        }

        return _buildTransactionListView(snapshot);
      },
    );
  }

  /// ✅ FIXED HISTORY TAB TO MATCH DONOR/RECEIVER NAME ✅ ///
  Widget _buildHistoryList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("transactions")
          .where("contactPersonName", isEqualTo: fullName)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No history found."));
        }

        return ListView(
          padding: const EdgeInsets.all(10.0),
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;

            final donor = data['listingType'] == "D"
                ? data['senderName'] ?? "Unknown Donor"
                : data['contactPersonName'] ?? "Unknown Donor";

            final receiver = data['listingType'] == "D"
                ? data['contactPersonName'] ?? "Unknown Receiver"
                : data['senderName'] ?? "Unknown Receiver";

            return GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => TransactionDetailModal(
                    data: data,
                    docId: doc.id,
                    type: "History", // or just remove if not needed
                    fromHistoryTab: true, // ✅ Optional custom flag
                  ),
                );
              },
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 5,
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: const CircleAvatar(
                    backgroundColor: Colors.orangeAccent,
                    child: Icon(Icons.history, color: Colors.white),
                  ),
                  title: Text(
                    "Food: ${data['foodName'] ?? 'Unknown'}",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Quantity: ${data['quantity'] ?? 0} servings"),
                      Text("Donor: $donor"),
                      Text("Receiver: $receiver"),
                      Text("Status: Completed",
                          style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  trailing: const Icon(Icons.check_circle, color: Colors.green),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildTransactionListView(AsyncSnapshot<QuerySnapshot> snapshot) {
    return ListView(
      padding: const EdgeInsets.all(10.0),
      children: snapshot.data!.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        bool isCompleted = (data['flag_1'] == 1);
        String status = isCompleted ? "Completed" : "Pending";
        Color statusColor = isCompleted ? Colors.green : Colors.red;

        // Default values
        String donor = "Unknown Donor";
        String receiver = "Unknown Receiver";

        if (isCompleted) {
          if (fullName == data['senderName']) {
            donor = data['listingType'] == "D"
                ? fullName
                : data['contactPersonName'] ?? "Unknown Donor";
            receiver = data['listingType'] == "D"
                ? data['contactPersonName'] ?? "Unknown Receiver"
                : fullName;
          } else {
            receiver = data['listingType'] == "D"
                ? data['senderName'] ?? "Unknown Donor"
                : fullName;
            donor = data['listingType'] == "D"
                ? fullName
                : data['senderName'] ?? "Unknown Receiver";
          }
        }

        return GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => TransactionDetailModal(
                data: data,
                docId: doc.id, // ✅ pass document ID here
                type: data['listingType'] == "D" ? "Donation" : "Request",
              ),
            );
          },
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 5,
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            child: ListTile(
              contentPadding: const EdgeInsets.all(10),
              leading: const CircleAvatar(
                backgroundColor: Colors.blueAccent,
                child: Icon(Icons.fastfood, color: Colors.white),
              ),
              title: Text(
                data['foodName'] ?? "Unknown Food",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Quantity: ${data['quantity'] ?? 0} servings"),
                  Text("Donor: $donor"),
                  Text("Receiver: $receiver"),
                  Row(
                    children: [
                      const Text("Status: ",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(status,
                          style: TextStyle(
                              color: statusColor, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
              trailing: Icon(
                isCompleted ? Icons.check_circle : Icons.hourglass_empty,
                color: statusColor,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
