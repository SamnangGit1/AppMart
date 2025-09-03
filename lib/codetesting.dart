import 'dart:io';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

class AddItemScreen extends StatefulWidget {
  final String categoryId;

  const AddItemScreen({Key? key, required this.categoryId}) : super(key: key);

  @override
  _AddItemScreenState createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  File? _imageFile;
  Uint8List? _webImageBytes;
  String _imageUrl = '';
  bool _isUploading = false;

  final ImagePicker _picker = ImagePicker();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add New Item'),
        backgroundColor: Color(0xFF2F4F4F),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Item Name Field
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Item Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.shopping_bag),
              ),
            ),
            SizedBox(height: 16),

            // Description Field
            TextFormField(
              controller: _descController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            SizedBox(height: 16),

            // Price Field
            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Price',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
            ),
            SizedBox(height: 24),

            // Image Selection Section
            Text(
              'Item Image:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),

            // Image Preview or Placeholder
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: kIsWeb
                  ? (_webImageBytes != null
                        ? Image.memory(_webImageBytes!, fit: BoxFit.cover)
                        : _imageUrl.isNotEmpty
                        ? Image.network(_imageUrl, fit: BoxFit.cover)
                        : Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.image, size: 40, color: Colors.grey),
                                SizedBox(height: 8),
                                Text('No image selected'),
                              ],
                            ),
                          ))
                  : (_imageFile != null
                        ? Image.file(_imageFile!, fit: BoxFit.cover)
                        : _imageUrl.isNotEmpty
                        ? Image.network(_imageUrl, fit: BoxFit.cover)
                        : Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.image, size: 40, color: Colors.grey),
                                SizedBox(height: 8),
                                Text('No image selected'),
                              ],
                            ),
                          )),
            ),
            SizedBox(height: 16),

            // Image Selection Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _pickWebImage,
                    icon: Icon(Icons.photo_library),
                    label: Text('Select Image'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF2F4F4F),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _uploadItem,
                child: _isUploading
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Text('Add Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // For web: pick image and store bytes
  Future<void> _pickWebImage() async {
    if (kIsWeb) {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
      );
      if (result != null && result.files.single.bytes != null) {
        setState(() {
          _webImageBytes = result.files.single.bytes;
        });
      }
    }
  }

  // Function to upload item to Firebase
  Future<void> _uploadItem() async {
    // Validate inputs
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Please enter item name')));
      return;
    }

    if (_priceController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Please enter price')));
      return;
    }

    if (_imageFile == null && _webImageBytes == null && _imageUrl.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Please select an image')));
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      String imageUrl = _imageUrl;

      // Upload image if a new one was selected
      if (kIsWeb && _webImageBytes != null) {
        // Create a reference to the location you want to upload to in Firebase Storage
        final String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        final Reference storageRef = _storage.ref().child(
          'categories/$fileName',
        );

        // Upload the file to Firebase Storage
        final UploadTask uploadTask = storageRef.putData(_webImageBytes!);

        // Get the download URL after upload completes
        final TaskSnapshot snapshot = await uploadTask;
        imageUrl = await snapshot.ref.getDownloadURL();
      } else if (!kIsWeb && _imageFile != null) {
        // Create a reference to the location you want to upload to in Firebase Storage
        final String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        final Reference storageRef = _storage.ref().child(
          'categories/$fileName',
        );

        // Upload the file to Firebase Storage
        final UploadTask uploadTask = storageRef.putFile(_imageFile!);

        // Get the download URL after upload completes
        final TaskSnapshot snapshot = await uploadTask;
        imageUrl = await snapshot.ref.getDownloadURL();
      }

      // Add item to Firestore
      await _firestore
          .collection('Category')
          .doc(widget.categoryId)
          .collection('Items')
          .add({
            'ItemName': _nameController.text.trim(),
            'Description': _descController.text.trim(),
            'Price': double.parse(_priceController.text.trim()),
            'Image': imageUrl,
            'createdAt': FieldValue.serverTimestamp(),
          });

      // Show success message
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Item added successfully!')));

      // Clear form
      _nameController.clear();
      _descController.clear();
      _priceController.clear();
      setState(() {
        _imageFile = null;
        _webImageBytes = null;
        _imageUrl = '';
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to add item: $e')));
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    super.dispose();
  }
}

// How to use this screen from another part of your app:
// Navigator.push(
//   context,
//   MaterialPageRoute(
//     builder: (context) => AddItemScreen(categoryId: 'your_category_id_here'),
//   ),
// );
