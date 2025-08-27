import 'package:flutter/material.dart';
import 'package:sharebite/widgets/confirmation_modal.dart';

class ListingDetailModal extends StatelessWidget {
  final Map<String, dynamic> data;

  const ListingDetailModal({Key? key, required this.data}) : super(key: key);
  String formatFoodLastTill(String? rawTime) {
    if (rawTime == null || rawTime.isEmpty) return "N/A";

    try {
      final parts = rawTime.split(":");
      int hour = int.parse(parts[0]);
      int minute = parts.length > 1 ? int.parse(parts[1]) : 0;

      final dt = DateTime(0, 1, 1, hour, minute);
      return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return "Invalid Time";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // **Image**
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: data["imageUrls"] != null &&
                        (data["imageUrls"] as List).isNotEmpty
                    ? Image.network(
                        data["imageUrls"][0], // First image from the list
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        height: 200,
                        color: Colors.grey[300], // Placeholder color
                        child: const Center(
                            child: Icon(Icons.fastfood,
                                size: 50, color: Colors.grey)),
                      ),
              ),

              const SizedBox(height: 15),

              // **Food Name**
              Text(
                data["foodName"] ?? "Unknown Food",
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              // **Food Type & Quantity**
              Row(
                children: [
                  Icon(
                    data["foodType"] == "Veg"
                        ? Icons.eco
                        : Icons.local_fire_department,
                    color:
                        data["foodType"] == "Veg" ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 5),
                  Text(
                      "${data["foodType"] ?? "N/A"} • ${data["quantity"]} servings"),
                ],
              ),

              const SizedBox(height: 10),

              // **Food Last Till**
              // **Food Last Till**
              Row(
                children: [
                  const Icon(Icons.timelapse, color: Colors.purple),
                  const SizedBox(width: 5),
                  Text(
                    "Food Last Till: ${formatFoodLastTill(data["foodLastTill"])}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // **Delivery Method**
              Row(
                children: [
                  Icon(
                    data["pickupMethod"] == "Self-Delivery"
                        ? Icons.directions_walk
                        : data["pickupMethod"] == "Need Volunteer"
                            ? Icons.volunteer_activism
                            : Icons.sync,
                    color: Colors.orange,
                  ),
                  const SizedBox(width: 5),
                  Text(data["pickupMethod"] ?? "N/A"),
                ],
              ),

              const SizedBox(height: 10),

              // **Username Field (Contact Person Name)**
              Row(
                children: [
                  const Icon(Icons.person, color: Colors.blue),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      data["contactPersonName"] ?? "No contact name",
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // **Contact Number**
              Row(
                children: [
                  const Icon(Icons.phone, color: Colors.green),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      data["contactPersonNumber"] ?? "No contact number",
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // **Location**
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.red),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      data["location"] ?? "No location",
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // **Description**
              Text(
                "Details",
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              Text(
                data["foodDetails"] ?? "No description available",
                style: const TextStyle(color: Colors.black87),
              ),

              const SizedBox(height: 20),

              // **Proceed Button**
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled:
                          true, // Allows modal to adjust for keyboard
                      shape: const RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      builder: (context) => Padding(
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.of(context)
                              .viewInsets
                              .bottom, // Adjusts for keyboard
                        ),
                        child: ConfirmationModal(data: data),
                      ),
                    );
                  },
                  child: const Text("Proceed",
                      style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
