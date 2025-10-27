import 'dart:convert';

import 'package:favorite_places/models/place.dart';
import 'package:favorite_places/screens/map.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

class LocationInput extends StatefulWidget {
  const LocationInput({required this.onSelectLocation, super.key});
  final void Function(PlaceLocation location) onSelectLocation;
  @override
  State<LocationInput> createState() => _LocationInputState();
}

class _LocationInputState extends State<LocationInput> {
  PlaceLocation? _pickedLocation;
  var _isGettingLocation = false;

  String get locationImage {
    if (_pickedLocation == null) {
      return '';
    }
    final la = _pickedLocation!.latitude;
    final long = _pickedLocation!.longitude;

    return 'https://maps.locationiq.com/v3/staticmap?key=pk.09a0ca84d2bf80ea89907bbb13ed0786&center=$la,$long&zoom=16&size=600x300&markers=icon:large-blue-cutout|$la,$long';
  }

  void getCurrentLocation() async {
    Location location = Location();

    bool serviceEnabled;
    PermissionStatus permissionGranted;
    LocationData locationData;

    serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        return;
      }
    }

    permissionGranted = await location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return;
      }
    }

    setState(() {
      _isGettingLocation = true;
    });

    locationData = await location.getLocation();

    final double? la = locationData.latitude;
    final double? long = locationData.longitude;

    if (long == null || la == null) {
      return;
    }
    _savePlace(la: la, long: long);

    // {place_id: 48088758, licence: https://locationiq.com/attribution, osm_type: way, osm_id: 32590945, lat: 30.063317554772286, lon: 31.211660118855008, display_name: Wabour El Salg Street, El Agouza, Giza, 12658, Egypt, address: {road: Wabour El Salg Street, suburb: El Agouza, city: Giza, state: Giza, postcode: 12658, country: Egypt, country_code: eg}, boundingbox: [30.063222, 30.0634279, 31.2106452, 31.212539]}
  }

  void _savePlace({required double la, required double long}) async {
    final url = Uri.parse(
      'https://us1.locationiq.com/v1/reverse?key=pk.09a0ca84d2bf80ea89907bbb13ed0786&lat=$la&lon=$long&format=json&',
    );

    final placeLocation = await http.get(url);

    final resData = json.decode(placeLocation.body);
    final address = resData['display_name'];

    setState(() {
      _isGettingLocation = false;

      _pickedLocation = PlaceLocation(
        latitude: la,
        longitude: long,
        address: address,
      );
    });

    widget.onSelectLocation(_pickedLocation!);
  }

  void _selectOnMap() async {
    final mapLocation = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (context) {
          return MapScreen();
        },
      ),
    );

    if (mapLocation == null) {
      return;
    }

    _savePlace(la: mapLocation.latitude, long: mapLocation.longitude);
  }

  @override
  Widget build(BuildContext context) {
    Widget previewContent = Text(
      'no location',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );

    if (_isGettingLocation) previewContent = CircularProgressIndicator();

    if (!_isGettingLocation && _pickedLocation != null) {
      previewContent = Image.network(
        locationImage,
        fit: BoxFit.cover,
        height: double.infinity,
        width: double.infinity,
      );
    }

    return Column(
      children: [
        Container(
          height: 170,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
              width: 1,
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.2),
            ),
          ),

          child: previewContent,
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              icon: Icon(Icons.location_on),
              label: Text('Get current location'),
              onPressed: () {
                getCurrentLocation();
              },
            ),
            TextButton.icon(
              icon: Icon(Icons.map),
              label: Text('select on map'),
              onPressed: _selectOnMap,
            ),
          ],
        ),
      ],
    );
  }
}
