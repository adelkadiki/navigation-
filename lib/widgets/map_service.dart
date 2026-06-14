import 'package:dio/dio.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_polyline_algorithm/google_polyline_algorithm.dart';
 
class MapService {
static const _apiKey = 'AIzaSyCrycLujtcaGDJFExJELD2YK72-e1uUSKk';
static const _routesUrl =
'https://routes.googleapis.com/directions/v2:computeRoutes';
 
// Step 3 — call Routes API
static Future<List<LatLng>> getRoute(
LatLng origin,
LatLng destination,
) async {
final dio = Dio();
final response = await dio.post(
_routesUrl,
options: Options(headers: {
'Content-Type': 'application/json',
'X-Goog-Api-Key': _apiKey,
'X-Goog-FieldMask':
'routes.polyline.encodedPolyline,'
'routes.duration,'
'routes.distanceMeters',
}),
data: {
'origin': {
'location': {
'latLng': {
'latitude': origin.latitude,
'longitude': origin.longitude,
}
}
},
'destination': {
'location': {
'latLng': {
'latitude': destination.latitude,
'longitude': destination.longitude,
}
}
},
'travelMode': 'DRIVE',
'routingPreference': 'TRAFFIC_AWARE',
},
);
 
// Step 4 — decode polyline
final encoded = response.data['routes'][0]
['polyline']['encodedPolyline'] as String;
 
return decodePolyline(encoded)
.map((p) => LatLng(p[0].toDouble(), p[1].toDouble()))
.toList();
}
}