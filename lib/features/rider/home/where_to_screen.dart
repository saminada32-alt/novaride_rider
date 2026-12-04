import '../../../core/services/places_api_service.dart';
import '../../../core/services/reverse_geocoder_service.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/default_location.dart';
import '../../../core/widgets/a11y.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/services/saved_places_service.dart';

class PlaceResult {
  final String address;
  final double lat;
  final double lng;
  PlaceResult({required this.address, required this.lat, required this.lng});
}

class WhereToScreen extends StatefulWidget {
  final LatLng? pickupLocation;
  final String? title;

  const WhereToScreen({
    super.key,
    this.pickupLocation,
    this.title,
  });

  @override
  State<WhereToScreen> createState() => _WhereToScreenState();
}

class _WhereToScreenState extends State<WhereToScreen> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  List<PlacePrediction> _preds = [];
  List<SavedPlace> _savedPlaces = [];
  bool _busy = false;
  Timer? _timer;

  List<Map<String, dynamic>> _buildSuggestions(AppLocalizations l) {
    final user = context.read<AuthProvider>().passenger;
    final items = <Map<String, dynamic>>[];

    if (user?.homeAddress?.trim().isNotEmpty == true) {
      items.add({
        'icon': Icons.home_rounded,
        'title': l.home,
        'address': user!.homeAddress!.trim(),
      });
    }
    if (user?.workAddress?.trim().isNotEmpty == true) {
      items.add({
        'icon': Icons.work_rounded,
        'title': l.work,
        'address': user!.workAddress!.trim(),
      });
    }

    for (final p in _savedPlaces) {
      items.add({
        'icon': Icons.bookmark_rounded,
        'title': p.label,
        'address': p.address,
        'lat': p.lat,
        'lng': p.lng,
      });
    }

    return items;
  }

  @override
  void initState() {
    super.initState();
    SavedPlacesService.instance.fetchAll().then((list) {
      if (mounted) setState(() => _savedPlaces = list);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _popResult(PlaceResult result) {
    Navigator.of(context, rootNavigator: true).pop(result);
  }

  void _onChanged(String q) {
    _timer?.cancel();
    if (q.length < 2) {
      setState(() => _preds = []);
      return;
    }
    _timer = Timer(const Duration(milliseconds: 400), () => _search(q));
  }

  Future<void> _search(String q) async {
    setState(() => _busy = true);
    final anchor = widget.pickupLocation ?? AppDefaultLocation.damascus;
    final lang = Localizations.localeOf(context).languageCode;
    final preds = await PlacesApiService.instance.autocomplete(
      q,
      lat: anchor.latitude,
      lng: anchor.longitude,
      radiusMeters: 100000,
      lang: lang,
    );
    if (!mounted) return;
    // On a slow network an old answer can arrive after a newer keystroke.
    final stale = _ctrl.text.trim() != q.trim();
    setState(() {
      if (!stale && preds != null) _preds = preds;
      if (!stale) _busy = false;
    });
  }

  Future<void> _selectPrediction(PlacePrediction p) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _preds = [];
      _busy = true;
    });

    final lang = Localizations.localeOf(context).languageCode;
    final place = await PlacesApiService.instance.details(p.placeId, lang: lang);
    if (!mounted) return;
    setState(() => _busy = false);
    if (place != null) {
      _popResult(PlaceResult(address: place.address, lat: place.lat, lng: place.lng));
    }
  }

  Future<void> _selectSuggestion(Map<String, dynamic> s) async {
    final lat = s['lat'] as double?;
    final lng = s['lng'] as double?;
    final address = (s['address'] as String?) ?? (s['title'] as String);

    if (lat != null && lng != null) {
      _popResult(PlaceResult(address: address, lat: lat, lng: lng));
      return;
    }

    setState(() => _busy = true);
    final lang = Localizations.localeOf(context).languageCode;
    final place = await PlacesApiService.instance.geocode(address, lang: lang);
    if (!mounted) return;
    setState(() => _busy = false);
    if (place != null) {
      _popResult(PlaceResult(address: place.address.isNotEmpty ? place.address : address, lat: place.lat, lng: place.lng));
    }
  }

  Future<void> _useCurrentLocation(AppLocalizations l) async {
    final pos = widget.pickupLocation ?? AppDefaultLocation.damascus;
    final code = Localizations.localeOf(context).languageCode;
    final placeholder = AppDefaultLocation.pinToDamascus
        ? AppDefaultLocation.pickupLabel(code)
        : l.currentLocation;

    // Name the spot if that takes a moment; otherwise go on with the
    // placeholder rather than making the rider wait on a slow network.
    final name = await ReverseGeocoderService.instance
        .addressFor(pos.latitude, pos.longitude, lang: code == 'en' ? 'en' : 'ar')
        .timeout(const Duration(milliseconds: 2500), onTimeout: () => null)
        .catchError((_) => null);
    if (!mounted) return;

    _popResult(
      PlaceResult(address: name ?? placeholder, lat: pos.latitude, lng: pos.longitude),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final suggestions = _buildSuggestions(l);

    return A11yScreen(
      label: l.whereTo,
      child: Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: Semantics(header: true, child: Text(
          widget.title ?? l.whereTo,
          style: const TextStyle(fontWeight: FontWeight.bold),
        )),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.green,
                          ),
                        )
                      : const Icon(Icons.search, color: Colors.grey),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      focusNode: _focus,
                      onChanged: _onChanged,
                      decoration: InputDecoration(
                        hintText: l.searchDestinationforscudule,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  if (_ctrl.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        size: 18,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        _ctrl.clear();
                        setState(() => _preds = []);
                      },
                    ),
                ],
              ),
            ),
          ),
          if (_preds.isNotEmpty)
            Expanded(
              child: ListView.separated(
                itemCount: _preds.length,
                separatorBuilder: (_, __) =>
                    Divider(height: 1, color: Colors.grey.shade100),
                itemBuilder: (_, i) {
                  final p = _preds[i];
                  return ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.location_on_outlined,
                        color: Colors.black54,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      p.main,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      p.secondary,
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => _selectPrediction(p),
                  );
                },
              ),
            )
          else
            Expanded(
              child: ListView(
                children: [
                  ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.green,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      l.currentLocation,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      widget.title == l.from
                          ? l.shareLocationDesc
                          : '${l.currentLocation} — ${l.shareLocationDesc}',
                    ),
                    onTap: () => _useCurrentLocation(l),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                    child: Text(
                      l.suggestions,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  ...suggestions.map(
                    (s) => ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          s['icon'] as IconData,
                          color: Colors.black87,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        s['title'] as String,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        s['address'] as String,
                        style: TextStyle(color: Colors.grey[500], fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => _selectSuggestion(s),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
    );
  }
}
