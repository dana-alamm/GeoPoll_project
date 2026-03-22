// import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_9/Provider/poll_provider.dart';
//import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class EditPollScreen extends StatefulWidget {
  final DocumentSnapshot poll;
  const EditPollScreen({super.key ,required this.poll});

  @override
  State<EditPollScreen> createState() => _EditPollScreenState();
}

class _EditPollScreenState extends State<EditPollScreen> {
  //  final titleController =TextEditingController();
  // List<TextEditingController> optionNameControllers=[];
  // final List<File?> optionImages =[];
  // // final List<String>? exisitingImage=[];
  // final ImagePicker _imagePicker = ImagePicker();
  // bool loader=false;

  @override
  void initState(){
    super.initState();
    final provider =Provider.of<PollProvider>(context,listen: false);
    provider.initializePoll(widget.poll);
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<PollProvider>(
      builder: (_,pollProvider,child) {
        return Scaffold(
          appBar:AppBar(
            title: Text('Edit Poll'),
            centerTitle: true,
        
          ),
          body: SingleChildScrollView(
            child:Column(
              children: [
                      Container(
                margin: const EdgeInsets.all(10.0) ,
                decoration: BoxDecoration(
                  color:Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color:Colors.grey.withOpacity(0.24),
                  ),
                  boxShadow: [  
                  BoxShadow(
                  color:Colors.grey.withOpacity(0.2),
                  blurRadius: 6,
                  spreadRadius: 1,
                  offset: Offset(0, 3),
                  ),]
                ),
                
                child: TextFormField(
                  controller: pollProvider.titleController ,
                  decoration: InputDecoration(
                    hintText: 'Poll Title',
                  ),
                ),
              ),
                 for(int i=0;i<pollProvider.optionNameControllers.length;i++)
              Container(
               margin: const EdgeInsets.all(10.0) ,
               padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color:Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color:Colors.grey.withOpacity(0.24),
                  ),
                  boxShadow: [  
                  BoxShadow(
                  color:Colors.grey.withOpacity(0.2),
                  blurRadius: 6,
                  spreadRadius: 1,
                  offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                         controller: pollProvider.optionNameControllers[i],
                         decoration: InputDecoration(
                labelText: 'Option ${i+1} Name',
                         ),
                ),
              ),
              SizedBox(width: 15,),
              GestureDetector(
                onTap:() {
                pollProvider. pickImage(i);
                },
                child:pollProvider.optionImages[i]!=null?
           ClipRRect(
            borderRadius: BorderRadius.circular(10),
             child: Image.file(
             pollProvider. optionImages[i]!,height: 50,width: 50,fit:BoxFit.cover,),
           )
           :
          pollProvider. exisitingImage?[i]!=null?
           ClipRRect(
            borderRadius: BorderRadius.circular(10),
             child: Image.network(
              pollProvider.exisitingImage![i],height: 50,width: 50,fit:BoxFit.cover,),
           )
           :Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color:Colors.grey[300]),
               height: 50,
               width: 50,
               
              child:Icon(Icons.image),
            ),
            
              
              ),
             
           
            
           
            ],
          
          ),
        ),
          SizedBox(height: 30,),
         pollProvider.loader? Center(child:CircularProgressIndicator(color:Colors.orange))
             : ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent,shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(8)),
                padding: EdgeInsets.symmetric(horizontal: 16,vertical: 10)),
                
                onPressed: (){
               pollProvider. updatePoll(widget.poll.id, context);
                }, 
              child: Text('Edit Poll',style: TextStyle(fontSize: 14,color:Colors.white),)),
              ],
            ),
          ),
        );
      }
    );
  }
//   Future<void> pickImage(int i) async {
//     final pickedFile =await _imagePicker.pickImage(
//       source: ImageSource.gallery
//       );
//     if(pickedFile!=null){
//       //optionImages[i]=File(pickedFile.path);
//       setState(() {
//         optionImages[i]=File(pickedFile.path);
//         // optiom[i]=File(pickedFile.path);
//       });
//     }
     
//   }
//     bool validateForm(BuildContext context){
//   if(titleController.text.isEmpty){
//     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Title is required")));
//     return false;

//   }
//   for(int i=0;i<optionNameControllers.length;i++){
//     if(optionNameControllers[i].text.isEmpty){
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Option ${i+1} name is required")));
//       return false;
//     }
   
//   }
//   return true;
//   }
//      Future<void> updatePoll(String pollId,BuildContext context) async {
//     if(!validateForm(context)) return;
//     setState(() {
//       loader=true;
//     });
//     try{
   
//     final List<Map<String,dynamic>>options =[];
//     for(int i=0;i<3;i++){
//       String? imageUrl =exisitingImage![i];
//       if(optionImages[i]!=null){
//         imageUrl=await uploadImage(optionImages[i]!, pollId, i);
//       }
//       options.add({'name':optionNameControllers[i].text,'imageUrl':imageUrl});
//     }
     
//     await FirebaseFirestore.instance.collection('polls').doc(pollId).update({
//       "title":titleController.text,
//       "options":options,
//     });
//      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Poll edited Succesfully")));
//    //  Navigator.pop(context);
    
//     }catch(e){
//    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to edit poll")));
//     } finally{
//       setState(() {
//         loader=false;
//       });
//     }
    
//   }
//   Future<String?> uploadImage(File optionImage ,String pollId, int i) async {
//   try {
//     final storageRef=FirebaseStorage.instance.ref().child('poll/$pollId${i.toString()}_$pollId.jpg');
//     final uploadImage=await storageRef.putFile(optionImage);
//     return await uploadImage.ref.getDownloadURL();
//   } catch (e) {
//     log('Error uploading image:$e');
//     return null;
//   }
//  }
}
