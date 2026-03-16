import 'package:babyshophub/pages/LoginPage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  TextEditingController username = new TextEditingController();
  TextEditingController useremail = new TextEditingController();
  TextEditingController userpass = new TextEditingController();

  String _validateInputs() {
    String errors = '';
    
    if (username.text.isEmpty) {
      errors += 'Username is required.\n';
    }
    if (useremail.text.isEmpty) {
      errors += 'Email is required.\n';
    }
    if (userpass.text.isEmpty) {
      errors += 'Password is required.\n';
    }
    
    return errors.trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.only(top: 30, left: 20, right: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset("images/signup.jpg",),
              SizedBox(height: 10),
              Center(
                child: Text(
                  "Sign Up:",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20.0,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
              SizedBox(height: 10),
              Center(
                child: Text(
                  "Please enter the details below to \ncreate your account.",
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 18.0,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                "Username",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              SizedBox(
                height: 10,
              ),
              TextField(
                controller: username,
                decoration: InputDecoration(
                  hintText: "Enter Your Username...",
                  filled: true,
                  fillColor: Color.fromARGB(104, 165, 165, 165),
                  hintStyle: TextStyle(
                    fontFamily: 'Poppins',
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                cursorColor: Colors.black,
              ),
              SizedBox(
                height: 20,
              ),
              Text(
                "Email",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              SizedBox(
                height: 10,
              ),
              TextField(
                controller: useremail,
                decoration: InputDecoration(
                  hintText: "Enter Your Email...",
                  filled: true,
                  fillColor: Color.fromARGB(104, 165, 165, 165),
                  hintStyle: TextStyle(
                    fontFamily: 'Poppins',
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
                cursorColor: Colors.black,
              ),
              SizedBox(
                height: 20,
              ),
              Text(
                "Password",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              SizedBox(
                height: 10,
              ),
              TextField(
                controller: userpass,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Color.fromARGB(104, 165, 165, 165),
                  hintText: "Enter Your Password...",
                  hintStyle: TextStyle(
                    fontFamily: 'Poppins',
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                obscureText: true,
                cursorColor: Colors.black,
              ),
              SizedBox(
                height: 30,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 200,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: () async {
                        String validationErrors = _validateInputs();
                        if (validationErrors.isNotEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(validationErrors),
                            ),
                          );
                          return;
                        }

                        CollectionReference user = FirebaseFirestore.instance
                            .collection('UserDetails');
                        DocumentReference userCountDoc = FirebaseFirestore
                            .instance
                            .collection('UserIdCount')
                            .doc('count');

                        try {
                          DocumentSnapshot countDoc = await userCountDoc.get();
                          int currentCount =
                              countDoc.exists ? countDoc['count'] : 0;

                          DocumentSnapshot userDoc =
                              await user.doc(useremail.text).get();
                          if (userDoc.exists) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'This email is already registered. Please use a different email.'),
                              ),
                            );
                          } else {
                            // Add new user
                            await user.doc(useremail.text).set({
                              'userid': currentCount + 1,
                              'userimg': 'images/useravatar.png',
                              'username': username.text,
                              'useremail': useremail.text,
                              'userpass': userpass.text,
                              'userrole': 'User'
                            });

                            await userCountDoc.set({'count': currentCount + 1});

                            // Navigate to LoginPage
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => LoginPage()),
                            );
                          }
                        } catch (error) {
                          print('Error: $error');
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Failed to sign up. Please try again later.'),
                            ),
                          );
                        }
                      },
                      child: Text(
                        "Sign up",
                        style: TextStyle(
                          color: Color.fromARGB(255, 255, 255, 255),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all<Color>(
                            Color.fromRGBO(69,40,159,1)),
                        foregroundColor:
                            WidgetStateProperty.all<Color>(Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 30,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Already have an account?",
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 15.0,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (context) => LoginPage()));
                    },
                    child: Text(
                      "Login",
                      style: TextStyle(
                        color: Color.fromRGBO(69,40,159,1),
                        fontSize: 15.0,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(
                height: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
