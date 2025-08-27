import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sharebite/database/cloudinary_service.dart';
import 'package:sharebite/database/database.dart';
import 'dart:io';

import 'package:sharebite/database/shared_prefs.dart';

//import 'package:firebase_storage/firebase_storage.dart';

class FoodDonationForm extends StatefulWidget {
  const FoodDonationForm({Key? key}) : super(key: key);

  @override
  _FoodDonationFormState createState() => _FoodDonationFormState();
}

class _FoodDonationFormState extends State<FoodDonationForm> {
  String fullName = "User_h";
  String email = "No Email";
  final TextEditingController _contactPersonController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    loadUserDetails();
  }

  Future<void> loadUserDetails() async {
    String storedFullName = await SharedPrefs.getFullNameAsync();
    String storedEmail = await SharedPrefs.getEmailAsync();

    print("Loaded Full Name on HomeScreen: $storedFullName"); // Debugging
    print("Loaded Email on HomeScreen: $storedEmail");

    setState(() {
      fullName = storedFullName;
      email = storedEmail;
      _contactPersonController.text = fullName;
    });
  }

  final _formKey = GlobalKey<FormState>();
  String? foodName;
  String? contactPersonName;
  String? contactPersonNumber;
  bool isVeg = true;
  String? foodDetails;
  int? quantity;
  DateTime? foodDate;
  TimeOfDay? foodTime;
  TimeOfDay? foodLastTill;
  String? location;
  bool selfDelivery = true;
  bool isPersonal = true;
  List<File> imageFiles = [];

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        foodDate = picked;
      });
    }
  }

  Future<void> _pickTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        foodTime = picked;
      });
    }
  }

  Future<void> _pickLastTill() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        foodLastTill = picked;
      });
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile>? pickedFiles = await picker.pickMultiImage();

    if (pickedFiles != null) {
      setState(() {
        imageFiles = pickedFiles.map((file) => File(file.path)).toList();
      });
    }
  }

  Future<List<String>> _uploadImages() async {
    List<String> downloadUrls = [];
    CloudinaryService cloudinaryService = CloudinaryService();

    try {
      for (var image in imageFiles) {
        String? imageUrl = await cloudinaryService.uploadImage(image);
        if (imageUrl != null) {
          downloadUrls.add(imageUrl);
        }
      }
    } catch (e) {
      print("Error uploading images: $e");
    }

    return downloadUrls;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 16.0,
            left: 16.0,
            right: 16.0,
            bottom: 16.0,
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600, minHeight: 0),
            child: SingleChildScrollView(
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// **Header with Close Button**
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Food Donation",
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 28),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const Divider(),

                      /// **Form Fields**
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Food Name",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            TextFormField(
                              decoration: const InputDecoration(
                                  hintText: "Enter food name"),
                              onChanged: (value) => foodName = value,
                            ),
                            const SizedBox(height: 10),

                            const Text("Food Type",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Row(
                              children: [
                                ChoiceChip(
                                  label: const Text("Veg"),
                                  selected: isVeg,
                                  selectedColor: Colors.green,
                                  onSelected: (selected) {
                                    setState(() {
                                      isVeg = true;
                                    });
                                  },
                                ),
                                const SizedBox(width: 10),
                                ChoiceChip(
                                  label: const Text("Non-Veg"),
                                  selected: !isVeg,
                                  selectedColor: Colors.red,
                                  onSelected: (selected) {
                                    setState(() {
                                      isVeg = false;
                                    });
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            const Text("Food Details (max 300 words)",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            TextFormField(
                              maxLines: 4,
                              maxLength: 300,
                              decoration: const InputDecoration(
                                  hintText: "Enter details"),
                              onChanged: (value) => foodDetails = value,
                            ),
                            const SizedBox(height: 10),

                            const Text("Quantity",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            TextFormField(
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                  hintText: "Enter quantity"),
                              onChanged: (value) =>
                                  quantity = int.tryParse(value),
                            ),
                            const SizedBox(height: 10),

                            /// **Date & Time Selection**
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _pickDate,
                                    child: Text(foodDate == null
                                        ? "Select Date"
                                        : "${foodDate!.toLocal()}"
                                            .split(' ')[0]),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _pickTime,
                                    child: Text(foodTime == null
                                        ? "Select Time"
                                        : foodTime!.format(context)),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _pickLastTill,
                                    child: Text(foodLastTill == null
                                        ? "Food Last Till"
                                        : foodLastTill!.format(context)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            const Text("Location",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            TextFormField(
                              decoration: const InputDecoration(
                                  hintText: "Enter location"),
                              onChanged: (value) => location = value,
                            ),
                            const SizedBox(height: 10),

                            SwitchListTile(
                              title: Text(selfDelivery
                                  ? "Self-Delivery"
                                  : "Need Volunteer"),
                              value: selfDelivery,
                              activeColor: Colors.green,
                              inactiveThumbColor: Colors.red,
                              onChanged: (value) {
                                setState(() {
                                  selfDelivery = value;
                                });
                              },
                            ),
                            const SizedBox(height: 10),

                            SwitchListTile(
                              title: Text(isPersonal
                                  ? "Personal Donation"
                                  : "By Event"),
                              value: isPersonal,
                              activeColor: Colors.blue,
                              inactiveThumbColor: Colors.orange,
                              onChanged: (value) {
                                setState(() {
                                  isPersonal = value;
                                });
                              },
                            ),
                            const SizedBox(height: 10),
                            const Text("Contact Person Name",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            TextFormField(
                              controller: _contactPersonController,
                              readOnly: true, // Makes the field uneditable
                              decoration: const InputDecoration(
                                hintText: "Enter contact person name",
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text("Contact Person Number",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            TextFormField(
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                  hintText: "Enter contact number"),
                              onChanged: (value) => contactPersonNumber = value,
                            ),
                            const SizedBox(height: 10),
                            const SizedBox(height: 20),

                            /// **Upload Photos**
                            const Text("Upload Photos (Optional)",
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            ElevatedButton(
                              onPressed: _pickImage,
                              child: const Text("Select Images"),
                            ),
                            const SizedBox(height: 10),

                            if (imageFiles.isNotEmpty)
                              SizedBox(
                                height: 100,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: imageFiles.length,
                                  itemBuilder: (context, index) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 5),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.file(imageFiles[index],
                                            width: 80,
                                            height: 80,
                                            fit: BoxFit.cover),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            const SizedBox(height: 20),

                            /// **Submit Button**
                            Center(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 50, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20)),
                                ),
                                onPressed: () async {
                                  if (_formKey.currentState!.validate()) {
                                    List<String> uploadedImageUrls =
                                        await _uploadImages(); // Handle image upload here if needed

                                    await DatabaseMethods().addFoodDonation(
                                      foodName: foodName ?? "",
                                      isVeg: isVeg,
                                      foodDetails: foodDetails ?? "",
                                      quantity: quantity ?? 1,
                                      foodDate: foodDate ?? DateTime.now(),
                                      foodTime: foodTime ?? TimeOfDay.now(),
                                      foodLastTill:
                                          foodLastTill ?? TimeOfDay.now(),
                                      location: location ?? "",
                                      selfDelivery: selfDelivery,
                                      isPersonal: isPersonal,
                                      contactPersonName: fullName,
                                      contactPersonNumber:
                                          contactPersonNumber ?? "",
                                      imageUrls: uploadedImageUrls,
                                    );

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(
                                              "Food Donation Submitted Successfully!")),
                                    );

                                    Navigator.pop(context);
                                  }
                                },
                                child: const Text("Submit"),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
