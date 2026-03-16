import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Orderdetail extends StatefulWidget {
  final String userEmail;

  const Orderdetail({super.key, required this.userEmail});

  @override
  State<Orderdetail> createState() => _OrderdetailState();
}

class _OrderdetailState extends State<Orderdetail> {
  late Future<List<Map<String, dynamic>>> ordersData;
  late Future<Map<String, dynamic>> userData;

  @override
  void initState() {
    super.initState();
    ordersData = fetchOrdersData(widget.userEmail);
    userData = fetchUserData(widget.userEmail);
  }

  Future<List<Map<String, dynamic>>> fetchOrdersData(String email) async {
    try {
      var ordersSnapshot = await FirebaseFirestore.instance
          .collection('OrderDetails')
          .where('orderuser', isEqualTo: email)
          .get();

      return ordersSnapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('Error fetching orders: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> fetchUserData(String email) async {
    try {
      var userSnapshot = await FirebaseFirestore.instance
          .collection('UserDetails')
          .where('useremail', isEqualTo: email)
          .get();

      if (userSnapshot.docs.isNotEmpty) {
        return userSnapshot.docs.first.data();
      } else {
        return {};
      }
    } catch (e) {
      print('Error fetching user data: $e');
      return {};
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Map<String, dynamic>>(
        future: userData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('User data not found'));
          } else {
            var user = snapshot.data!;
            return Column(
              children: [
                Container(
                  margin: EdgeInsets.only(top: 50.0, left: 20.0, right: 20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "BabyShopHub",
                            style: TextStyle(
                              color: Colors.blue,
                              fontSize: 25.0,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          SizedBox(height: 7),
                          Text(
                            "Welcome, ${user['username']}!", // Display the user's name
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 20.0,
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.network(
                          "${user['userimg']}", // Display the user's image
                          height: 70,
                          width: 70,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            print("Error loading image: $error");
                            return Icon(Icons.error, size: 70);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Expanded(
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                    future: ordersData,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      } else if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return Center(child: Text('No orders found'));
                      } else {
                        var orders = snapshot.data!;
                        return ListView.builder(
                          padding: EdgeInsets.all(10.0),
                          itemCount: orders.length,
                          itemBuilder: (context, index) {
                            return _buildOrderCard(orders[index]);
                          },
                        );
                      }
                    },
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final String orderId = order['orderid'].toString(); // Ensure orderId is a string
    final String productName = order['orderproductname'] ?? 'Unknown Product';
    final String productImage = order['orderproductimg'] ?? 'images/default.png';
    final String productPrice = order['orderproductprice'] ?? '\$0.00';
    final String orderStatus = order['orderstatus'] ?? 'Unknown Status';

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
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.horizontal(left: Radius.circular(10)),
                child: Image.network(
                  productImage,
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    print("Error loading image: $error");
                    return Icon(Icons.error, size: 100);
                  },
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
                        productName,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4.0),
                      Text(
                        '\$$productPrice',
                        style: TextStyle(
                          color: Color(0xFFfd6f3e),
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4.0),
                      Text(
                        "Status: $orderStatus",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14.0,
                        ),
                      ),
                      SizedBox(height: 8.0),
                      if (orderStatus == 'Pending') // Only show cancel button for 'Pending' orders
                        ElevatedButton(
                          onPressed: () => _deleteOrder(orderId),
                          child: Text("Cancel Order"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red, // Background color
                            foregroundColor: Colors.white, // Text color
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _deleteOrder(String orderId) async {
    try {
      await FirebaseFirestore.instance
          .collection('OrderDetails')
          .doc(orderId)
          .delete();

      // Show a confirmation message
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Order cancelled successfully!'),
      ));

      // Refresh the orders data
      setState(() {
        ordersData = fetchOrdersData(widget.userEmail);
      });
    } catch (e) {
      // Handle any errors that might occur
      print('Error deleting order: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed to cancel order.'),
      ));
    }
  }
}
