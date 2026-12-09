import '../../l10n/app_localizations.dart';

/// Server messages shown to Arabic users in plain Arabic. Matched by "contains",
/// first hit wins, so more specific phrases come first.
const _arabicMessages = <String, String>{
  'Outstanding balance must be settled': 'عليك رصيد مستحق من رسوم إلغاء سابقة. سدّده ثم اطلب رحلتك.',
  'The price changed': 'تغيّر السعر. راجع الأجرة الجديدة ثم أكّد الطلب.',
  'Outside the service area': 'هذه الوجهة خارج منطقة الخدمة. اختر وجهة داخل سوريا.',
  'Account suspended': 'حسابك موقوف. تواصل مع الدعم.',
  'Access denied': 'ليس لديك صلاحية لهذا الإجراء',
  'Missing permission': 'ليس لديك صلاحية لهذا الإجراء',
  'Invalid Syrian mobile number': 'رقم الهاتف غير صحيح، أدخل رقماً سورياً صالحاً',
  'Invalid or expired OTP': 'رمز التحقق غير صحيح أو منتهي',
  'Could not prepare OTP': 'تعذّر إرسال الرمز، حاول مرة أخرى',
  'Phone number is required': 'أدخل رقم الهاتف',
  'Minimum fare for this promo': 'قيمة الرحلة أقل من الحد الأدنى لهذا الكود',
  'Invalid or inactive promo code': 'كود الخصم غير صالح',
  'Invalid promo code': 'كود الخصم غير صالح',
  'Promo code has expired': 'انتهت صلاحية كود الخصم',
  'Promo code usage limit reached': 'استُهلك كود الخصم بالكامل',
  'already used this promo code': 'استخدمت هذا الكود من قبل',
  'Scheduled time must be at least': 'يجب أن يكون الموعد بعد 30 دقيقة على الأقل',
  'Scheduled time cannot be more than': 'لا يمكن الجدولة لأكثر من 90 يوماً',
  'Invalid scheduled time': 'الموعد غير صالح',
  'Only scheduled rides can be rescheduled': 'يمكن تعديل موعد الرحلات المجدولة فقط',
  'Only a ride with no driver found can be retried': 'لا يمكن إعادة البحث عن سائق لهذه الرحلة',
  'This request has expired': 'انتهت مهلة هذا الطلب، اطلب رحلة جديدة',
  'No-show only when': 'يمكنك الإبلاغ عن عدم الحضور بعد وصولك لنقطة الاستلام',
  'Wait at least': 'انتظر المدة المطلوبة عند نقطة الاستلام قبل الإبلاغ',
  'Not your ride': 'هذه الرحلة ليست لك',
  'Ride already accepted by another driver': 'سبقك سائق آخر لهذه الرحلة',
  'Ride is no longer available': 'لم تعد هذه الرحلة متاحة',
  'Ride already assigned': 'لم تعد هذه الرحلة متاحة',
  'Driver is already on a trip': 'السائق في رحلة أخرى حالياً',
  'Ride cannot be cancelled at this stage': 'لا يمكن إلغاء الرحلة في هذه المرحلة',
  'Ride changed': 'تغيّرت حالة الرحلة، حاول مرة أخرى',
  'Ride not found': 'الرحلة غير موجودة',
  'SOS is only available': 'خاصية الطوارئ متاحة أثناء الرحلة فقط',
  'Can only rate completed rides': 'يمكنك التقييم بعد اكتمال الرحلة فقط',
  'already rated this ride': 'قيّمت هذه الرحلة مسبقاً',
  'rating period for this ride has ended': 'انتهت مهلة تقييم هذه الرحلة',
  'Rating must be': 'التقييم من 1 إلى 5',
  'Tip is too large': 'مبلغ الإكرامية كبير جداً',
  'Invalid tip': 'مبلغ الإكرامية غير صالح',
  'Split fare requires Sham Cash': 'تقسيم الأجرة يتطلب الدفع عبر شام كاش',
  'Split fare friend payment': 'ما زال دفع صديقك قيد الانتظار',
  'Transfer receipt image is required': 'أرفق صورة إشعار التحويل',
  'This receipt was already submitted': 'هذه الصورة سبق إرسالها لطلب آخر',
  'pending top-up requests': 'لديك طلبات شحن قيد المراجعة',
  'Invalid top-up amount': 'مبلغ الشحن غير صالح',
  'Request already processed': 'تمت معالجة هذا الطلب مسبقاً',
  'Too Many Requests': 'محاولات كثيرة، انتظر قليلاً ثم حاول مجدداً',
  'ThrottlerException': 'محاولات كثيرة، انتظر قليلاً ثم حاول مجدداً',
  'Unauthorized': 'انتهت الجلسة، سجّل الدخول مرة أخرى',
  'Internal server error': 'حدث خطأ في الخادم، حاول بعد قليل',
  'Bad Gateway': 'الخادم غير متاح مؤقتاً، حاول بعد قليل',
  'Service Unavailable': 'الخادم غير متاح مؤقتاً، حاول بعد قليل',
  'SocketException': 'تعذّر الاتصال، تحقق من الإنترنت',
  'Failed host lookup': 'تعذّر الاتصال، تحقق من الإنترنت',
  'ClientException': 'تعذّر الاتصال، تحقق من الإنترنت',
  'TimeoutException': 'الاتصال بطيء، حاول مرة أخرى',
  'Request failed (': 'تعذّر تنفيذ الطلب، حاول مرة أخرى',
  'Cannot GET': 'تعذّر تحميل البيانات، حاول مرة أخرى',
  'Cannot POST': 'تعذّر تنفيذ الطلب، حاول مرة أخرى',
  'Cannot PATCH': 'تعذّر تنفيذ الطلب، حاول مرة أخرى',
};

String? _arabicFor(String msg) {
  for (final e in _arabicMessages.entries) {
    if (msg.contains(e.key)) return e.value;
  }
  return null;
}

String localizeApiError(String raw, AppLocalizations t) {
  final msg = raw.replaceFirst(RegExp(r'^Exception:\s*'), '').trim();
  if (msg.isEmpty) return t.actionFailed;
  if (msg.contains('You already have an active ride')) return t.rideAlreadyActive;
  if (t.localeName.startsWith('ar')) return _arabicFor(msg) ?? msg;
  return msg;
}
