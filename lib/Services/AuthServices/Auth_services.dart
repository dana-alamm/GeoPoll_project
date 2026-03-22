import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
//import 'package:flutter_application_9/Home%20screen/create_poll_screen.dart';
import 'package:flutter_application_9/Home%20screen/home_show_poll_screen.dart';
import 'package:page_transition/page_transition.dart';
class AuthServices {
  static Future<String> signUpWithEmail(String email,String password) async {
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
      return 'Sign Up Successfil!';
    } catch (e) {
      return 'Error during sign Up : ${e.toString()}';
      
    }
  }
  static handleSignUp(
    String email,
    String password,
    BuildContext context
    ) async {
    String massege= await signUpWithEmail(email, password);
    
    
    showSnackBar(massege, context);
  }

  static Future<String> signInWithEmail(String email,String password) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
      return 'Sign In Successful!';
    } catch (e) {
      return 'Error during sign In: ${e.toString()}';
      
    }
  }
  static handleSignIn(
    String email,
    String password,
    BuildContext context
    ) async {
    String massege= await signInWithEmail(email, password);
    if(massege=='Sign In Successful!'){
       Navigator.push(context, PageTransition(type: PageTransitionType.fade,
              child: HomeShowPollScreen(),),);
    }
    showSnackBar(massege, context);
  }
  static void showSnackBar(String massege,BuildContext context){
    final snackBar=SnackBar(
      content: Text(massege,style: TextStyle(color:Colors.white,)),
      backgroundColor: Colors.orange,
      behavior:SnackBarBehavior.floating,
      duration: Duration(seconds: 3),
      );
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
      
    
  }
  static Future<void> resetForgetPasswordsendEmail(String email,BuildContext context) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      showSnackBar('reset password email send successfuly!', context);
    } catch (e) {
      showSnackBar("error in Reset password ${e.toString()}", context);
    }
  }
  static Future<bool> userLogin() async {
    final User? user= FirebaseAuth.instance.currentUser;
    if(user!=null){
      return true;
    }
    else {
      return false;
    }
  }
}
