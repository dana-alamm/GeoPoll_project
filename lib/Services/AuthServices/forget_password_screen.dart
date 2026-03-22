import 'package:flutter/material.dart';
import 'package:flutter_application_9/Services/AuthServices/Auth_services.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  TextEditingController emailCTRL =TextEditingController();
  bool isloading=false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    body:SingleChildScrollView(
    child:Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        children: [
          Image.asset('images/forget_password_icon.png',
          fit: BoxFit.cover,
          height: 250,
          width: 250,
          ),
          Text(
                    'Forget Password',
                    style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 22),
                  ),
                  const SizedBox(height: 20),
                  
                  TextFormField(
                    controller: emailCTRL,
                    decoration: InputDecoration(
                      hintText: 'Email',
                      filled: true,
                      fillColor: Colors.grey.withOpacity(0.24),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(Icons.email),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: 20,),
                  SizedBox(
                    width: double.infinity,
                  
                   child:ElevatedButton(
                    onPressed: () async {
                     if(emailCTRL.text.isEmpty){
                      AuthServices.showSnackBar('Please add email', context);
                     }else if(
                      !isValidEmail(emailCTRL.text)){
                        AuthServices.showSnackBar('Please enter a valid eamil', context);
                      }else{
                        setState(() {
                          isloading=true;
                        });
                       await AuthServices.resetForgetPasswordsendEmail(emailCTRL.text, context);
                        setState(() {
                          isloading=false;
                        });
                      }
                     
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(' Send password reset email',),
                  ),
                  ),
        ],
      ),
    ),
    ),
    );
  }
  bool isValidEmail(String email){
    final emailRegex =
    RegExp(r'^[@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$]');
    return emailRegex.hasMatch(email);
  }
}