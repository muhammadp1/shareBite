import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class FooterTaskbar extends StatelessWidget {
  const FooterTaskbar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8.0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // Home Button
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              Navigator.pushNamed(context, '/home_screen');
              Fluttertoast.showToast(
                msg: "Home clicked",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
            },
          ),

          // Listing Button
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () {
              Navigator.pushNamed(context, '/listing');
              Fluttertoast.showToast(
                msg: "Listing clicked",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
            },
          ),

          const SizedBox(width: 48), // Space for Floating Action Button

          // Blog Button
          IconButton(
            icon: const Icon(Icons.article),
            onPressed: () {
              Navigator.pushNamed(context, '/blog');
              Fluttertoast.showToast(
                msg: "Blog clicked",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
            },
          ),

          // Transactions Button
          IconButton(
            icon: const Icon(
                Icons.receipt_long), // Changed icon to represent transactions
            onPressed: () {
              Navigator.pushNamed(
                  context, '/transactions'); // Navigate to Transactions page
              Fluttertoast.showToast(
                msg: "Transactions clicked",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
            },
          ),
        ],
      ),
    );
  }
}
