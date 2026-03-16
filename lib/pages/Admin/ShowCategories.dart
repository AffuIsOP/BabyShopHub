import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ShowCategories extends StatefulWidget {
  const ShowCategories({super.key});

  @override
  State<ShowCategories> createState() => _ShowCategoriesState();
}

class _ShowCategoriesState extends State<ShowCategories> {
  Future<List<Map<String, dynamic>>> _fetchCategoryData() async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('ProductCategories')
          .get();

      return querySnapshot.docs.map((doc) => {
        'categoryid': doc.id,
        ...doc.data(),
      }).toList();
    } catch (e) {
      print("Error fetching category data: $e");
      return [];
    }
  }

  Future<void> _deleteCategory(String categoryId) async {
    try {
      // Fetch the category document to get the category name
      final categoryDoc = await FirebaseFirestore.instance
          .collection('ProductCategories')
          .doc(categoryId)
          .get();

      final categoryName = categoryDoc['categoryname'] as String;

      // Fetch products that belong to this category by category name
      final productsSnapshot = await FirebaseFirestore.instance
          .collection('ProductDetails')
          .where('productcat', isEqualTo: categoryName)
          .get();

      for (var productDoc in productsSnapshot.docs) {
        final productName = productDoc['productname'] as String;

        final ordersSnapshot = await FirebaseFirestore.instance
            .collection('OrderDetails')
            .where('orderproductname', isEqualTo: productName)
            .get();

        for (var orderDoc in ordersSnapshot.docs) {
          final orderStatus = orderDoc['orderstatus'] as String;
          if (orderStatus != 'Done') {
            await orderDoc.reference.delete();
          }
        }

        // Delete the product itself
        await productDoc.reference.delete();
      }

      // Finally, delete the category
      await FirebaseFirestore.instance
          .collection('ProductCategories')
          .doc(categoryId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Category, related products, and their orders deleted successfully!'),
      ));

      // Update the UI after deletion
      setState(() {});
    } catch (e) {
      print('Error deleting category, related products, and their orders: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed to delete category, related products, and their orders.'),
      ));
    }
  }

  Widget _buildCategoryCard(Map<String, dynamic> categoryData) {
    final categoryId = categoryData['categoryid'] as String;

    return Container(
      margin: EdgeInsets.only(bottom: 10.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipOval(
            child: SizedBox(
              width: 100,
              height: 100,
              child: Image.network(
                categoryData['categoryimg'] ?? "https://via.placeholder.com/100",
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.error, size: 100);
                },
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    categoryData['categoryname'] ?? 'Unknown Category',
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 28.0,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8.0),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ElevatedButton(
                      onPressed: () {
                        _showDeleteConfirmationDialog(categoryId);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        "Delete",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(String categoryId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Delete Category"),
          content: Text("Are you sure you want to delete this category and all related products and their orders where the order status is not 'Done'?"),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteCategory(categoryId);
              },
              child: Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xfff2f2f2),
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Icon(Icons.arrow_back_ios_new_outlined),
        ),
        title: Text(
          "ALL CATEGORIES",
          style: TextStyle(
              color: Colors.black, fontSize: 28.0, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchCategoryData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No categories found'));
          } else {
            final categories = snapshot.data!;
            return ListView.builder(
              padding: EdgeInsets.all(10.0),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                return _buildCategoryCard(categories[index]);
              },
            );
          }
        },
      ),
    );
  }
}
