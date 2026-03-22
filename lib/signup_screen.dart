import 'package:flutter/material.dart';
import 'package:flutter_application_9/Services/AuthServices/Auth_services.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  TextEditingController emailCTRL=TextEditingController();
    TextEditingController passwordCTRL=TextEditingController();
    bool loader =false;
  Widget build(BuildContext context) {
    

    return   Scaffold(
      body: SafeArea(
        child: SingleChildScrollView( 
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                
                Image.asset(
                  'images/signin_image2.png',
                  height: 200,
                  fit: BoxFit.cover,
                ),
                const Text(
                  'Sign Up',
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
                const SizedBox(height: 10),
                
           
                TextFormField(
                  controller: passwordCTRL,
                  decoration: InputDecoration(
                    hintText: 'Password',
                    filled: true,
                    fillColor: Colors.grey.withOpacity(0.24),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: GestureDetector(
                      onTap: () {},
                      child: const Icon(Icons.remove_red_eye_outlined),
                    ),
                  ),
                  keyboardType: TextInputType.visiblePassword,
                  obscureText: true,
                ),
                
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () {},
                      child: const Text('Forget your password?',
                          style: TextStyle(color: Colors.orange, fontSize: 13)),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

               
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('images/google_icon_image.png', height: 24),
                        const SizedBox(width: 10),
                        const Text('Google Sign in', style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

               
                SizedBox(
                  width: double.infinity,
                  child:
                  loader ? const Center(
                    child: CircularProgressIndicator(color:Colors.orange
                    ),

                  ):
                    ElevatedButton(
                    onPressed: () async {
                      setState(() {
                        loader=true;
                      });
                     await AuthServices.handleSignUp(  
                      emailCTRL.text.toString(),
                      passwordCTRL.text.toString(),
                       context);
                      setState(() {
                        loader=false;
              
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Sign Up', style: TextStyle(color: Colors.white)),
                  ),
                ),
                SizedBox(height: 20,),
                
              ],
            ),
          ),
        ),
      ),
    );
  
  }
}