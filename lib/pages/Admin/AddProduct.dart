import 'dart:io';
import 'package:babyshophub/pages/Admin/ShowProducts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AddProduct extends StatefulWidget {
  const AddProduct({super.key});

  @override
  State<AddProduct> createState() => _AddProductState();
}

class _AddProductState extends State<AddProduct> {
  TextEditingController productname = TextEditingController();
  TextEditingController productdetail = TextEditingController();
  TextEditingController productprice = TextEditingController();

  PlatformFile? pickFile;
  UploadTask? uploadTask;
  Uint8List? imageBytes;

  String? value;
  List<String> categoryitem = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('ProductCategories')
          .get();
      final categories =
          snapshot.docs.map((doc) => doc['categoryname'] as String).toList();
      setState(() {
        categoryitem = categories;
      });
    } catch (e) {
      print('Error fetching categories: $e');
      _showSnackBar('Error fetching categories');
    }
  }

  // Show a SnackBar message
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
          "ADD PRODUCT",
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
                      "Upload the Product Image",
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
                      "Product Name",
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
                        controller: productname,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Enter Your Product Name",
                          hintStyle: TextStyle(
                            fontSize: 20.0,
                        fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.0),
                    Text(
                      "Product Detail",
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 20.0,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    SizedBox(height: 20.0),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.0),
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        color: Color(0xFFececf8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextField(
                        controller: productdetail,
                        maxLines: 5,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Enter Your Product Details",
                          hintStyle: TextStyle(
                            fontSize: 20.0,
                        fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 15.0,
                              horizontal:
                                  10.0),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.0),
                    Text(
                      "Product Price",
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
                        controller: productprice,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Enter Your Product Price",
                          hintStyle: TextStyle(
                            fontSize: 20.0,
                        fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.0),
                    Text(
                      "Product Category",
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 20.0,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    SizedBox(height: 20.0),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.0),
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        color: Color(0xFFececf8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: value,
                          items: categoryitem
                              .map((item) => DropdownMenuItem<String>(
                                    value: item,
                                    child: Text(
                                      item,
                                      style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 20.0,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ))
                              .toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              value = newValue;
                            });
                          },
                          dropdownColor: Colors.white,
                          hint: Text(
                            "Select Category",
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 20.0,
                                fontWeight: FontWeight.bold),
                          ),
                          iconSize: 30,
                          icon: Icon(
                            Icons.arrow_drop_down,
                            color: Colors.black,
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
                          if (productname.text.isEmpty) {
                            _showSnackBar('Please enter the product name');
                            return;
                          }
                          if (productdetail.text.isEmpty) {
                            _showSnackBar('Please enter the product detail');
                            return;
                          }
                          if (productprice.text.isEmpty) {
                            _showSnackBar('Please enter the product price');
                            return;
                          }
                          if (value == null) {
                            _showSnackBar('Please select a category');
                            return;
                          }

                          setState(() {
                            isLoading = true;
                          });

                          try {
                            final idDoc = FirebaseFirestore.instance
                                .collection('ProductIdCount')
                                .doc('count');
                            final idSnapshot = await idDoc.get();
                            int nextId = 1;

                            if (idSnapshot.exists) {
                              final lastId = idSnapshot.data()?['count'] ?? 0;
                              nextId = lastId + 1;
                            }

                            await idDoc.set({'count': nextId});

                            final path = 'product_images/${pickFile!.name}';
                            final ref =
                                FirebaseStorage.instance.ref().child(path);

                            UploadTask uploadTask;
                            if (kIsWeb) {
                              uploadTask = ref.putData(pickFile!.bytes!);
                            } else {
                              final image = File(pickFile!.path!);
                              uploadTask = ref.putFile(image);
                            }

                            final snapshot =
                                await uploadTask.whenComplete(() {});
                            final urlDownload =
                                await snapshot.ref.getDownloadURL();

                            final docRef = FirebaseFirestore.instance
                                .collection('ProductDetails')
                                .doc(nextId.toString());
                            await docRef.set({
                              'productid': nextId.toString(),
                              'productcat': value,
                              'productimg': urlDownload,
                              'productname': productname.text,
                              'productdetail': productdetail.text,
                              'productprice': productprice.text,
                            });

                            _showSnackBar('Product added successfully');

                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => ShowProducts()),
                            );
                          } catch (e) {
                            print('Error uploading product: $e');
                            _showSnackBar('Error adding product');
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
                          "Add",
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
