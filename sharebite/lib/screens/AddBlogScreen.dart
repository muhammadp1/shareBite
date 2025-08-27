import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sharebite/database/cloudinary_service.dart';
import 'package:sharebite/database/database.dart';
import 'package:sharebite/database/shared_prefs.dart'; // Make sure this is imported

class AddBlogModal extends StatefulWidget {
  const AddBlogModal({super.key});

  @override
  State<AddBlogModal> createState() => _AddBlogModalState();
}

class _AddBlogModalState extends State<AddBlogModal> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();

  XFile? _selectedImage;
  XFile? _selectedVideo;

  String fullName = "User_b";
  String email = "No Email";

  @override
  void initState() {
    super.initState();
    loadUserDetails();
  }

  Future<void> loadUserDetails() async {
    String storedFullName = await SharedPrefs.getFullNameAsync();
    String storedEmail = await SharedPrefs.getEmailAsync();

    setState(() {
      fullName = storedFullName;
      email = storedEmail;
      _usernameController.text = storedFullName; // Set username in controller
    });
  }

  Future<void> _pickMedia(ImageSource source, String type) async {
    final picker = ImagePicker();
    XFile? file;

    if (type == 'image') {
      file = await picker.pickImage(source: source);
    } else if (type == 'video') {
      file = await picker.pickVideo(source: source);
    }

    if (file != null) {
      setState(() {
        if (type == 'image') _selectedImage = file;
        if (type == 'video') _selectedVideo = file;
      });
    }
  }

  void _submitBlog() async {
    if (_formKey.currentState!.validate()) {
      String fileUrl = '';

      // 🔹 Upload image if selected
      if (_selectedImage != null) {
        final url =
            await CloudinaryService().uploadImage(File(_selectedImage!.path));
        if (url != null) {
          fileUrl = url;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Image upload failed")),
          );
          return;
        }
      }

      // 🔹 Get auto-incremented blog_id
      int blogId = await BlogService.getNextBlogId();

      // 🔹 Save blog to Firestore
      await BlogService.addBlog(
        blogId: blogId,
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        fileUrl: fileUrl,
        username: fullName,
        useremail: email,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Blog submitted")),
      );
      Navigator.pop(context); // Close modal
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Container(
                    width: 50,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Text("Add Blog",
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),

                  // 👇 Non-editable full name field
                  TextFormField(
                    controller: _usernameController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: "Username (auto-filled)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: "Title"),
                    validator: (value) =>
                        value!.isEmpty ? "Title required" : null,
                  ),
                  const SizedBox(height: 10),

                  TextFormField(
                    controller: _contentController,
                    decoration: const InputDecoration(labelText: "Content"),
                    maxLines: 4,
                    validator: (value) =>
                        value!.isEmpty ? "Content required" : null,
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.image),
                        label: const Text("Image"),
                        onPressed: () =>
                            _pickMedia(ImageSource.gallery, 'image'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.videocam),
                        label: const Text("Video"),
                        onPressed: () =>
                            _pickMedia(ImageSource.gallery, 'video'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (_selectedImage != null)
                    Image.file(File(_selectedImage!.path), height: 100),

                  if (_selectedVideo != null)
                    const Padding(
                      padding: EdgeInsets.only(top: 8.0),
                      child: Text("Video Selected"),
                    ),

                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _submitBlog,
                    child: const Text("Submit Blog"),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
