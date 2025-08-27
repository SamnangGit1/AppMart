// Simple version without authentication - just update Firebase rules
// lib/category_form.dart

import 'dart:html' as html;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class CategoryForm extends StatefulWidget {
  @override
  _CategoryFormState createState() => _CategoryFormState();
}

class _CategoryFormState extends State<CategoryForm> {
  final _formKey = GlobalKey<FormState>();
  final _categoryNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  Uint8List? _imageBytes;
  String? _imageName;
  bool _isLoading = false;
  bool _isUploading = false;

  // Firebase instances
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = Uuid();

  @override
  void dispose() {
    _categoryNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Web-safe image picker
  Future<void> pickImage() async {
    setState(() {
      _isLoading = true;
    });

    try {
      if (kIsWeb) {
        final html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
        uploadInput.accept = 'image/*';
        uploadInput.multiple = false;
        
        html.document.body!.children.add(uploadInput);
        uploadInput.click();
        
        await uploadInput.onChange.first;
        
        if (uploadInput.files != null && uploadInput.files!.isNotEmpty) {
          final html.File file = uploadInput.files!.first;
          
          // Validate file type
          if (!file.type.startsWith('image/')) {
            throw Exception('Please select an image file');
          }
          
          // Validate file size (5MB limit)
          if (file.size > 5 * 1024 * 1024) {
            throw Exception('Image size must be less than 5MB');
          }
          
          final html.FileReader reader = html.FileReader();
          reader.readAsArrayBuffer(file);
          await reader.onLoad.first;
          
          setState(() {
            _imageBytes = reader.result as Uint8List;
            _imageName = file.name;
          });
          
          print('Image selected: ${file.name}');
        }
        
        uploadInput.remove();
      }
    } catch (e) {
      _showErrorSnackBar('Error selecting image: ${e.toString()}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Upload image to Firebase Storage (simplified)
  Future<String> uploadImageToStorage(Uint8List imageBytes, String fileName) async {
    try {
      // Generate unique filename with timestamp
      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      String fileExtension = fileName.split('.').last;
      String uniqueFileName = 'category_${timestamp}.$fileExtension';
      
      print('Uploading image: $uniqueFileName');
      
      // Create storage reference
      Reference storageRef = _storage.ref().child('categories').child(uniqueFileName);
      
      // Create metadata
      SettableMetadata metadata = SettableMetadata(
        contentType: 'image/$fileExtension',
        customMetadata: {
          'uploadedBy': 'category_form',
          'timestamp': timestamp,
        },
      );
      
      // Upload file
      UploadTask uploadTask = storageRef.putData(imageBytes, metadata);
      
      // Monitor progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        double progress = (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
        print('Upload progress: ${progress.toStringAsFixed(2)}%');
      });
      
      // Wait for upload to complete
      TaskSnapshot snapshot = await uploadTask;
      print('Upload completed successfully');
      
      // Get download URL
      String downloadUrl = await snapshot.ref.getDownloadURL();
      print('Download URL: $downloadUrl');
      
      return downloadUrl;
    } catch (e) {
      print('Upload error details: $e');
      if (e.toString().contains('unauthorized')) {
        throw Exception('Upload failed: Please check Firebase Storage security rules. Go to Firebase Console > Storage > Rules and set: allow read, write: if true;');
      }
      throw Exception('Failed to upload image: ${e.toString()}');
    }
  }

  // Save category to Firestore
  Future<void> saveCategory() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_imageBytes == null) {
      _showErrorSnackBar('Please select an image');
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      print('Starting category save process...');
      
      // Upload image to Firebase Storage
      String imageUrl = await uploadImageToStorage(_imageBytes!, _imageName!);
      print('Image uploaded successfully: $imageUrl');
      
      // Generate document ID
      String docId = _uuid.v4();
      print('Generated document ID: $docId');
      
      // Prepare category data
      Map<String, dynamic> categoryData = {
        'CategoryName': _categoryNameController.text.trim(),
        'Description': _descriptionController.text.trim(),
        'ImageFile': imageUrl,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      print('Saving to Firestore...');
      
      // Save to Firestore - correct path: Categories > Category > {docId}
      await _firestore
          .collection('Category')
          .doc(docId)
          .set(categoryData);
      
      print('Category saved successfully to Firestore');
      _showSuccessSnackBar('Category saved successfully!');
      _clearForm();
      
    } catch (e) {
      print('Save error: $e');
      _showErrorSnackBar('Failed to save category: ${e.toString()}');
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  void _clearForm() {
    _categoryNameController.clear();
    _descriptionController.clear();
    setState(() {
      _imageBytes = null;
      _imageName = null;
    });
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 5),
        action: SnackBarAction(
          label: 'DISMISS',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Category'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Category Name Field
              TextFormField(
                controller: _categoryNameController,
                decoration: InputDecoration(
                  labelText: 'Category Name',
                  hintText: 'Enter category name (e.g., Fruit)',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a category name';
                  }
                  if (value.trim().length < 2) {
                    return 'Category name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              
              SizedBox(height: 16),
              
              // Description Field
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'Enter category description',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a description';
                  }
                  if (value.trim().length < 5) {
                    return 'Description must be at least 5 characters';
                  }
                  return null;
                },
              ),
              
              SizedBox(height: 24),
              
              // Image Section
              Text(
                'Category Image',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              SizedBox(height: 8),
              
              // Image Display Container
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _imageBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          _imageBytes!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image,
                              size: 48,
                              color: Colors.grey[400],
                            ),
                            SizedBox(height: 8),
                            Text(
                              'No image selected',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              
              SizedBox(height: 12),
              
              // Select Image Button
              ElevatedButton.icon(
                onPressed: _isLoading || _isUploading ? null : pickImage,
                icon: _isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(Icons.photo_library),
                label: Text(_isLoading ? 'Loading...' : 'Select Image'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              
              if (_imageName != null) ...[
                SizedBox(height: 8),
                Text(
                  'Selected: $_imageName',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              
              SizedBox(height: 32),
              
              // Save Button
              ElevatedButton.icon(
                onPressed: _isUploading ? null : saveCategory,
                icon: _isUploading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(Icons.save),
                label: Text(_isUploading ? 'Saving...' : 'Save Category'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              
              SizedBox(height: 16),
              
              // Clear Form Button
              OutlinedButton.icon(
                onPressed: _isUploading ? null : _clearForm,
                icon: Icon(Icons.clear),
                label: Text('Clear Form'),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}