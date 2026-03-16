import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ShowOrders extends StatefulWidget {
  const ShowOrders({super.key});

  @override
  State<ShowOrders> createState() => _ShowOrdersState();
}

class _ShowOrdersState extends State<ShowOrders> {
  late Future<List<Map<String, dynamic>>> ordersData;

  @override
  void initState() {
    super.initState();
    ordersData = fetchOrdersData();
  }

  Future<List<Map<String, dynamic>>> fetchOrdersData() async {
    try {
      var ordersSnapshot = await FirebaseFirestore.instance
          .collection('OrderDetails')
          .get();

      List<Map<String, dynamic>> orders = ordersSnapshot.docs.map((doc) => doc.data()).toList();

      // Fetch additional user details for each order
      for (var order in orders) {
        var userSnapshot = await FirebaseFirestore.instance
            .collection('UserDetails')
            .where('useremail', isEqualTo: order['orderuser'])
            .get();

        if (userSnapshot.docs.isNotEmpty) {
          var userData = userSnapshot.docs.first.data();
          order['username'] = userData['username'];
        }
      }

      return orders;
    } catch (e) {
      print('Error fetching orders: $e');
      return [];
    }
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection('OrderDetails')
          .doc(orderId)
          .update({'orderstatus': newStatus});

      // Show a confirmation message
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Order status updated to $newStatus!'),
      ));

      // Refresh the orders data
      setState(() {
        ordersData = fetchOrdersData();
      });
    } catch (e) {
      print('Error updating order status: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed to update order status.'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Center(
              child: Text(
                "All ORDERS",
                style: TextStyle(
                  fontSize: 28.0,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            SizedBox(
              height: 50.0,
            ),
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
        ),
      ),
    );
  }
  Widget _buildOrderCard(Map<String, dynamic> order) {
    final String orderId = order['orderid'].toString();
    final String productName = order['orderproductname'] ?? 'Unknown Product';
    final String productImage = order['orderproductimg'] ?? 'images/default.png';
    final String productPrice = order['orderproductprice'] ?? '\$0.00';
    final String orderStatus = order['orderstatus'] ?? 'Unknown Status';
    final String username = order['username'] ?? 'Unknown User';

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
                productImage,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.error, size: 100);
                },
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    productName,
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 28.0,
                        fontWeight: FontWeight.bold),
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
                  SizedBox(height: 4.0),
                  Text(
                    "Ordered by: $username",
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.0),
                  if (orderStatus == 'Pending') 
                    ElevatedButton(
                      onPressed: () {
                        updateOrderStatus(orderId, 'Done');
                      },
                      child: Text("Done"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFfd6f3e),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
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
}
