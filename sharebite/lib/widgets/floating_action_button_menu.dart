import 'package:flutter/material.dart';
import 'donation_form.dart'; 
import 'food_request.dart'; // Import the request form

class FloatingActionButtonMenu extends StatelessWidget {
  const FloatingActionButtonMenu({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        showModalBottomSheet(
          context: context,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.request_page),
                  title: const Text('Request'),
                  onTap: () {
                    Navigator.pop(context);
                    showRequestForm(context); // Show request form
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.volunteer_activism),
                  title: const Text('Donate'),
                  onTap: () {
                    Navigator.pop(context);
                    showDonationForm(context);
                  },
                ),
              ],
            );
          },
        );
      },
      child: const Icon(Icons.add),
    );
  }

  void showDonationForm(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const FoodDonationForm(),
    );
  }

  void showRequestForm(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const FoodRequestForm(),
    );
  }
}
