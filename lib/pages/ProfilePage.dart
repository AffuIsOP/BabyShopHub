import 'package:babyshophub/pages/WelcomePage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  final String userEmail;

  const ProfilePage({super.key, required this.userEmail});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<Map<String, dynamic>?> userData;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    userData = fetchUserData(widget.userEmail);
  }

  Future<Map<String, dynamic>?> fetchUserData(String email) async {
    try {
      var userDoc = await FirebaseFirestore.instance
          .collection('UserDetails')
          .doc(email)
          .get();

      if (userDoc.exists) {
        return userDoc.data();
      } else {
        return null;
      }
    } catch (e) {
      print("Error fetching user data: $e");
      return null;
    }
  }

  Future<void> deleteUserData(String email) async {
    setState(() {
      isLoading = true;
    });

    try {
      var ordersQuery = FirebaseFirestore.instance
          .collection('OrderDetails')
          .where('orderuser', isEqualTo: email);

      var ordersSnapshot = await ordersQuery.get();
      for (var orderDoc in ordersSnapshot.docs) {
        await orderDoc.reference.delete();
      }
      await FirebaseFirestore.instance
          .collection('UserDetails')
          .doc(email)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('User data and orders deleted successfully.'),
      ));

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => WelcomePage()),
      );
    } catch (e) {
      print("Error deleting user data and orders: $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed to delete user data and orders.'),
      ));
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                color: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
                margin: EdgeInsets.only(top: 50.0,),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        "PROFILE",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 28.0,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<Map<String, dynamic>?>(
                  future: userData,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    } else if (!snapshot.hasData || snapshot.data == null) {
                      return Center(child: Text('User data not found'));
                    } else {
                      var data = snapshot.data!;
                      return Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                height: 100,
                                width: 100,
                                margin: EdgeInsets.only(bottom: 20.0),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  image: DecorationImage(
                                    image: NetworkImage("${data['userimg']}"),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              margin: EdgeInsets.symmetric(horizontal: 20.0),
                              child: Column(
                                children: [
                                  GestureDetector(
                                    child: Material(
                                      elevation: 3.0,
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        padding: EdgeInsets.all(10.0),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(Icons.person_outline,
                                                size: 30.0, color: Colors.black),
                                            SizedBox(width: 20.0),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text("Name"),
                                                Text(
                                                  "${data['username']}",
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16.0,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 10.0),
                                  GestureDetector(
                                    child: Material(
                                      elevation: 3.0,
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        padding: EdgeInsets.all(10.0),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(Icons.email_outlined,
                                                size: 30.0, color: Colors.black),
                                            SizedBox(width: 20.0),
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text("Email"),
                                                Text(
                                                  "${data['useremail']}",
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16.0,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 10.0),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => WelcomePage()),
                                      );
                                    },
                                    child: Material(
                                      elevation: 3.0,
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        padding: EdgeInsets.all(10.0),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(Icons.logout,
                                                size: 30.0, color: Colors.black),
                                            SizedBox(width: 20.0),
                                            Text(
                                              "Logout",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16.0,
                                              ),
                                            ),
                                            Spacer(),
                                            Icon(Icons.arrow_forward_ios,
                                                size: 20.0, color: Colors.black),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 10.0),
                                  GestureDetector(
                                    onTap: () => deleteUserData(widget.userEmail),
                                    child: Material(
                                      elevation: 3.0,
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        padding: EdgeInsets.all(10.0),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(Icons.delete_outline,
                                                size: 30.0, color: Colors.black),
                                            SizedBox(width: 20.0),
                                            Text(
                                              "Delete",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16.0,
                                              ),
                                            ),
                                            Spacer(),
                                            Icon(Icons.arrow_forward_ios,
                                                size: 20.0, color: Colors.black),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  // SizedBox(height: 10.0),
                                  // GestureDetector(
                                  //   onTap: () {
                                  //     // Navigator.push(
                                  //     //   context,
                                  //     //   MaterialPageRoute(
                                  //     //     builder: (context) => UpdateProfilePage(
                                  //     //       userEmail: widget.userEmail,
                                  //     //     ),
                                  //     //   ),
                                  //     // );
                                  //   },
                                  //   child: Material(
                                  //     elevation: 3.0,
                                  //     borderRadius: BorderRadius.circular(10),
                                  //     child: Container(
                                  //       padding: EdgeInsets.all(10.0),
                                  //       decoration: BoxDecoration(
                                  //         color: Colors.white,
                                  //         borderRadius: BorderRadius.circular(10),
                                  //       ),
                                  //       child: Row(
                                  //         children: [
                                  //           Icon(Icons.update,
                                  //               size: 30.0, color: Colors.black),
                                  //           SizedBox(width: 20.0),
                                  //           Text(
                                  //             "Update",
                                  //             style: TextStyle(
                                  //               fontWeight: FontWeight.bold,
                                  //               fontSize: 16.0,
                                  //             ),
                                  //           ),
                                  //           Spacer(),
                                  //           Icon(Icons.arrow_forward_ios,
                                  //               size: 20.0, color: Colors.black),
                                  //         ],
                                  //       ),
                                  //     ),
                                  //   ),
                                  // ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
          Visibility(
            visible: isLoading,
            child: Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
