import 'package:flutter/material.dart';

import '../view/signup.dart';

PageRouteBuilder createSlideTransition() {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) {
      return const SignUpPage(); // The page you want to navigate to
    },
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // Define a slide transition using a Tween
      var begin = Offset(0.0, 1.0); // Start from the bottom (vertical)
      var end = Offset.zero; // End at the original position
      var curve = Curves.easeInOut; // Use a curve for smoothness

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
      var offsetAnimation = animation.drive(tween);

      // Use SlideTransition to create the sliding effect
      return SlideTransition(position: offsetAnimation, child: child);
    },
  );
}
