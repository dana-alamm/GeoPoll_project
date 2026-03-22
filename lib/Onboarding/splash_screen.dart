//import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_9/Home%20screen/home_show_poll_screen.dart';
import 'package:flutter_application_9/Services/AuthServices/Auth_services.dart';
import 'package:flutter_application_9/sigin_screen.dart';
import 'package:page_transition/page_transition.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState(){
    super.initState();
    navigateToNextScreen();

  }
  Future<void>navigateToNextScreen() async {
    await Future.delayed(Duration(seconds: 3));
    try {
     bool isLoggedIn=await AuthServices.userLogin();
     
     
      Navigator.pushAndRemoveUntil(
        context,
         PageTransition(child:isLoggedIn?HomeShowPollScreen():SiginScreen(),
         type:PageTransitionType.fade),
         (route)=>false,
         );
    } catch (e) {
       Navigator.pushAndRemoveUntil(
        context,
         PageTransition(child:SiginScreen(),
         type:PageTransitionType.fade),
         (route)=>false,
         );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
    body:Center(
      child:Image.asset('images/splash_screen.png',fit: BoxFit.cover,)
    )
    );
  }
}