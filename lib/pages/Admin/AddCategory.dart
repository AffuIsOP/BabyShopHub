import 'dart:io';

import 'package:babyshophub/pages/Admin/ShowCategories.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AddCategory extends StatefulWidget {
  const AddCategory({super.key});

  @override
  State<AddCategory> createState() => _AddCategoryState();
}

class _AddCategoryState extends State<AddCategory> {
  TextEditingController categoryNameController = TextEditingController();

  PlatformFile? pickFile;
  UploadTask? uploadTask;
  Uint8List? imageBytes;

  bool isLoading = false;

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Icon(Icons.arrow_back_ios_new_outlined),
        ),
        title: Text(
          "ADD CATEGORY",
          style: TextStyle(
            color: Colors.black,
            fontSize: 28.0,
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins',
          ),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: isLoading
            ? CircularProgressIndicator()
            : Container(
                margin: EdgeInsets.only(left: 20.0, top: 20.0, right: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Upload the Category Image",
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 20.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 20.0),
                    Center(
                      child: GestureDetector(
                        onTap: () async {
                          final result = await FilePicker.platform.pickFiles();
                          if (result == null) return;

                          setState(() {
                            pickFile = result.files.first;
                            imageBytes = pickFile!.bytes;
                          });
                        },
                        child: Container(
                          height: 150,
                          width: 150,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black, width: 1.5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: imageBytes == null
                                ? Icon(Icons.camera_alt_outlined)
                                : Image.memory(
                                    imageBytes!,
                                    width: double.infinity,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.0),
                    Text(
                      "Category Name",
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 20.0,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    SizedBox(height: 20.0),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 20.0),
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        color: Color(0xFFececf8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextField(
                        controller: categoryNameController,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Enter Category Name",
                          hintStyle: TextStyle(
                            fontSize: 20.0,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 30.0),
                    Center(
                      child: ElevatedButton(
                        onPressed: () async {
                          // Validation
                          if (pickFile == null) {
                            _showSnackBar('Please select an image');
                            return;
                          }
                          if (categoryNameController.text.isEmpty) {
                            _showSnackBar('Please enter the category name');
                            return;
                          }

                          setState(() {
                            isLoading = true;
                          });

                          try {
                            // Get the last used category ID and increment it
                            final idDoc = FirebaseFirestore.instance.collection('CategoryIdCount').doc('count');
                            final idSnapshot = await idDoc.get();
                            int nextId = 1;

                            if (idSnapshot.exists) {
                              final lastId = idSnapshot.data()?['count'] ?? 0;
                              nextId = lastId + 1;
                            }

                            // Update the last used ID in Firestore
                            await idDoc.set({'count': nextId});

                            // Upload the image to Firebase Storage
                            final path = 'category_images/${pickFile!.name}';
                            final ref = FirebaseStorage.instance.ref().child(path);

                            UploadTask uploadTask;
                            if (kIsWeb) {
                              uploadTask = ref.putData(pickFile!.bytes!);
                            } else {
                              final image = File(pickFile!.path!);
                              uploadTask = ref.putFile(image);
                            }

                            final snapshot = await uploadTask.whenComplete(() {});
                            final urlDownload = await snapshot.ref.getDownloadURL();

                            // Use the nextId as the document ID
                            final docRef = FirebaseFirestore.instance.collection('ProductCategories').doc(nextId.toString());

                            await docRef.set({
                              'categoryid': nextId.toString(),
                              'categoryimg': urlDownload,
                              'categoryname': categoryNameController.text,
                            });

                            _showSnackBar('Category added successfully');

                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (context) => ShowCategories()),
                            );
                          } catch (e) {
                            print('Error uploading category: $e');
                            _showSnackBar('Error adding category');
                          } finally {
                            setState(() {
                              isLoading = false;
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color.fromARGB(255, 2, 150, 235),
                          foregroundColor: Colors.white,
                          textStyle: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                          ),
                          minimumSize: Size(150, 50),
                        ),
                        child: Text(
                          "Add Category",
                        ),
                      ),
                    )
                  ],
                ),
              ),
      ),
    );
  }
}
