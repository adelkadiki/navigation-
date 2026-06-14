import 'package:flutter/material.dart';
import 'package:location/location.dart';

class LocationInput extends StatefulWidget {
  const LocationInput({super.key});

  @override
  State<LocationInput> createState() => _LocationInputState();
}

class _LocationInputState extends State<LocationInput> {
  void _getLocation() async {
    try {
      final location = Location();
      final data = await location.getLocation();

      if (data.latitude == null || data.longitude == null) {
        print('No coordinates received');
        return;
      }

      print('Latitude: ${data.latitude}');
      print('Longitude: ${data.longitude}');
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 170,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(
              width: 1,
              color: Color.fromARGB(255, 167, 157, 157),
            ),
          ),
          child: Text(
            'No Location Chosen',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color.fromARGB(255, 239, 231, 231)),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              icon: const Icon(Icons.location_on),
              onPressed: () {
                _getLocation();
              },
              label: const Text('Get Current Location'),
            ),
            TextButton.icon(
              icon: const Icon(Icons.map),
              onPressed: () {},
              label: const Text('Get Location on Map'),
            ),
          ],
        ),
      ],
    );
  }
}
