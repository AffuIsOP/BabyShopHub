import 'package:babyshophub/pages/SignupPage.dart';
import 'package:flutter/material.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: Image.asset(
                "images/welcomeimage.jpg",
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 70.0),
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 35,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins',
                    color:
                        Colors.black,
                  ),
                  children: [
                    TextSpan(text: 'Welcome to\nThe Ultimate\n'),
                    TextSpan(
                      text: 'BabyShopHub',
                      style: TextStyle(
                          color: Color.fromRGBO(184,158,109,1)),
                    ),
                  ],
                ),
              ),
            ),
            Spacer(),
            Padding(
              padding: EdgeInsets.only(right: 40.0, bottom: 30.0),
              child: Align(
                alignment: Alignment.centerRight,
                child: SizedBox(
                  width: 100,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.all(27.0),
                      backgroundColor: Color.fromARGB(255, 0, 0, 0),
                      shape: CircleBorder(),
                    ),
                    onPressed: () {
                       Navigator.push(
                         context,
                         MaterialPageRoute(builder: (context) => SignupPage()),
                       );
                    },
                    child: Text(
                      'Next',
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: 'Poppins',
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
