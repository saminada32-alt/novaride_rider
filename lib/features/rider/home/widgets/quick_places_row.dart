import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/providers/auth_provider.dart';

enum QuickPlaceKind { home, work }

/// A saved home or work address together with its coordinates, so tapping the
/// shortcut does not have to look the address up again.
class QuickPlace {
  final String address;
  final double? lat;
  final double? lng;
  const QuickPlace(this.address, {this.lat, this.lng});
}

/// The coordinates of the home/work address, remembered on this phone. The
/// server only keeps the address text; they are used only while the address
/// has not changed since.
class QuickPlaceStore {
  QuickPlaceStore._();

  static String _key(QuickPlaceKind k) => 'quick_place_${k.name}';

  static Future<void> save(QuickPlaceKind k, QuickPlace p) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key(k),
      jsonEncode({'address': p.address, 'lat': p.lat, 'lng': p.lng}),
    );
  }

  /// The place for [k], with coordinates only if they belong to [address].
  static Future<QuickPlace> resolve(QuickPlaceKind k, String address) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(k));
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        if (m['address'] == address && m['lat'] != null && m['lng'] != null) {
          return QuickPlace(
            address,
            lat: (m['lat'] as num).toDouble(),
            lng: (m['lng'] as num).toDouble(),
          );
        }
      } catch (_) {}
    }
    return QuickPlace(address);
  }
}

/// Two shortcuts under the search bar: home and work. A tap goes there; when
/// the address is not set yet it asks for it first. The pencil changes it.
class QuickPlacesRow extends StatelessWidget {
  final void Function(QuickPlaceKind kind, String? address) onTap;
  final void Function(QuickPlaceKind kind) onEdit;

  const QuickPlacesRow({super.key, required this.onTap, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final user = context.watch<AuthProvider>().passenger;
    final home = user?.homeAddress?.trim();
    final work = user?.workAddress?.trim();

    return Row(
      children: [
        Expanded(
          child: _QuickChip(
            icon: Icons.home_rounded,
            title: l.home,
            address: (home?.isNotEmpty ?? false) ? home : null,
            emptyLabel: l.quickAddHome,
            onTap: () => onTap(
              QuickPlaceKind.home,
              (home?.isNotEmpty ?? false) ? home : null,
            ),
            onEdit: () => onEdit(QuickPlaceKind.home),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickChip(
            icon: Icons.work_rounded,
            title: l.work,
            address: (work?.isNotEmpty ?? false) ? work : null,
            emptyLabel: l.quickAddWork,
            onTap: () => onTap(
              QuickPlaceKind.work,
              (work?.isNotEmpty ?? false) ? work : null,
            ),
            onEdit: () => onEdit(QuickPlaceKind.work),
          ),
        ),
      ],
    );
  }
}

class _QuickChip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? address;
  final String emptyLabel;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  const _QuickChip({
    required this.icon,
    required this.title,
    required this.address,
    required this.emptyLabel,
    required this.onTap,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isSet = address != null;
    return Semantics(
      button: true,
      label: isSet ? '$title, $address' : emptyLabel,
      child: Material(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          onLongPress: isSet ? onEdit : null,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isSet ? const Color(0xFF111111) : Colors.white,
                    shape: BoxShape.circle,
                    border: isSet
                        ? null
                        : Border.all(color: Colors.grey.shade300),
                  ),
                  child: Icon(
                    isSet ? icon : Icons.add_rounded,
                    size: 20,
                    color: isSet ? Colors.white : Colors.grey.shade700,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isSet ? title : emptyLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111111),
                        ),
                      ),
                      if (isSet)
                        Text(
                          address!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                    ],
                  ),
                ),
                if (isSet)
                  InkWell(
                    onTap: onEdit,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        Icons.edit_outlined,
                        size: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
