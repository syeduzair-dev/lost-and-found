// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:geocoding/geocoding.dart';

// class MapPickerScreen extends StatefulWidget {
//   const MapPickerScreen({super.key});

//   @override
//   State<MapPickerScreen> createState() => _MapPickerScreenState();
// }

// class _MapPickerScreenState extends State<MapPickerScreen> {
//   GoogleMapController? _controller;

//   LatLng? _selectedPosition;
//   String _address = "";

//   static const CameraPosition _initialPosition = CameraPosition(
//     target: LatLng(24.8607, 67.0011), // Karachi default
//     zoom: 12,
//   );

//   @override
//   void initState() {
//     super.initState();
//     _getCurrentLocation();
//   }

//   Future<void> _getCurrentLocation() async {
//     LocationPermission permission = await Geolocator.requestPermission();

//     Position position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high);

//     final latLng = LatLng(position.latitude, position.longitude);

//     _moveCamera(latLng);
//     _updateAddress(latLng);
//   }

//   // void _moveCamera(LatLng latLng) {
//   //   _controller?.animateCamera(CameraUpdate.newLatLng(latLng));

//   //   setState(() {
//   //     _selectedPosition = latLng;
//   //   });
//   // }
//   void _moveCamera(LatLng latLng) {
//     setState(() {
//       _selectedPosition = latLng;
//     });

//     if (_controller != null) {
//       _controller!.animateCamera(
//         CameraUpdate.newLatLng(latLng),
//       );
//     }
//   }

//   Future<void> _updateAddress(LatLng latLng) async {
//     List<Placemark> placemarks =
//         await placemarkFromCoordinates(latLng.latitude, latLng.longitude);

//     final place = placemarks.first;

//     setState(() {
//       _address = "${place.street}, ${place.locality}, ${place.country}";
//     });
//   }

//   void _onMapTap(LatLng position) {
//     _moveCamera(position);
//     _updateAddress(position);
//   }

//   void _confirmLocation() {
//     Navigator.pop(context, {
//       "lat": _selectedPosition?.latitude,
//       "lng": _selectedPosition?.longitude,
//       "address": _address,
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Pick Location")),
//       body: Stack(
//         children: [
//           GoogleMap(
//             initialCameraPosition: _initialPosition,
//             myLocationEnabled: true,
//             myLocationButtonEnabled: true,
//             onMapCreated: (controller) => _controller = controller,
//             onTap: _onMapTap,
//             markers: _selectedPosition == null
//                 ? {}
//                 : {
//                     Marker(
//                       markerId: const MarkerId("selected"),
//                       position: _selectedPosition!,
//                     )
//                   },
//           ),

//           // Bottom Card
//           Positioned(
//             bottom: 20,
//             left: 15,
//             right: 15,
//             child: Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(14),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(_address.isEmpty ? "Select location" : _address),
//                   const SizedBox(height: 10),
//                   ElevatedButton(
//                     onPressed:
//                         _selectedPosition == null ? null : _confirmLocation,
//                     child: const Text("Confirm Location"),
//                   )
//                 ],
//               ),
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final MapController _mapController = MapController();

  LatLng _selectedPosition = LatLng(24.8607, 67.0011); // default Karachi
  String _address = "";

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  // 📍 GET CURRENT LOCATION
  Future<void> _getCurrentLocation() async {
    LocationPermission permission = await Geolocator.requestPermission();

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    LatLng current = LatLng(position.latitude, position.longitude);

    setState(() {
      _selectedPosition = current;
    });

    _mapController.move(current, 15);

    _updateAddress(current);
  }

  // 📍 ADDRESS FROM LAT LNG
  Future<void> _updateAddress(LatLng point) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(point.latitude, point.longitude);

      final place = placemarks.first;

      setState(() {
        _address = "${place.street}, ${place.locality}, ${place.country}";
      });
    } catch (e) {
      setState(() {
        _address = "Address not found";
      });
    }
  }

  // 📍 MAP TAP
  void _onTap(TapPosition tapPosition, LatLng point) {
    setState(() {
      _selectedPosition = point;
    });

    _updateAddress(point);
  }

  // 📍 CONFIRM LOCATION
  void _confirmLocation() {
    Navigator.pop(context, {
      "lat": _selectedPosition.latitude,
      "lng": _selectedPosition.longitude,
      "address": _address,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pick Location")),

      body: Stack(
        children: [
          // 🗺 MAP
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _selectedPosition,
              initialZoom: 13,
              onTap: _onTap,
            ),
            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: 'com.example.lost_found_campus',
              ),

              MarkerLayer(
                markers: [
                  Marker(
                    point: _selectedPosition,
                    width: 50,
                    height: 50,
                    child: const Icon(
                      Icons.location_pin,
                      size: 45,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // 📍 BOTTOM CARD
          Positioned(
            bottom: 20,
            left: 15,
            right: 15,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 8,
                    color: Colors.black12,
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _address.isEmpty ? "Select location on map" : _address,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _getCurrentLocation,
                          icon: const Icon(Icons.my_location),
                          label: const Text("Current"),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _confirmLocation,
                          child: const Text("Confirm"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}