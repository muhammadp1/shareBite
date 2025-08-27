import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sharebite/database/shared_prefs.dart';
import 'package:sharebite/database/database.dart';

class FoodRequestForm extends StatefulWidget {
  const FoodRequestForm({Key? key}) : super(key: key);

  @override
  _FoodRequestFormState createState() => _FoodRequestFormState();
}

class _FoodRequestFormState extends State<FoodRequestForm> {
  final _formKey = GlobalKey<FormState>();
  String foodType = "Veg";
  int? quantity;
  String? location;
  String? contactPersonName;
  String? contactPersonNumber;
  String pickupMethod = "Self-Pickup";
  String fullName = "User_h";
  String email = "No Email";
  final TextEditingController _contactPersonController =
      TextEditingController();
  final TextEditingController _contactNumberController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    loadUserDetails();
  }

  Future<void> loadUserDetails() async {
    String storedFullName = await SharedPrefs.getFullNameAsync();
    String storedEmail = await SharedPrefs.getEmailAsync();

    print("Loaded Full Name on RequestForm: $storedFullName");
    print("Loaded Email on RequestForm: $storedEmail");

    setState(() {
      fullName = storedFullName;
      email = storedEmail;
      _contactPersonController.text = fullName;
    });
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      Map<String, dynamic> requestData = {
        "foodType": foodType,
        "quantity": quantity,
        "location": location,
        "contactPersonName": _contactPersonController.text,
        "contactPersonNumber": _contactNumberController.text,
        "pickupMethod": pickupMethod,
        "timestamp": FieldValue.serverTimestamp(),
      };

      try {
        await DatabaseMethods().submitFoodRequest(requestData);
        Fluttertoast.showToast(msg: "Food Request Submitted Successfully!");
        Navigator.pop(context);
      } catch (e) {
        Fluttertoast.showToast(msg: "Error submitting request: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return SafeArea(
          child: SingleChildScrollView(
            controller: scrollController,
            child: Padding(
              padding: EdgeInsets.only(
                top: 16.0,
                left: 16.0,
                right: 16.0,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16.0,
              ),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// **Header with Close Button**
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Request Food",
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

                        /// **Food Type Selection**
                        const Text("Select Food Type",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Wrap(
                          spacing: 10,
                          children: ["Veg", "Non-Veg", "Both"].map((type) {
                            return ChoiceChip(
                              label: Text(type),
                              selected: foodType == type,
                              selectedColor: Colors.green,
                              onSelected: (selected) {
                                setState(() => foodType = type);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 10),

                        /// **Quantity**
                        const Text("Quantity",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        TextFormField(
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(hintText: "Enter quantity"),
                          validator: (value) =>
                              value!.isEmpty ? "Required" : null,
                          onSaved: (value) => quantity = int.tryParse(value!),
                        ),
                        const SizedBox(height: 10),

                        /// **Location**
                        const Text("Location",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        TextFormField(
                          decoration:
                              const InputDecoration(hintText: "Enter location"),
                          validator: (value) =>
                              value!.isEmpty ? "Required" : null,
                          onSaved: (value) => location = value,
                        ),
                        const SizedBox(height: 10),

                        /// **Contact Person Name**
                        const Text("Contact Person Name",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        TextFormField(
                          controller: _contactPersonController,
                          decoration: const InputDecoration(
                            hintText: "Enter contact person name",
                          ),
                        ),
                        const SizedBox(height: 10),

                        /// **Contact Number**
                        const Text("Contact Number",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        TextFormField(
                          controller: _contactNumberController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                              hintText: "Enter phone number"),
                          validator: (value) =>
                              value!.isEmpty ? "Required" : null,
                        ),
                        const SizedBox(height: 10),

                        /// **Pickup Method**
                        const Text("Pickup Method",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Wrap(
                          spacing: 10,
                          children: ["Self-Pickup", "Home Delivery", "Both"]
                              .map((method) {
                            return ChoiceChip(
                              label: Text(method),
                              selected: pickupMethod == method,
                              selectedColor: Colors.blue,
                              onSelected: (selected) {
                                setState(() => pickupMethod = method);
                              },
                            );
                          }).toList(),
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
                            onPressed: _submitForm,
                            child: const Text("Submit"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
