import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../promotions/promo_provider.dart';
import '../../promotions/promotions_screen.dart';
import '../../services/rider_service.dart';

/// Offers banner on the home screen: the live promotions from the server, one
/// card each (swipe for the next). A tap opens the offers screen, where the
/// code is applied. Once the rider has a code active, that is what it shows.
/// With no offers and no active code it takes no space.
class HomePromoBanner extends StatefulWidget {
  const HomePromoBanner({super.key});

  @override
  State<HomePromoBanner> createState() => _HomePromoBannerState();
}

class _HomePromoBannerState extends State<HomePromoBanner> {
  List<Map<String, dynamic>> _promos = [];
  final _page = PageController(viewportFraction: 1);
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await RiderService.instance.getPromotions();
      if (!mounted) return;
      setState(() {
        _promos = [
          for (final p in list)
            if (p is Map && (p['code']?.toString().isNotEmpty ?? false))
              Map<String, dynamic>.from(p),
        ];
      });
    } catch (_) {}
  }

  Future<void> _open() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PromotionsScreen()),
    );
    if (mounted) _load();
  }

  static String _percent(num? v) {
    final d = (v ?? 0).toDouble();
    return d == d.roundToDouble() ? d.round().toString() : d.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final promo = context.watch<PromoProvider>();

    if (promo.hasPromo) {
      return _card(
        context,
        dark: false,
        big: l.promoBannerOff(_percent(promo.discountPercent)),
        small: promo.description?.isNotEmpty == true
            ? promo.description!
            : l.promoBannerCode(promo.code!),
        tag: l.promoActive,
        code: promo.code,
      );
    }
    if (_promos.isEmpty) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 96,
          child: PageView.builder(
            controller: _page,
            itemCount: _promos.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) {
              final p = _promos[i];
              final desc = p['description']?.toString() ?? '';
              return _card(
                context,
                dark: true,
                big: l.promoBannerOff(
                  _percent(p['discountPercent'] as num?),
                ),
                small: desc.isNotEmpty
                    ? desc
                    : l.promoBannerCode(p['code'].toString()),
                tag: l.promoBannerCode(p['code'].toString()),
              );
            },
          ),
        ),
        if (_promos.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _promos.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _index ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _index
                        ? const Color(0xFF111111)
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _card(
    BuildContext context, {
    required bool dark,
    required String big,
    required String small,
    required String tag,
    String? code,
  }) {
    final fg = dark ? Colors.white : const Color(0xFF111111);
    final sub = dark ? Colors.white70 : Colors.black54;
    return Semantics(
      button: true,
      label: '$big. $small',
      child: GestureDetector(
        onTap: _open,
        child: Container(
          height: 96,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            gradient: dark
                ? const LinearGradient(
                    colors: [Color(0xFF111111), Color(0xFF2B2B2B)],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  )
                : null,
            color: dark ? null : const Color(0xFFDCFCE7),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: dark
                            ? Colors.white.withValues(alpha: 0.14)
                            : const Color(0xFF16A34A),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                          color: dark ? Colors.white : Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      small,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: sub,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                big,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
