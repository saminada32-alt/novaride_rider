import '../../../core/widgets/skeleton.dart';
import '../../../core/services/reverse_geocoder_service.dart';
import 'package:novaride_rider/core/utils/api_error_messages.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/default_location.dart';
import '../../../core/utils/phone_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/utils/currency_utils.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/ride_model.dart';
import '../services/rider_service.dart';
import '../../../core/services/market_service.dart';
import '../promotions/promo_provider.dart';
import '../widgets/surge_badge.dart';
import '../../../core/services/ride_booking_offline.dart';
import '../../../core/widgets/a11y.dart';
import '../../../core/widgets/overlay_notice.dart';
import 'where_to_screen.dart';
import 'rider_vehicle_options.dart';
import 'rider_catalog_service.dart';
import 'widgets/rider_vehicle_list.dart';
import 'widgets/vehicle_illustration.dart';

class PresetDestination {
  final String title;
  final String address;
  final double? lat;
  final double? lng;
  const PresetDestination(this.title, this.address, {this.lat, this.lng});
}

class RiderRequestSheet extends StatefulWidget {
  final LatLng? currentLocation;
  final String selectedVehicle;
  final void Function(String) onVehicleChanged;
  final void Function(RideModel) onRideCreated;
  final ScrollController? scrollController;

  /// Lets the sheet open wider for the car and confirmation steps.
  final DraggableScrollableController? sheetController;

  /// A destination to go to straight away (the home / work shortcuts).
  final PresetDestination? presetDestination;

  const RiderRequestSheet({
    super.key,
    required this.currentLocation,
    required this.selectedVehicle,
    required this.onVehicleChanged,
    required this.onRideCreated,
    this.scrollController,
    this.sheetController,
    this.presetDestination,
  });

  @override
  State<RiderRequestSheet> createState() => _RiderRequestSheetState();
}

class _RiderRequestSheetState extends State<RiderRequestSheet> {
  LatLng? _pickupLatLng;
  String? _pickupAddress;
  // Unpaid cancellation fees, added to the fare of this ride.
  double _debt = 0;
  // The sheet is a modal route, so it is not rebuilt when the home screen
  // changes its vehicle; it has to keep the choice itself.
  late String _vehicle = widget.selectedVehicle;
  int _estimateRequest = 0;

  Future<void> _loadDebt() async {
    try {
      final balance = await RiderService.instance.getWalletBalance();
      if (mounted && balance < 0) setState(() => _debt = -balance);
    } catch (_) {
      // Informational only: the server applies the debt either way.
    }
  }

  @override
  void initState() {
    super.initState();
    _loadDebt();
    _pickupLatLng =
        widget.currentLocation ??
        (AppDefaultLocation.pinToDamascus ? AppDefaultLocation.damascus : null);
    final preset = widget.presetDestination;
    if (preset != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (preset.lat != null && preset.lng != null) {
          _applyDestination(preset.address, preset.lat!, preset.lng!);
        } else {
          _tapSavedPlace(preset.title, preset.address);
        }
      });
    }
  }

  Future<String?>? _pickupLookup;
  bool _pickupLookupStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Needs the app's language (not the phone's), which is only readable here.
    if (!_pickupLookupStarted) {
      _pickupLookupStarted = true;
      _lookupPickupAddress();
    }
  }

  /// Name the pickup point (street/neighbourhood) in the background. The sheet
  /// is usable straight away; on a slow network the name just appears later.
  void _lookupPickupAddress() {
    final p = _pickupLatLng;
    if (p == null || _pickupAddress?.trim().isNotEmpty == true) return;
    final lang = Localizations.localeOf(context).languageCode;
    final lookup = ReverseGeocoderService.instance.addressFor(
      p.latitude,
      p.longitude,
      lang: lang == 'en' ? 'en' : 'ar',
    );
    _pickupLookup = lookup;
    lookup.then((address) {
      if (!mounted || address == null || _pickupLatLng != p) return;
      if (_pickupAddress?.trim().isNotEmpty == true)
        return; // rider chose one meanwhile
      setState(() => _pickupAddress = address);
    });
  }

  LatLng? get _pickup => _pickupLatLng;

  bool _loading = false;
  bool _confirming = false;
  // Step 2 (choose the car) -> step 3 (confirm).
  bool _vehiclePicked = false;
  String? _destination;
  double? _destLat;
  double? _destLng;
  double? _fare;
  // Fare + trip time of every ride option for the current route.
  Map<String, Map<String, dynamic>> _estimates = {};
  double? _distKm;
  double _surgeMultiplier = 1.0;
  String? _surgeLabel;
  String? _surgeLevel;
  double? _originalFare;
  double? _discountAmount;
  String? _promoCode;
  String _paymentMethod = 'cash';
  bool _accessibilityRequired = false;
  final List<Map<String, dynamic>> _stops = [];
  bool _splitFareEnabled = false;
  final _splitPhoneCtrl = TextEditingController();
  int _splitPercent = 50;

  void _showLocationRequired() {
    final local = AppLocalizations.of(context)!;
    showOverlayNotice(context, local.enableLocationPermission, Colors.orange);
  }

  Future<void> _openSearch({bool pickup = false}) async {
    if (_pickup == null && !pickup) {
      _showLocationRequired();
      return;
    }

    final local = AppLocalizations.of(context)!;
    final result = await Navigator.push<PlaceResult>(
      context,
      MaterialPageRoute(
        builder: (_) => WhereToScreen(
          pickupLocation: _pickup ?? widget.currentLocation,
          title: pickup ? local.from : local.whereTo,
        ),
      ),
    );

    if (result == null || !mounted) return;

    if (pickup) {
      setState(() {
        _pickupLatLng = LatLng(result.lat, result.lng);
        _pickupAddress = result.address;
      });
      if (_destLat != null && _destLng != null) {
        setState(() => _loading = true);
        await _fetchFareEstimate(_destLat!, _destLng!);
        if (mounted) setState(() => _loading = false);
      }
      return;
    }

    _applyDestination(result.address, result.lat, result.lng);
  }

  @override
  void dispose() {
    _splitPhoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _addStop() async {
    if (_pickup == null) return;
    final result = await Navigator.push<PlaceResult>(
      context,
      MaterialPageRoute(builder: (_) => WhereToScreen(pickupLocation: _pickup)),
    );
    if (result == null || !mounted) return;
    setState(() {
      _stops.add({
        'lat': result.lat,
        'lng': result.lng,
        'address': result.address,
      });
    });
    if (_destLat != null && _destLng != null) {
      setState(() => _loading = true);
      await _fetchFareEstimate(_destLat!, _destLng!);
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _fetchFareEstimate(double lat, double lng) async {
    final pickup = _pickup!;
    // A slow earlier answer must not overwrite the price of a newer choice.
    final request = ++_estimateRequest;
    try {
      final data = await RiderService.instance.estimateFare(
        pickupLat: pickup.latitude,
        pickupLng: pickup.longitude,
        dropoffLat: lat,
        dropoffLng: lng,
        vehicleType: _accessibilityRequired
            ? 'wheelchair_accessible'
            : _vehicle,
        promoCode: context.read<PromoProvider>().code,
        stops: _stops.isEmpty ? null : _stops,
      );
      if (!mounted || request != _estimateRequest) return;

      final selected = data['selected'] as Map<String, dynamic>? ?? {};
      final surge = data['surge'] as Map<String, dynamic>?;
      final promo = data['promo'] as Map<String, dynamic>?;

      setState(() {
        _distKm = (data['distanceKm'] as num?)?.toDouble();
        _fare = (selected['fare'] as num?)?.toDouble();
        _estimates = {
          for (final e in (data['estimates'] as List? ?? const []))
            if (e is Map && e['vehicleType'] != null)
              // The pricing table calls motorcycles "motor".
              (e['vehicleType'] == 'motor'
                  ? 'motorcycle'
                  : e['vehicleType'].toString()): Map<String, dynamic>.from(
                e,
              ),
        };
        // The airport car exists only for airport trips. If the rider had it
        // picked and then changed the destination, fall back to a plain car
        // (the server priced `selected` as something else in that case).
        if (_estimates.isNotEmpty && !_estimates.containsKey(_vehicle)) {
          final fallback = _estimates.containsKey('car')
              ? 'car'
              : _estimates.keys.first;
          _vehicle = fallback;
          _fare = (_estimates[fallback]?['fare'] as num?)?.toDouble() ?? _fare;
        }
        _originalFare =
            (selected['originalFare'] as num?)?.toDouble() ??
            (promo?['originalFare'] as num?)?.toDouble();
        _discountAmount =
            (selected['discountAmount'] as num?)?.toDouble() ??
            (promo?['discountAmount'] as num?)?.toDouble();
        _promoCode = promo?['code']?.toString();
        _surgeMultiplier = (surge?['multiplier'] as num?)?.toDouble() ?? 1.0;
        _surgeLabel = surge?['zone']?['labelAr']?.toString();
        _surgeLevel = surge?['level']?.toString();
      });

      final promoError = data['promoError']?.toString();
      if (promoError != null && promoError.isNotEmpty) {
        showOverlayNotice(context, promoError, Colors.orange);
      }
    } catch (e) {
      if (!mounted || request != _estimateRequest) return;
      setState(() => _fare = null);
      final l = AppLocalizations.of(context)!;
      showOverlayNotice(
        context,
        // "Try again" is useless advice for a stop outside the service area.
        e.toString().contains('Outside the service area')
            ? localizeApiError(e.toString(), l)
            : l.fareEstimateFailed,
        Colors.red,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyDestination(String address, double lat, double lng) {
    if (_pickup == null) {
      _showLocationRequired();
      return;
    }

    setState(() {
      _destination = address;
      _destLat = lat;
      _destLng = lng;
      _confirming = true;
      _vehiclePicked = false;
      _loading = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _resizeSheet());

    _fetchFareEstimate(lat, lng).catchError((_) {
      if (!mounted) return;
      setState(() => _loading = false);
      final t = AppLocalizations.of(context)!;
      showOverlayNotice(context, t.fareEstimateFailed, Colors.red);
    });
  }

  Future<void> _tapSavedPlace(String title, String address) async {
    if (_pickup == null) {
      _showLocationRequired();
      return;
    }
    setState(() => _loading = true);
    try {
      final locs = await locationFromAddress(address);
      if (!mounted) return;
      if (locs.isEmpty) {
        setState(() => _loading = false);
        final t = AppLocalizations.of(context)!;
        showOverlayNotice(context, t.locationPickFor(title), Colors.black87);
        return;
      }
      _applyDestination(address, locs.first.latitude, locs.first.longitude);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      final t = AppLocalizations.of(context)!;
      showOverlayNotice(context, t.locationPickFailed, Colors.red);
    }
  }

  void _onVehicleTap(String type) {
    setState(() => _vehicle = type);
    widget.onVehicleChanged(type);
    if (_confirming && _destLat != null && _destLng != null) {
      setState(() => _loading = true);
      _fetchFareEstimate(_destLat!, _destLng!).catchError((_) {
        if (mounted) setState(() => _loading = false);
      });
    }
  }

  String _pickupLabel(BuildContext context) {
    if (_pickupAddress?.trim().isNotEmpty == true) {
      return _pickupAddress!.trim();
    }
    if (AppDefaultLocation.pinToDamascus) {
      final code = Localizations.localeOf(context).languageCode;
      return AppDefaultLocation.pickupLabel(code);
    }
    return AppLocalizations.of(context)!.currentLocation;
  }

  Future<void> _confirmRide() async {
    final pickup = _pickup;
    if (pickup == null || _destLat == null) return;

    // Never book at a price the rider has not seen: fetch it and let them
    // confirm again. If it still cannot be fetched (offline), carry on so the
    // request can be queued.
    if (_fare == null) {
      setState(() => _loading = true);
      await _fetchFareEstimate(_destLat!, _destLng!);
      if (!mounted || _fare != null) return;
    }
    if (_fare != null && _fare! <= 0) {
      showOverlayNotice(
        context,
        AppLocalizations.of(context)!.sameSpotNotice,
        Colors.red,
      );
      return;
    }

    if (_splitFareEnabled &&
        normalizePhoneForTel(_splitPhoneCtrl.text.trim()) == null) {
      showOverlayNotice(
        context,
        AppLocalizations.of(context)!.splitFarePhoneInvalid,
        Colors.red,
      );
      return;
    }

    if (_surgeMultiplier >= 1.2) {
      final ok = await SurgeBadge.confirmIfHigh(
        context,
        multiplier: _surgeMultiplier,
        level: _surgeLevel,
        zoneLabel: _surgeLabel,
      );
      if (!ok || !mounted) return;
    }

    setState(() => _loading = true);

    final local = AppLocalizations.of(context)!;
    try {
      final promoCode = context.read<PromoProvider>().code;
      final accessible = _accessibilityRequired;
      final market = await MarketService.instance.resolve(
        pickup.latitude,
        pickup.longitude,
      );
      // Give a name lookup that is almost done a moment to finish, so the driver
      // gets a street, not "current location" — but never hold the request up.
      if (_pickupAddress?.trim().isNotEmpty != true && _pickupLookup != null) {
        await _pickupLookup!
            .timeout(const Duration(milliseconds: 1500), onTimeout: () => null)
            .catchError((_) => null);
      }
      final paymentMethod = _splitFareEnabled ? 'sham_cash' : _paymentMethod;
      final payload = RiderService.instance.buildRidePayload(
        pickupLat: pickup.latitude,
        pickupLng: pickup.longitude,
        dropoffLat: _destLat!,
        dropoffLng: _destLng!,
        pickupAddress: _pickupLabel(context),
        dropoffAddress: _destination,
        vehicleType: _vehicle,
        promoCode: promoCode,
        paymentMethod: paymentMethod,
        accessibilityRequired: accessible,
        stops: _stops.isEmpty ? null : _stops,
        splitFarePhone: _splitFareEnabled ? _splitPhoneCtrl.text.trim() : null,
        splitFarePercent: _splitFareEnabled ? _splitPercent : null,
        marketCode: market.code,
        quotedFare: _originalFare ?? _fare,
      );
      final result = await RideBookingOffline.submit(payload);
      if (!mounted) return;
      if (result.queued) {
        Navigator.pop(context);
        announceForAccessibility(context, local.offlineRideQueued);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(local.offlineRideQueued)));
        return;
      }
      if (promoCode != null) {
        await context.read<PromoProvider>().clear();
      }
      Navigator.pop(context);
      if (_splitFareEnabled) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(local.splitFareInviteSent)));
      }
      widget.onRideCreated(result.ride!);
    } catch (e) {
      if (!mounted) return;
      final priceChanged = e.toString().contains('The price changed');
      // Show the new fare so the rider confirms what they will actually pay.
      if (priceChanged && _destLat != null && _destLng != null) {
        await _fetchFareEstimate(_destLat!, _destLng!);
        if (!mounted) return;
      }
      showOverlayNotice(
        context,
        localizeApiError(e.toString(), AppLocalizations.of(context)!),
        priceChanged ? Colors.orange.shade900 : Colors.red,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onVehicleStep = _confirming && !_vehiclePicked;
    final pinned = onVehicleStep && widget.scrollController != null;
    final body = !_confirming
        ? _buildSearch()
        : (_vehiclePicked
              ? _buildConfirm()
              : _buildVehiclePage(pinned: pinned));
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: widget.scrollController != null
          ? Stack(
              children: [
                ListView(
                  controller: widget.scrollController,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    bottomInset + (pinned ? 92 : 16),
                  ),
                  children: [body],
                ),
                if (pinned)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        10,
                        16,
                        bottomInset + 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 12,
                            offset: const Offset(0, -3),
                          ),
                        ],
                      ),
                      child: _vehicleContinueButton(),
                    ),
                  ),
              ],
            )
          : Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, bottomInset + 16),
              child: body,
            ),
    );
  }

  Widget _buildSearch() {
    final local = AppLocalizations.of(context)!;
    final user = context.watch<AuthProvider>().passenger;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _handle(),
        const SizedBox(height: 12),
        _routeEditor(local),
        const SizedBox(height: 14),
        const SizedBox(height: 16),
        Text(
          local.suggestions,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 6),
        if (user?.homeAddress?.isNotEmpty == true)
          _suggTile(
            Icons.home_rounded,
            local.home,
            user!.homeAddress!,
            onTap: () => _tapSavedPlace(local.home, user.homeAddress!),
          ),
        if (user?.workAddress?.isNotEmpty == true)
          _suggTile(
            Icons.work_rounded,
            local.work,
            user!.workAddress!,
            onTap: () => _tapSavedPlace(local.work, user.workAddress!),
          ),
      ],
    );
  }

  Widget _routeEditor(AppLocalizations local) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: () => _openSearch(pickup: true),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.radio_button_checked,
                      color: Colors.green,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _pickupLabel(context),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.grey.shade400,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 7, top: 4, bottom: 4),
            child: Row(
              children: [
                Container(width: 2, height: 20, color: Colors.grey.shade300),
              ],
            ),
          ),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: () => _openSearch(),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      color: Colors.red.shade400,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        local.whereTo,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.grey.shade400,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  // شاشة التأكيد
  // ════════════════════════════════════════════════════════
  // ─── Step 2: choose the car ─────────────────────────────────────────────
  Widget _buildVehiclePage({required bool pinned}) {
    final l = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _handle(),
        const SizedBox(height: 14),
        _stepHeader(l.chooseYourRide, () => _go(confirming: false)),
        const SizedBox(height: 14),
        _routeSummary(compact: true),
        const SizedBox(height: 14),
        if (_estimates.isEmpty)
          const SkeletonStack(count: 4, rowHeight: 88, padding: EdgeInsets.symmetric(vertical: 4))
        else
          RiderVehicleList(
            vehicles: [
              for (final v in RiderCatalogService.instance.vehicles)
                if (_estimates.containsKey(v.id)) v,
            ],
            selectedVehicle: _vehicle,
            estimates: _estimates,
            onChanged: _onVehicleTap,
          ),
        if (!pinned) ...[const SizedBox(height: 8), _vehicleContinueButton()],
      ],
    );
  }

  Widget _vehicleContinueButton() {
    final l = AppLocalizations.of(context)!;
    final sameSpot = !_loading && _fare != null && _fare! <= 0;
    final ready = !_loading &&
        _fare != null &&
        _fare! > 0 &&
        _estimates.containsKey(_vehicle);
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: ready ? () => _go(vehiclePicked: true) : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          disabledBackgroundColor: Colors.grey.shade300,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: Text(
          ready
              ? '${l.continueLabel} · ${_vehicleName()} · ${CurrencyUtils.formatSyp(_fare)}'
              : sameSpot
                  ? l.sameSpotNotice
                  : l.continueLabel,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  /// Moves between the three steps and starts each one at its top.
  void _go({bool? confirming, bool? vehiclePicked}) {
    setState(() {
      if (confirming != null) _confirming = confirming;
      if (vehiclePicked != null) _vehiclePicked = vehiclePicked;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = widget.scrollController;
      if (c != null && c.hasClients) c.jumpTo(0);
      _resizeSheet();
    });
  }

  /// Search stays compact; choosing a car and confirming use most of the screen.
  void _resizeSheet() {
    final sc = widget.sheetController;
    if (sc == null || !sc.isAttached) return;
    sc.animateTo(
      _confirming ? 0.88 : 0.34,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  String _vehicleName() {
    final l = AppLocalizations.of(context)!;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    for (final v in RiderCatalogService.instance.vehicles) {
      if (v.id == _vehicle) {
        return v.displayLabel(
          isAr,
          car: l.car,
          van: l.van,
          taxi: l.taxi,
          accessible: l.accessibleRide,
          moto: l.vehicleMoto,
        );
      }
    }
    return vehicleLabel(
      _vehicle,
      car: l.car,
      van: l.van,
      taxi: l.taxi,
      accessible: l.accessibleRide,
      moto: l.vehicleMoto,
    );
  }

  Widget _stepHeader(String title, VoidCallback onBack) => Row(
    children: [
      GestureDetector(
        onTap: onBack,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Directionality.of(context) == TextDirection.rtl
                ? Icons.arrow_forward_rounded
                : Icons.arrow_back_rounded,
            size: 18,
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
      ),
    ],
  );

  /// Pickup → destination with a connecting line.
  Widget _routeSummary({bool compact = false}) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 14,
        vertical: compact ? 10 : 14,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          _locationRow(
            Icons.radio_button_checked,
            Colors.green,
            _pickupLabel(context),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 7),
              child: Container(
                width: 2,
                height: compact ? 10 : 16,
                color: Colors.grey.shade300,
              ),
            ),
          ),
          _locationRow(
            Icons.location_on_rounded,
            Colors.red,
            _destination ?? '',
          ),
        ],
      ),
    );
  }

  Widget _section(String title, Widget child) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.grey.shade50,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.grey.shade200),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: Colors.grey[800],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );

  Widget _stat(IconData icon, String label, String value) => Expanded(
    child: Column(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
        ),
      ],
    ),
  );

  // ─── Step 3: confirm ────────────────────────────────────────────────────
  Widget _buildConfirm() {
    final l = AppLocalizations.of(context)!;
    final eta = (_estimates[_vehicle]?['etaMinutes'] as num?)?.round();
    final hasDiscount =
        _originalFare != null &&
        _discountAmount != null &&
        _discountAmount! > 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _handle(),
        const SizedBox(height: 14),
        _stepHeader(l.confirmRide, () => _go(vehiclePicked: false)),
        const SizedBox(height: 14),

        // Trip card: the chosen car, the route and the price in one place.
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.06),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  children: [
                    VehicleIllustration(vehicleId: _vehicle, width: 112),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _vehicleName(),
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.person_outline_rounded,
                                size: 16,
                                color: Colors.grey.shade700,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${RiderVehicleList.seatsFor(_vehicle)}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            RiderVehicleList.descriptionFor(_vehicle, l),
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: Colors.grey.shade200),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: _routeSummary(compact: true),
              ),
              Divider(height: 1, color: Colors.grey.shade200),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    _stat(
                      Icons.straighten_rounded,
                      l.tripDistanceLabel,
                      _distKm != null
                          ? l.distanceKmUnit(_distKm!.toStringAsFixed(1))
                          : '--',
                    ),
                    _stat(
                      Icons.schedule_rounded,
                      l.tripDurationLabel,
                      eta != null ? l.tripMinutes(eta) : '--',
                    ),
                  ],
                ),
              ),
              // Price strip
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                decoration: const BoxDecoration(
                  color: Color(0xFF111111),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.estimatedPrice,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),
                          if (_promoCode != null && (_discountAmount ?? 0) > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                l.discountPromo(
                                  _promoCode!,
                                  CurrencyUtils.formatSyp(_discountAmount),
                                ),
                                style: const TextStyle(
                                  color: Color(0xFF4ade80),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          if (_surgeMultiplier > 1.01)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: SurgeBadge(
                                multiplier: _surgeMultiplier,
                                level: _surgeLevel,
                                zoneLabel: _surgeLabel,
                                dark: true,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (hasDiscount)
                          Text(
                            CurrencyUtils.formatSyp(_originalFare),
                            style: const TextStyle(
                              color: Colors.white38,
                              fontSize: 14,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        Text(
                          CurrencyUtils.formatSyp(_fare),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        if (_debt > 0) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: Colors.orange.shade800,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.debtAddedToFareNote(CurrencyUtils.formatSyp(_debt)),
                    style: TextStyle(
                      color: Colors.orange.shade900,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        _section(
          l.paymentMethodLabel,
          Row(
            children: [
              Expanded(
                child: _payOption(
                  Icons.money_rounded,
                  l.cashPayment,
                  'cash',
                  Colors.green,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _payOption(
                  Icons.phone_android_rounded,
                  l.shamCashPayment,
                  'sham_cash',
                  Colors.blue,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        _section(
          l.multiStopTitle,
          Column(
            children: [
              for (final e in _stops.asMap().entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.place_outlined,
                        size: 16,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          e.value['address']?.toString() ??
                              l.multiStopNumber(e.key + 1),
                          style: const TextStyle(fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        onPressed: _loading
                            ? null
                            : () {
                                setState(() => _stops.removeAt(e.key));
                                if (_destLat != null && _destLng != null) {
                                  _fetchFareEstimate(_destLat!, _destLng!);
                                }
                              },
                        icon: const Icon(Icons.close, size: 18),
                        tooltip: l.removeStop,
                      ),
                    ],
                  ),
                ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: _loading ? null : _addStop,
                  icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                  label: Text(l.addStop),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        _section(
          l.splitFareTitle,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(
                  l.splitFareHint,
                  style: const TextStyle(fontSize: 13),
                ),
                value: _splitFareEnabled,
                onChanged: _loading
                    ? null
                    : (v) => setState(() {
                        _splitFareEnabled = v;
                        if (v) _paymentMethod = 'sham_cash';
                      }),
              ),
              if (_splitFareEnabled) ...[
                Semantics(
                  label: l.splitFarePhone,
                  textField: true,
                  child: TextField(
                    controller: _splitPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: l.splitFarePhone,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(l.splitFarePercent),
                Slider(
                  value: _splitPercent.toDouble(),
                  min: 10,
                  max: 90,
                  divisions: 8,
                  label: '$_splitPercent%',
                  onChanged: _loading
                      ? null
                      : (v) => setState(() => _splitPercent = v.round()),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),

        A11yButton(
          label: l.accessibleRide,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilterChip(
              selected: _accessibilityRequired,
              avatar: Icon(
                Icons.accessible_rounded,
                size: 18,
                color: _accessibilityRequired ? null : Colors.grey.shade700,
              ),
              label: Text(l.accessibleRide),
              onSelected: (v) {
                setState(() => _accessibilityRequired = v);
                if (_destLat != null && _destLng != null) {
                  _fetchFareEstimate(_destLat!, _destLng!);
                }
              },
            ),
          ),
        ),

        const SizedBox(height: 16),

        A11yButton(
          label: l.confirmRide,
          child: SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _loading ? null : _confirmRide,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                disabledBackgroundColor: Colors.grey.shade300,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l.confirmRide,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),

        const SizedBox(height: 4),

        TextButton(
          onPressed: () => _go(confirming: false, vehiclePicked: false),
          child: Text(
            l.changeDestinationLabel,
            style: TextStyle(color: Colors.grey[500]),
          ),
        ),
      ],
    );
  }

  // ─── Helpers ──────────────────────────────────────────
  Widget _handle() => Center(
    child: Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  );

  Widget _payOption(IconData icon, String label, String value, Color color) {
    final selected = _paymentMethod == value;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(.12) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? color : Colors.grey, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected ? color : Colors.grey[700],
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _locationRow(IconData icon, Color color, String text) => Row(
    children: [
      Icon(icon, color: color, size: 16),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );

  Widget _suggTile(
    IconData icon,
    String title,
    String sub, {
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: Colors.black54),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(
                  sub,
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 12,
            color: Colors.grey[300],
          ),
        ],
      ),
    ),
  );
}
