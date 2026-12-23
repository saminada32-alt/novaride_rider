import 'package:flutter/material.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../l10n/app_localizations.dart';
import '../../models/ride_model.dart';
import '../rider_driver_avatar.dart';
import 'syrian_plate_view.dart';
import 'vehicle_illustration.dart';

/// Uber/Bolt-style UI for the rider active-ride bottom sheet.
class RiderActiveRideUi {
  RiderActiveRideUi._();

  static const Color _uberBlack = Color(0xFF000000);

  static String vehicleSubtitle(Map<String, dynamic>? vehicle) {
    if (vehicle == null) return '';
    final color = vehicle['color']?.toString().trim() ?? '';
    final brand = vehicle['brand']?.toString().trim() ?? '';
    final model = vehicle['model']?.toString().trim() ?? '';
    return [color, brand, model].where((s) => s.isNotEmpty).join(' ');
  }

  static String plateText(Map<String, dynamic>? vehicle) =>
      vehicle?['plateNumber']?.toString().trim() ?? '';

  static Widget sheetHandle() => Center(
    child: Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    ),
  );

  static String _clock(BuildContext context, int minutes) {
    final t = TimeOfDay.fromDateTime(
      DateTime.now().add(Duration(minutes: minutes)),
    );
    return MaterialLocalizations.of(context).formatTimeOfDay(t);
  }

  /// The first thing the rider sees: what is happening, and how long it takes.
  /// The minutes are shown very large; the clock time sits underneath.
  static Widget statusHero({
    required BuildContext context,
    required RideModel ride,
    required AppLocalizations t,
    int? liveEtaMinutes,
    VoidCallback? onMore,
  }) {
    final minutes = liveEtaMinutes ?? ride.etaMinutes ?? 0;
    final status = ride.status;

    late final String label;
    late final Color dot;
    switch (status) {
      case RideStatus.searching:
        label = t.findYourDriver;
        dot = Colors.orange;
        break;
      case RideStatus.driver_assigned:
        label = t.yourDriverIsOnTheWay;
        dot = Colors.blue;
        break;
      case RideStatus.driver_arrived:
        label = t.driverHasArrived;
        dot = Colors.green;
        break;
      case RideStatus.passenger_onboard:
        label = t.youAreOnBoard;
        dot = Colors.teal;
        break;
      case RideStatus.trip_started:
        label = t.headingToDestination;
        dot = Colors.teal;
        break;
      default:
        label = t.yourDriverIsOnTheWay;
        dot = Colors.blue;
    }

    final showMinutes =
        minutes > 0 &&
        (status == RideStatus.driver_assigned ||
            status == RideStatus.trip_started ||
            status == RideStatus.passenger_onboard);
    final clockText = !showMinutes
        ? null
        : status == RideStatus.driver_assigned
        ? t.rideDriverArrivesAt(_clock(context, minutes))
        : t.rideYouArriveAt(_clock(context, minutes));

    Widget big;
    if (status == RideStatus.searching) {
      big = Row(
        children: [
          const SizedBox(
            width: 30,
            height: 30,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              t.rideSearchingHint,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.grey.shade800,
              ),
            ),
          ),
        ],
      );
    } else if (status == RideStatus.driver_arrived) {
      big = Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFF16A34A),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              t.driverHasArrived,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                height: 1.1,
                color: _uberBlack,
              ),
            ),
          ),
        ],
      );
    } else if (showMinutes) {
      big = Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            '$minutes',
            style: const TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.w900,
              height: 1.0,
              color: _uberBlack,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            t.minutesShort,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      );
    } else {
      big = Text(
        label,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          height: 1.15,
          color: _uberBlack,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 12, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: dot.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: dot,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color.lerp(dot, Colors.black, 0.45),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                big,
                if (clockText != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    clockText,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onMore != null)
            IconButton(
              onPressed: onMore,
              icon: const Icon(Icons.more_horiz_rounded),
              color: Colors.grey.shade700,
            ),
        ],
      ),
    );
  }

  /// The driver's own photo of the car when there is one, otherwise our
  /// illustration of that vehicle type.
  static Widget _carVisual(
    Map<String, dynamic>? vehicle,
    String? rideVehicleType,
  ) {
    var id = (vehicle?['type'] ?? rideVehicleType ?? 'car').toString();
    if (id == 'motor' || id == 'bike' || id == 'scooter') id = 'motorcycle';
    final illustration = VehicleIllustration(vehicleId: id, width: 200);
    if (riderVehicleImageUrl(vehicle) != null) {
      return riderVehicleImage(vehicle, height: 118, fallback: illustration);
    }
    return illustration;
  }

  static Widget driverCard({
    required AppLocalizations t,
    required String driverName,
    required String ratingText,
    required String plate,
    required String vehicleDesc,
    required Map<String, dynamic>? driver,
    required Map<String, dynamic>? vehicle,
    String? rideVehicleType,
    VoidCallback? onMessage,
    VoidCallback? onCall,
    VoidCallback? onMore,
  }) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // The car, large, with its description under it.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF6F6F6),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Center(child: _carVisual(vehicle, rideVehicleType)),
                if (plate.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SyrianPlateView(plate: plate, height: 44),
                ],
                if (vehicleDesc.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    vehicleDesc,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                // Driver photo, name and rating
                SizedBox(
                  width: 60,
                  height: 60,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey.shade100,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Center(child: riderDriverAvatar(driver, size: 56)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        driverName.isNotEmpty ? driverName : t.rideDriverLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: _uberBlack,
                        ),
                      ),
                      const SizedBox(height: 4),
                      _ratingPill(ratingText),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                if (onMessage != null)
                  Expanded(
                    child: _contactButton(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: t.sendMessage,
                      onTap: onMessage,
                      expanded: true,
                    ),
                  ),
                if (onCall != null) ...[
                  const SizedBox(width: 8),
                  _contactButton(
                    icon: Icons.call_rounded,
                    onTap: onCall,
                    filled: true,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );

  static Widget _ratingPill(String rating) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.grey.shade100,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: Colors.amber, size: 15),
        const SizedBox(width: 3),
        Text(
          rating,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: _uberBlack,
          ),
        ),
      ],
    ),
  );

  static Widget _contactButton({
    required IconData icon,
    String? label,
    required VoidCallback onTap,
    bool expanded = false,
    bool filled = false,
  }) => Material(
    color: filled ? _uberBlack : Colors.grey.shade100,
    borderRadius: BorderRadius.circular(10),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 48,
        padding: EdgeInsets.symmetric(
          horizontal: expanded ? 16 : 0,
          vertical: 12,
        ),
        constraints: BoxConstraints(minWidth: expanded ? 0 : 48),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: filled ? Colors.white : _uberBlack),
            if (label != null) ...[
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: _uberBlack,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  static Widget routeTimelineCard({
    required AppLocalizations t,
    required String pickup,
    required String dropoff,
    required List<String> waypointLabels,
  }) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _routeRow(
            Colors.green,
            Icons.radio_button_checked_rounded,
            t.ridePickupLabel,
            pickup,
          ),
          Container(
            margin: const EdgeInsets.only(left: 11),
            width: 2,
            height: 16,
            color: Colors.grey.shade300,
          ),
          for (var i = 0; i < waypointLabels.length; i++) ...[
            _routeRow(
              Colors.amber,
              Icons.pin_drop_rounded,
              '${t.multiStopLabel} ${i + 1}',
              waypointLabels[i],
            ),
            Container(
              margin: const EdgeInsets.only(left: 11),
              width: 2,
              height: 16,
              color: Colors.grey.shade300,
            ),
          ],
          _routeRow(
            Colors.red,
            Icons.location_on_rounded,
            t.rideDropoffLabel,
            dropoff,
          ),
        ],
      ),
    ),
  );

  static Widget _routeRow(
    Color c,
    IconData icon,
    String title,
    String sub,
  ) => Row(
    children: [
      Icon(icon, color: c, size: 22),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            Text(sub, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
          ],
        ),
      ),
    ],
  );

  static Widget chip(IconData icon, String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    ),
  );

  static Widget mapDistanceChip(String text) => Material(
    elevation: 3,
    borderRadius: BorderRadius.circular(10),
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          color: _uberBlack,
        ),
      ),
    ),
  );

  static Widget mapPickupLabel(String text) => Material(
    elevation: 4,
    borderRadius: BorderRadius.circular(20),
    color: _uberBlack,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    ),
  );

  static Widget fareRow(RideModel ride, AppLocalizations t) {
    if (ride.estimatedFare == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Text(
        CurrencyUtils.formatSyp(ride.estimatedFare),
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 18,
          color: _uberBlack,
        ),
      ),
    );
  }
}
