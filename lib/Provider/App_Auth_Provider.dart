import 'package:flutter/material.dart';

class AppAuthProvider extends ChangeNotifier
 {
  bool _isloading =false;
  bool _showPassword=false;


  bool get showPassword=>_showPassword;
   
  void setShowPassword(bool value){
    _showPassword = value;
    notifyListeners();
  }
  bool get isLoading=>_isloading;
  void setIsLoading(bool value){
    _isloading =value;
    notifyListeners();
  }
 }