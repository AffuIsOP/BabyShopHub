import 'package:babyshophub/pages/ProductPage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProductDetail extends StatefulWidget {
  final Map<String, dynamic> productData;
  final String userEmail;

  const ProductDetail({
    Key? key,
    required this.productData,
    required this.userEmail,
  }) : super(key: key);

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {
  bool _isLoading = false;
Future<void> _addOrder() async {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _orderCollection = _firestore.collection('OrderDetails');

  setState(() {
    _isLoading = true;
  });

  // Get the latest order ID
  final QuerySnapshot snapshot = await _orderCollection
      .orderBy('orderid', descending: true)
      .limit(1)
      .get();
  int newOrderId = 1;

  if (snapshot.docs.isNotEmpty) {
    final DocumentSnapshot latestOrder = snapshot.docs.first;
    newOrderId = (latestOrder['orderid'] as int) + 1;
  }

  try {
    await _orderCollection.doc(newOrderId.toString()).set({
      'orderid': newOrderId,
      'orderproductname': widget.productData['productname'],
      'orderproductimg': widget.productData['productimg'],
      'orderproductprice': widget.productData['productprice'],
      'orderuser': widget.userEmail,
      'orderstatus': 'Pending',
    });

    // Show a confirmation message
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Order placed successfully!'),
    ));

    // Navigate to the ProductPage
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductPage(userEmail: widget.userEmail),
      ),
    );
  } catch (e) {
    // Handle any errors that might occur
    print('Error placing order: $e');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Failed to place order.'),
    ));
  } finally {
    setState(() {
      _isLoading = false; // Hide loading indicator
    });
  }
}


  @override
  Widget build(BuildContext context) {
    final String productName =
        widget.productData['productname'] ?? 'Product Name';
    final String productImage =
        widget.productData['productimg'] ?? 'images/default.png';
    final String productPrice = widget.productData['productprice'] ?? '\$0.00';
    final String productDetails =
        widget.productData['productdetail'] ?? 'No details available.';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Positioned(
                    top: 20.0,
                    left: 20.0,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          border: Border.all(),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Icon(Icons.arrow_back_ios_new_outlined),
                      ),
                    ),
                  ),
                  Center(
                    child: Container(
                      margin: EdgeInsets.only(top: 50.0),
                      height: 300,
                      child: Image.network(
                        productImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          print('Image load error: $error');
                          return Icon(
                            Icons.broken_image,
                            size: 300,
                            color: Colors.grey,
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.0),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  width: MediaQuery.of(context).size.width,
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            productName,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 16.0),
                            child: Text(
                              '\$$productPrice',
                              style: TextStyle(
                                color: Color(0xFFfd6f3e),
                                fontSize: 24.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20.0),
                      const Text(
                        "Details",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Text(
                        productDetails,
                        style: TextStyle(fontSize: 16.0, color: Colors.black87),
                      ),
                      const SizedBox(height: 20.0),
                      GestureDetector(
                        onTap: _addOrder,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 15.0),
                          decoration: BoxDecoration(
                            color: const Color(0xFFfd6f3e),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          width: double.infinity,
                          child: Center(
                            child: Text(
                              "Buy Now",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black54, // Semi-transparent background
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}
