import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  LatLng pickedLocation=LatLng(31.95, 35.91);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Choose a Location'),
        actions: [
          IconButton(onPressed: (){
            Navigator.pop(context,pickedLocation);
          },
           icon: Icon(Icons.check,color: Colors.green,size:30),
           )
        ],
      ),
      body:FlutterMap(
        options: MapOptions(
          initialCenter: pickedLocation,
          initialZoom: 13.0,
          onPositionChanged: (position,hasGesture){
            if(hasGesture){
              setState(() {
                pickedLocation=position.center!;
              });
            }
          }
        ),
        children: [
          TileLayer(
           // urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
           urlTemplate: 'https://{s}.tile.openstreetmap.fr/hot/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.your_app_name.app',
          ),
          Center(
            child: Icon(Icons.location_on, color: Colors.red, size: 45),
          ),
        ],),
    );
  }
}