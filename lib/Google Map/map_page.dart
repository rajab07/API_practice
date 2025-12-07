import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  LatLng? _currentposition;
late GoogleMapController _googleMapController;
Set<Marker> _marker={};
  @override
  void initState() {
    _deteminedPosition();
    super.initState();
  }

  void _deteminedPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Location permissions are permanently denied, we cannot request permissions.');
    }

    final LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 100,
    );

    // ✅ fixed line
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    final latLng=LatLng(position.latitude, position.longitude);
    setState(() {
      _currentposition=latLng;
      _marker={
        Marker(markerId: MarkerId("currentLocation"),position: latLng,
        infoWindow: InfoWindow(title: "Hello I am here "),
        icon: BitmapDescriptor.defaultMarker,
        ),
      };
    });
    if(_currentposition!=null){
    _googleMapController.animateCamera(CameraUpdate.newLatLng(_currentposition!));
  }

  }
  // move camera to the current location
void onMapController(GoogleMapController controller){
  _googleMapController=controller;
  if(_currentposition!=null){
    _googleMapController.animateCamera(CameraUpdate.newLatLng(_currentposition!));
  }

}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GoogleMap(
        onMapCreated: onMapController,
        initialCameraPosition: CameraPosition(
          target:_currentposition??
         LatLng(37.43296265331129, -122.08832357078792),
          tilt: 59.440717697143555,
          zoom: 19.151926040649414,
        
        ),
        myLocationEnabled: true,
        myLocationButtonEnabled:true,
        markers: _marker,
      ),
      floatingActionButton:FloatingActionButton(onPressed: (){
        _deteminedPosition();
      },
      child: Icon(Icons.my_location_sharp),
      
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
