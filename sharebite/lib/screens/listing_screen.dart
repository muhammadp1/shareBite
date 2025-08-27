import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:sharebite/widgets/floating_action_button_menu.dart';
import 'package:sharebite/widgets/location_header.dart';
import '../widgets/footer_taskbar.dart';
import 'package:sharebite/widgets/listing_detail_modal.dart';

class ListingScreen extends StatefulWidget {
  const ListingScreen({Key? key}) : super(key: key);

  @override
  _ListingScreenState createState() => _ListingScreenState();
}

class _ListingScreenState extends State<ListingScreen> {
  String selectedFoodType = "All"; // Veg, Non-Veg, or Both
  String selectedDelivery = "Any"; // Self-Pickup, Need Volunteer
  String listingType = "Requests"; // Requests or Donations
  String selectedLocation = "Select Location"; // Default location selection

  final TextEditingController _locationController = TextEditingController();

  final List<String> locations = [
    "Select Location",
    "Mumbai",
    "Delhi",
    "Bangalore",
    "Hyderabad",
    "Chennai",
    "Kolkata"
  ]; // Example location list (can be fetched dynamically)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: (AppBar(title: const Text("Listings"))),
      body: Column(
        children: [
          /// **Filters Section**
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                /// **Location Selector (Zomato-style)**
                TextFormField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    labelText: "Location",
                    prefixIcon:
                        const Icon(Icons.location_on, color: Colors.red),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onTap: () {
                    _showLocationPicker(); // Show location picker when tapped
                  },
                  readOnly: false, // Allow user to type
                  onChanged: (value) {
                    setState(() {
                      selectedLocation = value;
                    });
                  },
                ),

                const SizedBox(height: 10),

                /// **Food Type & Delivery Dropdowns**
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    /// **Food Type Dropdown**
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedFoodType,
                        decoration: _dropdownDecoration("Food Type"),
                        items: ["All", "Veg", "Non-Veg"].map((String type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() => selectedFoodType = newValue!);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),

                    /// **Delivery Type Dropdown**
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedDelivery,
                        decoration: _dropdownDecoration("Delivery Method"),
                        items: ["Any", "Self-Pickup", "Need Volunteer"]
                            .map((String method) {
                          return DropdownMenuItem(
                            value: method,
                            child: Text(method),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() => selectedDelivery = newValue!);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          /// **Request/Donation Toggle**
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text("Requests"),
                  selected: listingType == "Requests",
                  selectedColor: Colors.green,
                  onSelected: (bool selected) {
                    setState(() => listingType = "Requests");
                  },
                ),
                const SizedBox(width: 10),
                ChoiceChip(
                  label: const Text("Donations"),
                  selected: listingType == "Donations",
                  selectedColor: Colors.blue,
                  onSelected: (bool selected) {
                    setState(() => listingType = "Donations");
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          /// **Listings**
          Expanded(
            child: StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection(listingType == "Requests"
                      ? "foodRequests"
                      : "food_donations")
                  .snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No listings available"));
                }

                var filteredDocs = snapshot.data!.docs.where((doc) {
                  var data = doc.data() as Map<String, dynamic>;
                  if (data["flag_1"] != 0)
                    return false; //added this line to display only listings with flag_1 set to 0
                  // **Apply food type filter correctly**
                  if (selectedFoodType != "All") {
                    if (listingType == "Requests") {
                      if (data["foodType"] != selectedFoodType) return false;
                    } else {
                      // Convert dropdown value ("Veg"/"Non-Veg") to boolean
                      bool selectedVeg = selectedFoodType == "Veg";
                      if (data["isVeg"] != selectedVeg) return false;
                    }
                  }

                  // **Apply delivery filter correctly**
                  if (selectedDelivery != "Any") {
                    if (listingType == "Requests") {
                      // Requests collection uses "pickupMethod" (String)
                      if (selectedDelivery == "Self-Pickup" &&
                          data["pickupMethod"] != "Self-Pickup") return false;
                      if (selectedDelivery == "Need Volunteer" &&
                          data["pickupMethod"] != "Home Delivery") return false;
                    } else {
                      // Donations collection uses "selfDelivery" (Boolean)
                      if (selectedDelivery == "Self-Pickup" &&
                          data["selfDelivery"] != true) return false;
                      if (selectedDelivery == "Need Volunteer" &&
                          data["selfDelivery"] != false) return false;
                    }
                  }

                  // **Apply location filter**
                  if (selectedLocation != "Select Location" &&
                      data["location"] != selectedLocation) {
                    return false;
                  }

                  return true;
                }).toList();

                return ListView.builder(
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    var data =
                        filteredDocs[index].data() as Map<String, dynamic>;
                    return GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => ListingDetailModal(data: data),
                        );
                      },
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        elevation: 5,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // **Image**
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(15)),
                              child: data["imageUrls"] != null &&
                                      (data["imageUrls"] as List).isNotEmpty
                                  ? Image.network(
                                      data["imageUrls"][0],
                                      height: 160,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      height: 160,
                                      color: Colors.grey[300],
                                      child: const Center(
                                          child: Icon(Icons.fastfood,
                                              size: 50, color: Colors.grey)),
                                    ),
                            ),

                            // **Food Details**
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(data["foodName"] ?? "Unknown",
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Icon(
                                          data["foodType"] == "Veg"
                                              ? Icons.eco
                                              : Icons.local_fire_department,
                                          color: data["foodType"] == "Veg"
                                              ? Colors.green
                                              : Colors.red,
                                          size: 18),
                                      const SizedBox(width: 5),
                                      Text(
                                          "${data["foodType"] ?? ""} • ${data["quantity"]} servings",
                                          style: TextStyle(
                                              color: Colors.grey[700])),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                          data["pickupMethod"] == "Self-Pickup"
                                              ? Icons.directions_walk
                                              : Icons.delivery_dining,
                                          color: Colors.orange,
                                          size: 18),
                                      const SizedBox(width: 5),
                                      Text(
                                          data["pickupMethod"] == "Self-Pickup"
                                              ? "Self-Pickup"
                                              : "Need Volunteer",
                                          style: TextStyle(
                                              color: Colors.grey[700])),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(Icons.location_on,
                                          color: Colors.blue, size: 18),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                            data["location"] ?? "No location",
                                            style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500),
                                            overflow: TextOverflow.ellipsis),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: const FloatingActionButtonMenu(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: const FooterTaskbar(),
    );
  }

  /// **Dropdown Input Decoration**
  InputDecoration _dropdownDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  /// **Location Picker Dialog**
  void _showLocationPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SizedBox(
          height: 300,
          child: ListView.builder(
            itemCount: locations.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(locations[index]),
                onTap: () {
                  setState(() {
                    selectedLocation = locations[index];
                  });
                  Navigator.pop(context);
                },
              );
            },
          ),
        );
      },
    );
  }
}
