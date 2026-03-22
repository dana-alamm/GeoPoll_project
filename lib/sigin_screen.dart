// import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_9/Provider/App_Auth_Provider.dart';
//import 'package:flutter_application_9/Provider/Auth_provider.dart';
import 'package:flutter_application_9/Services/AuthServices/Auth_services.dart';
import 'package:flutter_application_9/Services/AuthServices/forget_password_screen.dart';
import 'package:flutter_application_9/signup_screen.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';
//import 'package:provider/provider.dart';
//import 'provider/auth_provider.dart';
class SiginScreen extends StatefulWidget {
  const SiginScreen({super.key});

  @override
  State<SiginScreen> createState() => _SiginScreenState();
}

class _SiginScreenState extends State<SiginScreen> {
  TextEditingController emailCTRL = TextEditingController();
  TextEditingController passwordCTRL = TextEditingController();
//   bool loader= false;
//  bool showPassword=false;
  @override
  Widget build(BuildContext context) {
   // final authProv = context.watch<AuthProvider>();
    return Scaffold(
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
                  'Sign In',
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
                
           
              Consumer<AppAuthProvider>(
                  builder: (_,authProvider,child) {
                    return TextFormField(
                      controller: passwordCTRL,
                      
                       obscureText:authProvider.showPassword,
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
                          
                          onTap: () {
                           authProvider.setShowPassword(!authProvider.showPassword);
                          },
                          child:  Icon(authProvider.showPassword? Icons.visibility_off:Icons.visibility_outlined),
                        ),
                      ),
                       keyboardType: TextInputType.visiblePassword,
                       //obscureText: true,
                    );
                  }
                ),
                
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context,
                         PageTransition(child:ForgetPasswordScreen(),
                         type: PageTransitionType.fade));
                        
                      },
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

               
                Consumer<AppAuthProvider>(
                  builder: (_,authProvider,child) {
                    return SizedBox(
                      width: double.infinity,
                      child: authProvider.isLoading
                     ? const Center(
                        child:CircularProgressIndicator(
                          color:Colors.orange,
                        ),
                      )
                      :ElevatedButton(
                        onPressed: () async {
                          authProvider.setIsLoading(!authProvider.isLoading);
                           await AuthServices.handleSignIn(emailCTRL.text.toString(), 
                          passwordCTRL.text.toString(),
                           context);
                           authProvider.setIsLoading(!authProvider.isLoading);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Sign in', style: TextStyle(color: Colors.white)),
                      ),
                    );
                  }
                ),
                SizedBox(height: 20,),
                Row(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                  Text('Dont have an account ?' ,style: TextStyle(
                    color:Colors.black,
                    fontSize: 15,

                  ),
                  
                  ),
                  GestureDetector(
                    onTap: (){
                      Navigator.pushAndRemoveUntil(context,
                       MaterialPageRoute(builder: (context)=>SignupScreen()),(route)=>false );
                    },
                   child: Text('Sign Up',style: TextStyle(color:Colors.orange,fontSize: 16,
                   decoration: TextDecoration.underline,fontWeight: FontWeight.w600,decorationColor: Colors.orange),),
                  ),
                 ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


