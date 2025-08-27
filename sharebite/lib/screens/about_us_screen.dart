import 'package:flutter/material.dart';
import 'package:sharebite/widgets/floating_action_button_menu.dart';
import '../widgets/footer_taskbar.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("About Us")),
      body: const Center(
        child: Text(
          "This is the About Us screen!",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: const FloatingActionButtonMenu(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: const FooterTaskbar(), // Footer added here
    );
  }
}
