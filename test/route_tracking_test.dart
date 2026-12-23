import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:novaride_rider/core/utils/map_icons.dart';
import 'package:novaride_rider/core/utils/route_tracking.dart';

void main() {
  // A straight road going north, one point about every 111 m.
  final route = [
    for (var i = 0; i <= 10; i++) LatLng(33.50 + i * 0.001, 36.30),
  ];

  test('driven part of the route disappears, line starts at the car', () {
    final trim = RouteTracking.trim(route, const LatLng(33.5035, 36.30));
    expect(trim.offRoute, isFalse);
    expect(trim.remaining.first.latitude, closeTo(33.5035, 1e-6));
    expect(trim.remaining.length, 8); // car + points 4..10
    expect(trim.remaining.last, route.last);
  });

  test('a few metres off the road still snaps to it', () {
    final trim = RouteTracking.trim(route, const LatLng(33.5035, 36.30030));
    expect(trim.offRoute, isFalse);
    expect(trim.distanceMeters, lessThan(40));
  });

  test('far from the road means the route must be fetched again', () {
    final trim = RouteTracking.trim(route, const LatLng(33.5035, 36.3100));
    expect(trim.offRoute, isTrue);
    expect(trim.remaining, route);
  });

  test('at the destination almost nothing is left', () {
    final trim = RouteTracking.trim(route, route.last);
    expect(trim.remaining.length, lessThanOrEqualTo(2));
  });

  test('vehicle types map onto our pictures', () {
    expect(MapIcons.vehicleKey('motor'), 'motorcycle');
    expect(MapIcons.vehicleKey('TAXI'), 'taxi');
    expect(MapIcons.vehicleKey('wheelchair_accessible'), 'car');
    expect(MapIcons.vehicleKey(null), 'car');
  });
}
