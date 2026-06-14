import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:math';
import 'package:navigation/widgets/map_service.dart';

 
class NavigationScreen extends StatefulWidget {
const NavigationScreen({super.key});
@override
State createState() => _NavigationScreenState();
}
 
class _NavigationScreenState extends State<NavigationScreen> {
 
// Controllers
GoogleMapController? _mapController;
final _destLatCtrl = TextEditingController();
final _destLngCtrl = TextEditingController();
 
// State
Position? _userPosition;
LatLng? _destination;
List<LatLng> _routePoints = [];
bool _isLoading = false;
String? _errorMessage;
 
// Step 1 — get user location on init
@override
void initState() {
super.initState();
_getUserLocation();
}
 
Future<void> _getUserLocation() async {
setState(() => _isLoading = true);
try {
LocationPermission perm = await Geolocator.checkPermission();
if (perm == LocationPermission.denied) {
perm = await Geolocator.requestPermission();
}
if (perm == LocationPermission.deniedForever) {
throw 'Location permission permanently denied';
}
final pos = await Geolocator.getCurrentPosition(
desiredAccuracy: LocationAccuracy.bestForNavigation,
);
setState(() => _userPosition = pos);
} catch (e) {
setState(() => _errorMessage = e.toString());
} finally {
setState(() => _isLoading = false);
}
}
 
// Step 2B — parse destination from text fields
void _setDestination() {
final lat = double.tryParse(_destLatCtrl.text);
final lng = double.tryParse(_destLngCtrl.text);
if (lat == null || lng == null) {
setState(() => _errorMessage = 'Invalid coordinates');
return;
}
setState(() {
_destination = LatLng(lat, lng);
_errorMessage = null;
});
}
 
// Step 3+4+5 — fetch route and draw it
Future<void> _startNavigation() async {
if (_userPosition == null || _destination == null) return;
setState(() => _isLoading = true);
try {
final origin = LatLng(
_userPosition!.latitude,
_userPosition!.longitude,
);
// calls Routes API + decodes polyline
final points = await MapService.getRoute(origin, _destination!);
setState(() => _routePoints = points);
_fitMapToRoute(points);
} catch (e) {
setState(() => _errorMessage = e.toString());
} finally {
setState(() => _isLoading = false);
}
}
 
// Step 6 — fit camera to full route
void _fitMapToRoute(List<LatLng> points) {
final minLat = points.map((p) => p.latitude).reduce(min);
final maxLat = points.map((p) => p.latitude).reduce(max);
final minLng = points.map((p) => p.longitude).reduce(min);
final maxLng = points.map((p) => p.longitude).reduce(max);
_mapController?.animateCamera(
CameraUpdate.newLatLngBounds(
LatLngBounds(
southwest: LatLng(minLat, minLng),
northeast: LatLng(maxLat, maxLng),
), 100, // padding px
),
);
}
 
@override
Widget build(BuildContext context) {
final hasLocation = _userPosition != null;
final hasRoute = _routePoints.isNotEmpty;
 
return Scaffold(
body: Stack(children: [
 
// Map — shown only after location is obtained
if (hasLocation)
GoogleMap(
initialCameraPosition: CameraPosition(
target: LatLng(_userPosition!.latitude, _userPosition!.longitude),
zoom: 14,
),
myLocationEnabled: true,
myLocationButtonEnabled: true,
onMapCreated: (c) => _mapController = c,
polylines: hasRoute ? {
Polyline(
polylineId: const PolylineId('route'),
points: _routePoints,
color: Colors.blue,
width: 5,
),
} : {},
markers: {
if (hasLocation) Marker(
markerId: const MarkerId('origin'),
position: LatLng(_userPosition!.latitude, _userPosition!.longitude),
infoWindow: const InfoWindow(title: 'You are here'),
),
if (_destination != null) Marker(
markerId: const MarkerId('destination'),
position: _destination!,
infoWindow: const InfoWindow(title: 'Destination'),
),
},
),
 
// Loading spinner
if (_isLoading)
const Center(child: CircularProgressIndicator()),
 
// Bottom input panel
Positioned(
bottom: 0, left: 0, right: 0,
child: Container(
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
),
child: Column(children: [
// Error message
if (_errorMessage != null)
Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
 
// Destination lat/lng input fields
Row(children: [
Expanded(child: TextField(
controller: _destLatCtrl,
keyboardType: TextInputType.number,
decoration: const InputDecoration(labelText: 'Dest. Latitude'),
)),
const SizedBox(width: 12),
Expanded(child: TextField(
controller: _destLngCtrl,
keyboardType: TextInputType.number,
decoration: const InputDecoration(labelText: 'Dest. Longitude'),
)),
]),
const SizedBox(height: 12),
 
// Action buttons
Row(children: [
Expanded(
child: OutlinedButton(
onPressed: _setDestination,
child: const Text('Set destination'),
),
),
const SizedBox(width: 12),
Expanded(
child: ElevatedButton(
onPressed: (_destination != null && hasLocation)
? _startNavigation
: null, // disabled until both are set
child: const Text('Navigate'),
),
),
]),
]),
),
),
]),
);
}
 
@override
void dispose() {
_destLatCtrl.dispose();
_destLngCtrl.dispose();
super.dispose();
}
}