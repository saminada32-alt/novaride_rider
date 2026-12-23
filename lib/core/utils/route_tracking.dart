import 'dart:math' as math;
import 'package:google_maps_flutter/google_maps_flutter.dart';

class RouteTrim {
  /// The part of the route still ahead, starting at the vehicle.
  final List<LatLng> remaining;

  /// The vehicle is further from the route than allowed: it took another road
  /// and the route should be fetched again.
  final bool offRoute;

  /// Metres between the vehicle and the closest point of the route.
  final double distanceMeters;

  const RouteTrim(this.remaining, this.offRoute, this.distanceMeters);
}

/// Keeps the line on the map in step with a moving vehicle: the stretch it has
/// already driven disappears and the line always starts at the vehicle.
class RouteTracking {
  RouteTracking._();

  static const _earth = 6371000.0;

  /// Metres between two points (equirectangular, fine at city scale).
  static double meters(LatLng a, LatLng b) {
    final x = _rad(b.longitude - a.longitude) *
        math.cos(_rad((a.latitude + b.latitude) / 2));
    final y = _rad(b.latitude - a.latitude);
    return math.sqrt(x * x + y * y) * _earth;
  }

  static double _rad(double d) => d * math.pi / 180;

  /// Cuts [route] at the point closest to [position].
  static RouteTrim trim(
    List<LatLng> route,
    LatLng position, {
    double maxOffRouteMeters = 70,
  }) {
    if (route.length < 2) return RouteTrim(route, false, 0);

    var bestDist = double.infinity;
    var bestIndex = 0;
    var bestPoint = route.first;

    for (var i = 0; i < route.length - 1; i++) {
      final p = _project(position, route[i], route[i + 1]);
      final d = meters(position, p);
      if (d < bestDist) {
        bestDist = d;
        bestIndex = i;
        bestPoint = p;
      }
    }

    if (bestDist > maxOffRouteMeters) return RouteTrim(route, true, bestDist);

    final rest = <LatLng>[bestPoint, ...route.sublist(bestIndex + 1)];
    return RouteTrim(rest, false, bestDist);
  }

  /// Closest point to [p] on the segment [a]-[b].
  static LatLng _project(LatLng p, LatLng a, LatLng b) {
    final cosLat = math.cos(_rad(a.latitude));
    final ax = a.longitude * cosLat, ay = a.latitude;
    final bx = b.longitude * cosLat, by = b.latitude;
    final px = p.longitude * cosLat, py = p.latitude;
    final dx = bx - ax, dy = by - ay;
    final len2 = dx * dx + dy * dy;
    if (len2 == 0) return a;
    final t = (((px - ax) * dx + (py - ay) * dy) / len2).clamp(0.0, 1.0);
    return LatLng(a.latitude + (b.latitude - a.latitude) * t,
        a.longitude + (b.longitude - a.longitude) * t);
  }

  /// Point [t] (0..1) of the way from [a] to [b].
  static LatLng lerp(LatLng a, LatLng b, double t) => LatLng(
        a.latitude + (b.latitude - a.latitude) * t,
        a.longitude + (b.longitude - a.longitude) * t,
      );
}
