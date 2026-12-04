import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novaride_rider/core/utils/api_error_messages.dart';
import 'package:novaride_rider/l10n/app_localizations.dart';

void main() {
  Future<AppLocalizations> load(String code) => AppLocalizations.delegate.load(Locale(code));

  test('shows known server errors in Arabic to Arabic users', () async {
    final t = await load('ar');
    expect(localizeApiError('Exception: Promo code has expired', t), 'انتهت صلاحية كود الخصم');
    expect(localizeApiError('Ride is no longer available', t), 'لم تعد هذه الرحلة متاحة');
    expect(localizeApiError('SocketException: Failed host lookup', t), 'تعذّر الاتصال، تحقق من الإنترنت');
    expect(localizeApiError('Request failed (502)', t), 'تعذّر تنفيذ الطلب، حاول مرة أخرى');
  });

  test('leaves unknown messages alone and never blanks the text', () async {
    final t = await load('ar');
    expect(localizeApiError('Something brand new', t), 'Something brand new');
    expect(localizeApiError('Exception:   ', t), t.actionFailed);
  });

  test('English users keep the server message', () async {
    final t = await load('en');
    expect(localizeApiError('Promo code has expired', t), 'Promo code has expired');
  });
}
