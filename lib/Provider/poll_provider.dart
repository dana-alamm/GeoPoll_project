import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloudinary/cloudinary.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_9/Services/AuthServices/connctivity_service.dart';
import 'package:flutter_application_9/helper/database_helper.dart';
import 'package:flutter_application_9/helper/prefs_helper.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';

class PollProvider extends ChangeNotifier {

  final titleController = TextEditingController();

  List<TextEditingController> optionNameControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController()
  ];

  final List<File?> optionImages = [null, null, null];

  final ImagePicker _imagePicker = ImagePicker();

  bool loader = false;

  double?lat;
  double?long;

  final List<String> exisitingImage = [];

  Future<void> pickImage(int i) async {
    final pickedFile =
        await _imagePicker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      optionImages[i] = File(pickedFile.path);
      notifyListeners();
    }
  }
  PollProvider(){
    startConnectivitySync();
    
  }
 void startConnectivitySync(){
  final Service=ConnctivityService();
  Service.internetStatusStream.listen((online)async{
  if(online)
  {
    await trySyncLocalPolls();

  }
  });
 }
  void initializePoll(DocumentSnapshot poll) {
    final data = poll.data() as Map<String, dynamic>;

    titleController.text = data['title'];

    optionNameControllers.clear();
    optionImages.clear();
    exisitingImage.clear();

    final options =
        List<Map<String, dynamic>>.from(data['options']);

    for (var option in options) {
      optionNameControllers
          .add(TextEditingController(text: option['name']));
      exisitingImage.add(option['imageUrl'] ?? '');
      optionImages.add(null);
    }
  }
  Future<String?> uploadToCloudinary(File imageFile) async {
    const cloudName = 'dl9vvpkpf';
    const uploadPreset = 'r1cmnwwe';
    try {
      final uri = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
      final request = http.MultipartRequest('POST', uri);
      request.fields['upload_preset'] = uploadPreset;
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      final decoded = json.decode(responseBody);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return decoded['secure_url'];
      } else {
        log("Cloudinary Error: ${decoded['error']?['message'] ?? 'Unknown Error'}");
        return null;
      }
    } catch (e) {
      log("Cloudinary Exception: $e");
      return null;
    }
  }

   Future<void> checkSubmissionPossible(String creatorId,BuildContext context)async{ 
   final isOnline=await ConnctivityService().checkNow();
   if(isOnline){
    await submitPoll(creatorId,context);
    await SyncPrefs.setUnsyncedStatus(false);
   }
   
  else {  if(!validateForm(context)) return;
    try {
  final optionNames=optionNameControllers.map((e)=>e.text).toList();
  final optionFiles=optionImages;
  await DatabaseHelper().insertPollWithFiles(
    pollId: generateRandomId(),
     title: titleController.text,
      creatorId: creatorId,
       createdAt: DateTime.now(),
        optionNames: optionNames,
       optionFiles: optionFiles);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('No internet. Poll saved locally')));
      await SyncPrefs.setUnsyncedStatus(true);
}  catch (_) {
   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('failed to save poll locally')));
}}
   }

   Future<void>trySyncLocalPolls()
   async {
    final hasUnsynced = await SyncPrefs.hasUnsyncedPolls();
    final isOnline= await ConnctivityService().checkNow();

    if(hasUnsynced && isOnline)
    {
      final db = DatabaseHelper();
      final localPolls =await db.getAllPolls();


      for(var poll in localPolls)
      {
       final pollDoc=FirebaseFirestore.instance.collection('polls').doc();
       final pollId=pollDoc.id;
       final title=poll['title'];
       final creatorId=poll['creatorId'];
       final status=poll['status'];
       final totleVotes=poll['total_votes'];
       final options = await db.getOptionsForPoll(poll['id']);


       if(status == 'add')
       {
        final List<Map<String,dynamic>> firebaseOptions=[];
        for(int i=0;i<options.length;i++)
        {
         final option =options[i];
         final name=option['name'];
         final imagePath=option['imageUrl'];
         final imageFile= File(imagePath);
         final imageUrl=await uploadImage(imageFile, pollId, i);
         firebaseOptions.add({
          'name':name,
          'imageUrl':imageUrl,
          'votes':option['votes']??0

         });
        }
        
        final createdAt=DateTime.fromMicrosecondsSinceEpoch(poll['createdAt']);
        await FirebaseFirestore.instance.collection('polls').doc(pollId).set({
         'pollId' :pollId,
         'title':title,
         'creatorId':creatorId,
        'createdAt':createdAt,
        'total_votes':totleVotes,
        'options':firebaseOptions

        });
       
       }else if(status=='update'){
        final List<Map<String,dynamic>>firebaseOptions=[];
        for(int i=0;i<options.length;i++)
        {
          final option=options[i];
          final name=option['name'];
          final imagePath=option['imageUrl'];
          String? imageUrl;
          if(imagePath.startsWith('http')){
           imageUrl=imagePath;
          }else{
            final imageFile=File(imagePath);
            imageUrl=await uploadImage(imageFile, pollId, i);

          }
          firebaseOptions.add({
            'name':name,
            'imageUrl':imageUrl,
            'votes':option['votes']??0
          });
        }
        await FirebaseFirestore.instance.collection('polls').doc(poll['id']).update({
          'title':title,
          'options':firebaseOptions
        });
       }
       
      }
    }
   }
  Future<void> submitPoll(
      String userId, BuildContext context) async {

    if (!validateForm(context)) return;

    loader = true;
    notifyListeners();

    try {
      final pollDoc =
          FirebaseFirestore.instance.collection('Polls').doc();

      final pollId = pollDoc.id;

      final List<Map<String, dynamic>> options = [];

      for (int i = 0; i < optionNameControllers.length; i++) {

        final imageUrl =
            await uploadToCloudinary(optionImages[i]!);

        if (imageUrl == null) {
          throw Exception('Image upload Failed');
        }

        options.add({
          'name': optionNameControllers[i].text,
          'imageUrl': imageUrl,
          'votes': 0
        });
      }

      await pollDoc.set({
        'pollId': pollId,
        'title': titleController.text,
        'options': options,
        'createAt': FieldValue.serverTimestamp(),
        'createrId': userId,
        'lat':lat,
        'long':long,
        'total_votes': 0
      });

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Poll created Succesfully")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to create poll")));
    } finally {
      loader = false;
      notifyListeners();
    }
  }

  bool validateForm(BuildContext context) {

    if (titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Title is required")));
      return false;
    }

    for (int i = 0;
        i < optionNameControllers.length;
        i++) {

      if (optionNameControllers[i].text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    "Option ${i + 1} name is required")));
        return false;
      }
    }

    if (optionImages.contains(null)) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  "Please select an image for all options")));
      return false;
    }

    return true;
  }
  String generateRandomId([int length=20]){
    String chars=
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final rand =math.Random.secure();
    return List.generate(length, (index)=> chars[rand.nextInt(chars.length)])
    .join();
  }
  bool validateForm2(BuildContext context) {

    if (titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Title is required")));
      return false;
    }

    for (int i = 0;
        i < optionNameControllers.length;
        i++) {

      if (optionNameControllers[i].text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    "Option ${i + 1} name is required")));
        return false;
      }
    }

    return true;
  }

  Future<String?> uploadImage(
      File optionImage,
      String pollId,
      int i) async {

    try {
      final storageRef = FirebaseStorage.instance
          .ref()
          .child(
              'poll/$pollId${i.toString()}_$pollId.jpg');

      final uploadImage =
          await storageRef.putFile(optionImage);

      return await uploadImage.ref.getDownloadURL();

    } catch (e) {
      log('Error uploading image:$e');
      return null;
    }
  }

  Future<void> updatePoll(
      String pollId,
      BuildContext context) async {

    if (!validateForm2(context)) return;

    loader = true;
    notifyListeners();
     final isOnline =await ConnctivityService().checkNow();
    try {

      final List<Map<String, dynamic>> options = [];

      for (int i = 0; i < 3; i++) {

        String? imageUrl = exisitingImage[i];

        if (optionImages[i] != null) {
          if(isOnline)
          {imageUrl =
              await uploadImage(optionImages[i]!,
                  pollId, i);}
        else{
        imageUrl=optionImages[i]!.path;
        }
        }

        options.add({
          'name': optionNameControllers[i].text,
          'imageUrl': imageUrl
        });
      }

     if(isOnline) {
      await FirebaseFirestore.instance
          .collection('Polls')
          .doc(pollId)
          .update({
        "title": titleController.text,
        "options": options,
      });

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text("Poll edited Succesfully")));
      }
      else {
        final db =DatabaseHelper();
        
        await db.updatePollWithOptions(pollId, titleController.text,updatedOptions as List<Map<String, dynamic>>);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text("Failed to edit poll")));
    } finally {
      loader = false;
      notifyListeners();
    }
  }
  Future<void>fetchCurrentLocation()async{
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled =await Geolocator.isLocationServiceEnabled();
    if(!serviceEnabled) return Future.error('Location services are disabled');

    permission=await Geolocator.checkPermission();
    if(permission==LocationPermission.denied){
      permission=await Geolocator.requestPermission();
      if(permission==LocationPermission.denied)return Future.error('Denied');

    }
    Position position=await Geolocator.getCurrentPosition();
    lat=position.latitude;
    long=position.longitude;
    notifyListeners();
  }
 bool ispollNear(double pollLat,double pollLong,double userLat,double userLong){
  double distanceInMeters =Geolocator.distanceBetween(
    userLat, userLong, pollLat, pollLong
  );
  return distanceInMeters <=1000;
 }
}

class updatedOptions {
}

//   Future<String?> uploadToCloudinary(File file) async {}
  
//  }