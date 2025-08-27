import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class DatabaseMethods {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  //final FirebaseAuth _auth = FirebaseAuth.instance;

//login method
  final DocumentReference counterRef_l =
      FirebaseFirestore.instance.collection('counters').doc('user_counter');

  Future<int> _getNextUserId() async {
    try {
      return await FirebaseFirestore.instance
          .runTransaction((transaction) async {
        DocumentSnapshot counterSnapshot = await transaction.get(counterRef_l);

        int currentId =
            counterSnapshot.exists ? (counterSnapshot['count'] as int) : 0;

        int newId = currentId + 1;

        transaction.set(
            counterRef_l, {'count': newId}, SetOptions(merge: true));

        return newId;
      });
    } catch (e) {
      print("Error getting next user ID: $e");
      return DateTime.now().millisecondsSinceEpoch; // Fallback unique ID
    }
  }

  Future<void> addUserDetails(Map<String, dynamic> userData) async {
    try {
      print("Generating user ID...");
      int userId = await _getNextUserId(); // Generate unique ID

      userData['user_id'] = userId; // Add generated user ID to user data

      await _firestore.collection('users').doc(userId.toString()).set(userData);

      print("User added successfully with ID: $userId");
    } catch (e) {
      print("Error adding user: $e");
      throw e;
    }
  }

  /// Registers a Google user in the `users` collection.
  Future<void> registerGoogleUser(User? user) async {
    try {
      if (user != null) {
        // Check if user already exists in the 'users' collection
        QuerySnapshot snapshot = await _firestore
            .collection('users')
            .where('email', isEqualTo: user.email)
            .get();

        if (snapshot.docs.isEmpty) {
          // User does not exist, so create a new record
          await _firestore.collection('users').add({
            'email': user.email,
            'name': user.displayName,
            'password':
                'defaultPassword', // Set a default or generated password
            'uid': user.uid,
          });
        }
      }
    } catch (e) {
      print("Error registering Google user: $e");
      rethrow; // Pass the error back to handle it in the calling function
    }
  }

  // Direct query method to check user credentials
  Future<Map<String, dynamic>?> signInWithEmailPassword(
      String email, String password) async {
    try {
      // Query to find a document where email matches
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        // Get the first user document
        DocumentSnapshot userDoc = snapshot.docs[0];

        // Retrieve stored password
        String storedPassword = userDoc['password'];

        // Compare entered password with stored password
        if (password == storedPassword) {
          // Return user details if sign-in is successful
          return {
            "full_name": userDoc['full_name'],
            "email": userDoc['email'],
            "password":
                userDoc['password'], // Ideally, don't send this directly
          };
        } else {
          return null; // Incorrect password
        }
      } else {
        return null; // No user found with that email
      }
    } catch (e) {
      // Handle any Firestore errors
      print("Error during sign-in: $e");
      return null; // Error during query
    }
  }

//food donation listings
  final CollectionReference foodDonations =
      FirebaseFirestore.instance.collection('food_donations');
  final DocumentReference counterRef =
      FirebaseFirestore.instance.collection('counters').doc('donation_counter');

  Future<int> _getNextDonationId() async {
    try {
      return await FirebaseFirestore.instance
          .runTransaction((transaction) async {
        DocumentSnapshot counterSnapshot = await transaction.get(counterRef);

        int currentId =
            counterSnapshot.exists ? (counterSnapshot['count'] as int) : 0;

        int newId = currentId + 1;

        transaction.set(counterRef, {'count': newId}, SetOptions(merge: true));

        return newId;
      });
    } catch (e) {
      print("Error getting next donation ID: $e");
      return DateTime.now().millisecondsSinceEpoch; // Fallback unique ID
    }
  }

  Future<void> addFoodDonation({
    required String foodName,
    required bool isVeg,
    required String foodDetails,
    required int quantity,
    required DateTime foodDate,
    required TimeOfDay foodTime,
    required TimeOfDay foodLastTill,
    required String location,
    required bool selfDelivery,
    required bool isPersonal,
    required String contactPersonName,
    required String contactPersonNumber,
    required List<String> imageUrls,
  }) async {
    try {
      int donationId = await _getNextDonationId(); // Generate unique ID

      await foodDonations.doc(donationId.toString()).set({
        'donation_id': donationId, // Unique Primary Key
        'foodName': foodName,
        'foodType': isVeg ? "Veg" : "Non-Veg",
        'foodDetails': foodDetails,
        'quantity': quantity,
        'foodDate': foodDate.toIso8601String(),
        'foodTime': '${foodTime.hour}:${foodTime.minute}',
        'foodLastTill': '${foodLastTill.hour}:${foodLastTill.minute}',
        'location': location,
        'pickupMethod': selfDelivery ? "Self-Pickup" : "Home Delivery",
        'isPersonal': isPersonal,
        'contactPersonName': contactPersonName,
        'contactPersonNumber': contactPersonNumber,
        'imageUrls': imageUrls,
        'timestamp': FieldValue.serverTimestamp(), // Sorting
        'flag_1': 0, // Default value
        'flag_2': 0, // Default value
        'listingType': "D", // Default value
      });

      print("Donation added successfully with ID: $donationId");
    } catch (e) {
      print("Error adding food donation: $e");
    }
  }

//home screen display cards

  Future<List<Map<String, dynamic>>> fetchFoodDonations() async {
    try {
      QuerySnapshot snapshot =
          await _firestore.collection('food_donations').get();

      List<Map<String, dynamic>> fetchedCards = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

        return {
          'image': (data['imageUrls'] != null && data['imageUrls'].isNotEmpty)
              ? data['imageUrls'][0] // Taking the first image from array
              : 'assets/placeholder.jpg',
          'title': data['foodName'] ?? "Unknown Food",
          'description':
              "Quantity: ${data['quantity']} | Last Till: ${data['foodLastTill']} | Contact: ${data['contactPersonName']} (${data['contactPersonNumber']})",
          'isVeg': data['isVeg'] ?? true, // Default to Veg if not specified
          'selfDelivery':
              data['selfDelivery'] ?? true, // Default to Self-Delivery
        };
      }).toList();

      return fetchedCards;
    } catch (e) {
      print("Error fetching data: $e");
      return [];
    }
  }

  final CollectionReference foodRequests =
      FirebaseFirestore.instance.collection("foodRequests");

  /// this method adds the food request to the collection
  Future<void> submitFoodRequest(Map<String, dynamic> requestData) async {
    try {
      // 🔹 Fetch the last request_id and increment it
      int newRequestId = await _getNextRequestId();

      // 🔹 Add new request with auto-incremented request_id & default flags
      requestData.addAll({
        "request_id": newRequestId, // Auto-incremented request_id
        "flag_1": 0, // Default flag_1
        "flag_2": 0, // Default flag_2
        "listingType": "F", // Default listingType
      });

      // 🔹 Use request_id as document ID
      await foodRequests.doc(newRequestId.toString()).set(requestData);

      print("✅ Food Request Submitted Successfully with ID: $newRequestId");
    } catch (e) {
      print("❌ Error submitting food request: $e");
      throw e;
    }
  }

// 🔹 Get the next request_id by fetching the last request_id
  Future<int> _getNextRequestId() async {
    try {
      // Query the last request_id
      QuerySnapshot snapshot = await foodRequests
          .orderBy("request_id", descending: true) // Get latest request first
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        int lastRequestId = snapshot.docs.first["request_id"];
        return lastRequestId + 1; // Increment by 1
      } else {
        return 1; // If no requests exist, start from 1
      }
    } catch (e) {
      print("❌ Error fetching last request_id: $e");
      return 1; // Fallback in case of error
    }
  }

  /// **Fetch Food Requests**
  Stream<List<Map<String, dynamic>>> getFoodRequests() {
    return _firestore.collection("foodRequests").snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return {
          "contactPersonName": doc["contactPersonName"] ?? "Unknown",
          "contactPersonNumber": doc["contactPersonNumber"] ?? "N/A",
          "foodType": doc["foodType"] ?? "Unknown",
          "location": doc["location"] ?? "Unknown",
          "pickupMethod": doc["pickupMethod"] ?? "Unknown",
          "quantity": doc["quantity"] ?? 0,
          "timestamp": doc["timestamp"] ?? Timestamp.now(),
        };
      }).toList();
    });
  }

  /// **Fetch Food Donations**
  Stream<List<Map<String, dynamic>>> getFoodDonations() {
    return _firestore.collection("food_donations").snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return {
          "contactPersonName": doc["contactPersonName"] ?? "Unknown",
          "contactPersonNumber": doc["contactPersonNumber"] ?? "N/A",
          "foodName": doc["foodName"] ?? "Unknown",
          "foodDetails": doc["foodDetails"] ?? "No details",
          "foodType": doc["isVeg"] ? "Veg" : "Non-Veg",
          "foodDate": doc["foodDate"] ?? "Unknown",
          "foodTime": doc["foodTime"] ?? "Unknown",
          "foodLastTill": doc["foodLastTill"] ?? "Unknown",
          "location": doc["location"] ?? "Unknown",
          "quantity": doc["quantity"] ?? 0,
          "selfDelivery": doc["selfDelivery"] ?? false,
          "imageUrls": doc["imageUrls"] ?? [],
          "isPersonal": doc["isPersonal"] ?? true,
          "timestamp": doc["timestamp"] ?? Timestamp.now(),
        };
      }).toList();
    });
  }

  ///fetch the next transaction_id
  static Future<int> getNextTransactionId() async {
    final counterRef =
        _firestore.collection('counters').doc('transaction_counter');
    final snapshot = await counterRef.get();

    if (snapshot.exists) {
      final current = snapshot.data()?['count'] ?? 0;
      await counterRef.update({'count': current + 1});
      return current + 1;
    } else {
      await counterRef.set({'count': 1});
      return 1;
    }
  }

  /// ✅ **1. Add Transaction to 'transactions' Collection**
  static Future<void> addTransaction({
    required String listingType, // "D" or "F"
    required String documentId,
    required Map<String, dynamic> transactionData,
  }) async {
    try {
      final docRef = listingType == "D"
          ? _firestore.collection("food_donations").doc(documentId)
          : _firestore.collection("foodRequests").doc(documentId);

      final docSnapshot = await docRef.get();

      if (!docSnapshot.exists) {
        throw Exception("Listing not found for ID: $documentId");
      }

      final listingData = docSnapshot.data() as Map<String, dynamic>;

      final senderName = listingData['contactPersonName'] ?? "Unknown";
      final senderNumber = listingData['contactPersonNumber'] ?? "Unknown";

      final receiverName = transactionData['receiverName'] ?? "Unknown";
      final receiverNumber = transactionData['receiverNumber'] ?? "Unknown";

      if (listingType == "D") {
        transactionData["donation_id"] = documentId;
      } else {
        transactionData["request_id"] = documentId;
      }

      transactionData["senderName"] = senderName;
      transactionData["senderNumber"] = senderNumber;
      transactionData["receiverName"] = receiverName;
      transactionData["receiverNumber"] = receiverNumber;
      transactionData["listingType"] = listingType;

      // 🔢 Get next transaction_id
      int transactionId = await getNextTransactionId();
      transactionData["transaction_id"] = transactionId;

      // 📦 Save to "transactions" with custom docId
      await _firestore
          .collection("transactions")
          .doc(transactionId.toString())
          .set(transactionData);

      // ✅ Update the original document (flag and transaction_id)
      await docRef.update({
        "flag_1": 1,
        "transaction_id": transactionId,
      });

      print("✅ Transaction added with ID: $transactionId");
    } catch (e) {
      print("❌ Error adding transaction: $e");
      throw e;
    }
  }

  /// ✅ **2. Update Flag in Either 'food_donations' or 'food_requests'**
  static Future<void> updateFlag(String listingType, String documentId) async {
    String collectionName =
        (listingType == "D") ? "food_donations" : "foodRequests";
    await _firestore
        .collection(collectionName)
        .doc(documentId)
        .update({"flag_1": 1});
  }

  /// this is the method in which the stories content for home screen is fetched
  Future<List<Map<String, dynamic>>> fetchAllBlogs() async {
    try {
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance.collection('blogs').get();

      List<Map<String, dynamic>> blogList = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'blog_id': doc.id,
          'title': data['title'] ?? '',
          'content': data['content'] ?? '',
          'file_url': data['file_url'] ?? '',
          'username': data['username'] ?? '',
          'useremail': data['useremail'] ?? '',
        };
      }).toList();

      return blogList;
    } catch (e) {
      print("Error fetching blogs: $e");
      return [];
    }
  }
}

class BlogService {
  static final CollectionReference blogCollection =
      FirebaseFirestore.instance.collection('blogs');

  // 🔹 Public method to add a blog
  static Future<void> addBlog(
      {required int blogId,
      required String title,
      required String content,
      required String fileUrl,
      required String username,
      required String useremail}) async {
    try {
      int newBlogId = await getNextBlogId(); // Get the next blog ID

      Map<String, dynamic> blogData = {
        "blog_id": newBlogId,
        "title": title,
        "content": content,
        "file_url": fileUrl,
        "username": username,
        "useremail": useremail,
        "timestamp": FieldValue.serverTimestamp(),
      };

      // 🔹 Store using blog_id as document ID
      await blogCollection.doc(newBlogId.toString()).set(blogData);

      print("✅ Blog submitted successfully with ID: $newBlogId");
    } catch (e) {
      print("❌ Error submitting blog: $e");
      throw e;
    }
  }

  // 🔹 Private helper to get the next blog_id
  static Future<int> getNextBlogId() async {
    try {
      QuerySnapshot snapshot = await blogCollection
          .orderBy("blog_id", descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        int lastId = snapshot.docs.first["blog_id"];
        return lastId + 1;
      } else {
        return 1;
      }
    } catch (e) {
      print("❌ Error getting next blog ID: $e");
      return 1;
    }
  }
}
