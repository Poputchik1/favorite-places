import 'package:favorite_places/models/place.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({
    this.place = const PlaceLocation(
      address: '',
      latitude: 37.422,
      longitude: -122.084,
    ),
    super.key,
    this.isSelecting = true,
  });
  final PlaceLocation? place;
  final bool isSelecting;
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng? _pickedLocation;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isSelecting ? 'Pick Your Location' : 'Your Location',
        ),
        actions: [
          if (widget.isSelecting)
            IconButton(
              onPressed: () {
                Navigator.of(context).pop(_pickedLocation);
              },
              icon: Icon(Icons.save),
            ),
        ],
      ),

      body: FlutterMap(
        options: MapOptions(
          onTap: widget.isSelecting
              ? (tapPosition, point) {
                  setState(() {
                    _pickedLocation = point;
                  });
                }
              : null,

          initialCenter: LatLng(
            widget.place!.latitude,
            widget.place!.longitude,
          ),
          initialZoom: 16,
        ),

        children: [
          TileLayer(
            urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
            subdomains: ['a', 'b', 'c'],
            userAgentPackageName: 'com.example.favorite_places',
          ),
          MarkerLayer(
            markers: (_pickedLocation == null && widget.isSelecting)
                ? []
                : [
                    Marker(
                      point:
                          _pickedLocation ??
                          LatLng(
                            widget.place!.latitude,
                            widget.place!.longitude,
                          ),

                      child: Icon(
                        Icons.location_pin,
                        color: Colors.blue,
                        size: 50,
                      ),
                    ),
                  ],
          ),
        ],
      ),
    );
  }
}
