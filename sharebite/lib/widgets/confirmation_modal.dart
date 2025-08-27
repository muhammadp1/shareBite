import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sharebite/database/database.dart';
import 'package:sharebite/database/shared_prefs.dart';

class ConfirmationModal extends StatefulWidget {
  final Map<String, dynamic> data;

  const ConfirmationModal({Key? key, required this.data}) : super(key: key);

  @override
  _ConfirmationModalState createState() => _ConfirmationModalState();
}

class _ConfirmationModalState extends State<ConfirmationModal> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  String fullName = "User_h";
  String email = "No Email";
  int user_Id = 0;

  @override
  void initState() {
    super.initState();
    loadUserDetails(); // Call this when the modal is opened
  }

  @override
  void dispose() {
    nameController.dispose();
    contactController.dispose();
    super.dispose();
  }

  Future<void> acceptDonation() async {
    final String contactPersonName = nameController.text.trim();
    final String contactNumber = contactController.text.trim();

    if (contactPersonName.isEmpty || contactNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter contact details")),
      );
      return;
    }

    // Get Listing Type and Document ID
    String listingType = widget.data['listingType'];
    String documentId = listingType == "D"
        ? widget.data['donation_id'].toString() // If it's a donation
        : widget.data['request_id'].toString(); // If it's a request

    // Transaction Data
    Map<String, dynamic> transactionData = {
      "contactPersonName": contactPersonName,
      "contactNumber": contactNumber,
      "foodName": widget.data['foodName'],
      "quantity": widget.data['quantity'],
      "foodType": widget.data['foodType'],
      "pickupMethod": widget.data['pickupMethod'],
      "listingType": listingType,
      "timestamp": FieldValue.serverTimestamp(),
    };

    try {
      await DatabaseMethods.addTransaction(
        listingType: listingType, // ✅ Pass required argument
        documentId: documentId, // ✅ Pass required argument
        transactionData: transactionData, // ✅ Pass required argument
      );

      await DatabaseMethods.updateFlag(listingType, documentId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Donation Accepted!")),
      );
    } catch (e) {
      print("❌ Error accepting donation: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    }
  }

  Future<void> loadUserDetails() async {
    String storedFullName = await SharedPrefs.getFullNameAsync();
    String storedEmail = await SharedPrefs.getEmailAsync();
    int storedUserId = await SharedPrefs.getUserIdAsync();

    setState(() {
      fullName = storedFullName;
      email = storedEmail;
      user_Id = storedUserId;
      nameController.text = fullName; // Auto-fill the name field
    });

    // Log data for debugging
    print("Loaded Full Name: $storedFullName");
    print("Loaded Email: $storedEmail");
    print("Loaded User ID: $storedUserId");
    print("Listing Type: ${widget.data['listingType']}");

    if (widget.data['listingType'] == "D") {
      print("Donation ID: ${widget.data['donation_id'] ?? 'N/A'}");
    } else if (widget.data['listingType'] == "F") {
      print("Request ID: ${widget.data['request_id'] ?? 'N/A'}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            /// **Title**
            Center(
              child: Text(
                "Confirm Donation",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(height: 15),

            /// **Food Details**
            _infoRow(Icons.fastfood, "Food Name",
                widget.data['foodName'] ?? 'Unknown'),
            _infoRow(Icons.format_list_numbered, "Quantity",
                "${widget.data['quantity']} servings"),
            _infoRow(Icons.restaurant, "Food Type",
                widget.data['foodType'] ?? 'Unknown'),
            _infoRow(Icons.local_shipping, "Pickup Method",
                widget.data['pickupMethod'] ?? 'Unknown'),
            if (widget.data['listingType'] == "D")
              _infoRow(Icons.card_giftcard, "Donation ID",
                  widget.data['donation_id']?.toString() ?? 'N/A'),
            if (widget.data['listingType'] == "F")
              _infoRow(Icons.request_page, "Request ID",
                  widget.data['request_id']?.toString() ?? 'N/A'),

            const SizedBox(height: 10),

            /// **Contact Details Input**
            _inputField(nameController, "Your Name", Icons.person),
            const SizedBox(height: 10),
            _inputField(contactController, "Your Contact Number", Icons.phone,
                inputType: TextInputType.phone),

            const SizedBox(height: 20),

            /// **Action Buttons**
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey[700],
                  ),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await acceptDonation();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Text("Accept Donation"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// **Reusable Info Row (Icon + Label + Value)**
  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 20),
          const SizedBox(width: 10),
          Text(
            "$label: ",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// **Reusable Input Field**
  Widget _inputField(
      TextEditingController controller, String label, IconData icon,
      {TextInputType inputType = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: inputType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
