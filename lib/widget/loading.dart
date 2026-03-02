import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class Loading extends StatelessWidget {
  const Loading({super.key});

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      'assets/lottie/loading-lottie.json',
      width: 200,
      height: 200,
      fit: BoxFit.fill,
    );
  }
}
