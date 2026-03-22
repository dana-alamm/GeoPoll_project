import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_application_9/Provider/poll_provider.dart';
import 'package:flutter_application_9/map_picker_screen.dart';
import 'dart:convert'; //  for json.decode
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart'; 
import 'package:latlong2/latlong.dart'; 
// import 'package:flutter_application_9/screens/map_picker_screen.dart';

class CreatePollScreen extends StatefulWidget {
  final String currentUserId;

  const CreatePollScreen({super.key, required this.currentUserId});

  @override
  State<CreatePollScreen> createState() => _CreatePollScreenState();
}

class _CreatePollScreenState extends State<CreatePollScreen> {
  
  Future<String?> uploadToCloudinary(File imageFile) async {
    const cloudName = 'dl9vvpkpf';
    const uploadPreset = 'r1cmnwwe';
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );
    final request = http.MultipartRequest('POST', uri);
    request.fields['upload_preset'] = uploadPreset;
    request.files.add(
      await http.MultipartFile.fromPath('file', imageFile.path),
    );
    final response = await request.send();
    final responseBody = await response.stream.bytesToString();
    final decoded = json.decode(responseBody);
    if (response.statusCode == 200) {
      return decoded['secure_url'];
    } else {
      throw Exception(decoded['error']['message']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PollProvider>(
      builder: (_, pollProvider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Create a new Poll'),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView( 
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.all(10.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: Colors.grey.withOpacity(0.24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 6,
                          spreadRadius: 1,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: pollProvider.titleController,
                      decoration: const InputDecoration(
                        hintText: 'Poll Title',
                        contentPadding: EdgeInsets.symmetric(horizontal: 10),
                      ),
                    ),
                  ),
                  for (int i = 0; i < 3; i++)
                    Container(
                      margin: const EdgeInsets.all(10.0),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: Colors.grey.withOpacity(0.24),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 6,
                            spreadRadius: 1,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: pollProvider.optionNameControllers[i],
                              decoration: InputDecoration(
                                labelText: 'Option ${i + 1} Name',
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          GestureDetector(
                            onTap: () {
                              pollProvider.pickImage(i);
                            },
                            child: pollProvider.optionImages[i] != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.file(
                                      pollProvider.optionImages[i]!,
                                      height: 50,
                                      width: 50,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: Colors.grey[300],
                                    ),
                                    height: 50,
                                    width: 50,
                                    child: const Icon(Icons.image),
                                  ),
                          ),
                        ],
                      ),
                    ),

                  
                  const SizedBox(height: 10),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: pollProvider.lat != null ? Colors.green : Colors.blueGrey,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(Icons.location_on, color: Colors.white),
                      label: Text(
                        pollProvider.lat != null 
                            ? "Location Selected ✅" 
                            : "Choose Poll Location",
                        style: const TextStyle(color: Colors.white),
                      ),
                      onPressed: () async {
                      
                         final LatLng? result = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const MapPickerScreen()),
                        );

                        if (result != null) {
                          pollProvider.lat = result.latitude;
                          pollProvider.long = result.longitude;
                          pollProvider.notifyListeners(); 
                        }
                        
                      },
                    ),
                  ),
                  

                  const SizedBox(height: 30),
                  pollProvider.loader
                      ? const Center(child: CircularProgressIndicator(color: Colors.orange))
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orangeAccent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          ),
                          onPressed: () {
                            pollProvider.checkSubmissionPossible(widget.currentUserId, context);
                          },
                          child: const Text(
                            'Create Poll',
                            style: TextStyle(fontSize: 14, color: Colors.white),
                          ),
                        ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}