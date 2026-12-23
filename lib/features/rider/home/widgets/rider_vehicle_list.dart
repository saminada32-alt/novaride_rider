import 'package:flutter/material.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../l10n/app_localizations.dart';
import '../rider_vehicle_options.dart';
import 'vehicle_illustration.dart';

/// Uber-style ride picker: one row per option with an illustration, name,
/// seats, arrival time + trip duration, a short description and the price.
class RiderVehicleList extends StatelessWidget {
  final List<VehicleOption> vehicles;
  final String selectedVehicle;
  final Map<String, Map<String, dynamic>> estimates;
  final void Function(String) onChanged;

  const RiderVehicleList({
    super.key,
    required this.vehicles,
    required this.selectedVehicle,
    required this.estimates,
    required this.onChanged,
  });

  static int seatsFor(String id) {
    switch (id) {
      case 'motorcycle':
        return 1;
      case 'suv':
        return 6;
      case 'van':
        return 8;
      case 'microbus':
        return 12;
      default:
        return 4;
    }
  }

  static String descriptionFor(String id, AppLocalizations l) {
    switch (id) {
      case 'motorcycle':
        return l.vehicleMotoDesc;
      case 'van':
        return l.vehicleVanDesc;
      case 'taxi':
        return l.vehicleTaxiDesc;
      case 'suv':
        return l.vehicleSuvDesc;
      case 'vip':
        return l.vehicleVipDesc;
      case 'women':
        return l.vehicleWomenDesc;
      case 'airport':
        return l.vehicleAirportDesc;
      case 'microbus':
        return l.vehicleMicrobusDesc;
      default:
        return l.vehicleCarDesc;
    }
  }

  String _arrival(BuildContext context, int minutes) {
    final t = TimeOfDay.fromDateTime(
      DateTime.now().add(Duration(minutes: minutes)),
    );
    return MaterialLocalizations.of(context).formatTimeOfDay(t);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';

    return Column(
      children: [
        for (final v in vehicles) _row(context, l, isAr, v, estimates[v.id]),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l,
    bool isAr,
    VehicleOption v,
    Map<String, dynamic>? est,
  ) {
    final sel = v.id == selectedVehicle;
    final fare = (est?['fare'] as num?)?.toDouble();
    final eta = (est?['etaMinutes'] as num?)?.round();
    final label = v.displayLabel(
      isAr,
      car: l.car,
      van: l.van,
      taxi: l.taxi,
      accessible: l.accessibleRide,
      moto: l.vehicleMoto,
    );

    return Semantics(
      button: true,
      selected: sel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(v.id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          decoration: BoxDecoration(
            color: sel ? Colors.grey.shade100 : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: sel ? Colors.black : Colors.grey.shade200,
              width: sel ? 1.6 : 1,
            ),
          ),
          // Picture on top, every detail of the ride underneath it.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: VehicleIllustration(vehicleId: v.id, width: 170)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.person_outline_rounded,
                          size: 16,
                          color: Colors.grey.shade700,
                        ),
                        Text(
                          '${seatsFor(v.id)}',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    CurrencyUtils.formatSyp(fare),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              if (eta != null) ...[
                const SizedBox(height: 3),
                Text(
                  '${_arrival(context, eta)} · ${l.tripMinutes(eta)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
              const SizedBox(height: 3),
              Text(
                descriptionFor(v.id, l),
                style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
