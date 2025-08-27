import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sharebite/screens/signin_screen.dart';
import 'package:sharebite/screens/profile_screen.dart'; // ✅ Add this import

class LocationHeader extends StatelessWidget {
  final Map<String, dynamic> userDetails;
  const LocationHeader({Key? key, required this.userDetails}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: DropdownButton<String>(
        value: "Current Location",
        items: const [
          DropdownMenuItem(
              value: "Current Location", child: Text("Current Location")),
          DropdownMenuItem(
              value: "Other Location", child: Text("Other Location")),
        ],
        onChanged: (value) {
          Fluttertoast.showToast(msg: "Location changed to $value");
        },
      ),
      centerTitle: true,
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.person),
          onSelected: (value) async {
            if (value == "Profile") {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            } else if (value == "Logout") {
              SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.clear();

              Fluttertoast.showToast(msg: "Logged out successfully!");

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const SignInScreen()),
                (route) => false,
              );
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: "Profile", child: Text("Profile")),
            const PopupMenuItem(value: "Logout", child: Text("Logout")),
          ],
        ),
      ],
    );
  }
}
