// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get splashTitle => 'NovaRide';

  @override
  String get splashSubtitle => 'Welcome to NovaRide Rider App';

  @override
  String get welcomeTitle => 'Welcome to NovaRide';

  @override
  String get welcomeSubtitle => 'Your ride is just a tap away.';

  @override
  String get login_title => 'Login';

  @override
  String get phoneHint => 'Phone number';

  @override
  String get loginButton => 'Login';

  @override
  String get otpTitle => 'Verification Code';

  @override
  String get otpSubtitle => 'Enter the code sent to';

  @override
  String get otpDeliveryHint => 'The message may take 10–30 seconds to arrive. If it doesn\'t, tap resend.';

  @override
  String get otpHint => 'Enter code';

  @override
  String get confirm => 'Confirm';

  @override
  String get resend => 'Resend code';

  @override
  String resendIn(int seconds) {
    return 'Resend ($seconds)';
  }

  @override
  String get noInternetConnection => 'No internet connection';

  @override
  String get failedToSendOtp => 'Failed to send verification code';

  @override
  String get networkSlowRetry => 'Network is slow — please try again';

  @override
  String get accountNotRegistered => 'This number is not registered. Please create a new account.';

  @override
  String get accountNotRegisteredTitle => 'Not registered';

  @override
  String get invalidResponse => 'Invalid server response';

  @override
  String get failedToUpdateProfile => 'Failed to update profile';

  @override
  String get otpError => 'Please enter the complete verification code';

  @override
  String get loginSubtitle => 'Enter your phone number to continue';

  @override
  String get invalidOtp => 'Invalid verification code';

  @override
  String get registerTitle => 'Create Account';

  @override
  String get registerFullName => 'Full Name';

  @override
  String get registerEmailOptional => 'Email (Optional)';

  @override
  String get registerPhone => 'Phone Number';

  @override
  String get registerAgree => 'I agree to ';

  @override
  String get registerPolicies => 'I agree to Privacy Policy & Terms of Use';

  @override
  String get registerButton => 'Create Account';

  @override
  String get policiesTitle => 'Privacy Policy & Terms of Use';

  @override
  String get policiesFullText => 'Paste the full legal text here';

  @override
  String get fullName => 'Full name';

  @override
  String get fullNameHint => 'Enter your full name';

  @override
  String get email => 'Email';

  @override
  String get optional => 'optional';

  @override
  String get phone => 'Phone';

  @override
  String get birthDate => 'Birth date';

  @override
  String get termsAgreement => 'I agree to the Terms & Conditions';

  @override
  String get createAccount => 'Create account';

  @override
  String get introTitle => 'Welcome to NovaRide!';

  @override
  String get introSubtitle => 'We\'re excited to have you onboard. Get ready for fast, safe and comfortable rides.';

  @override
  String get startNow => 'Start Now';

  @override
  String get legalText => 'By creating an account, you agree to our Terms and Privacy Policy.';

  @override
  String get letsGo => 'Let’s go places';

  @override
  String get currentLocation => 'Current location';

  @override
  String get whereTo => 'Where to?';

  @override
  String get rideNow => 'Ride now';

  @override
  String get schedule => 'Schedule';

  @override
  String get suggestions => 'Suggestions';

  @override
  String get home => 'Home';

  @override
  String get work => 'Work';

  @override
  String get mall => 'Mall';

  @override
  String get from => 'From';

  @override
  String get later => 'Later';

  @override
  String get myAccount => 'My account';

  @override
  String get payment => 'Payment';

  @override
  String get promotions => 'Promotions';

  @override
  String get enterPromo => 'Enter promo code';

  @override
  String get subscriptions => 'Subscriptions';

  @override
  String get myRides => 'My rides';

  @override
  String get safety => 'Safety';

  @override
  String get support => 'Support';

  @override
  String get about => 'About';

  @override
  String get searchDestination => 'Where to?';

  @override
  String get car => 'Car';

  @override
  String get van => 'Van';

  @override
  String get taxi => 'Taxi';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get logout => 'Logout';

  @override
  String get expenseYourRides => 'Expense Your Rides';

  @override
  String get personalInfo => 'Personal info';

  @override
  String get familyProfile => 'Family profile';

  @override
  String get loginSecurity => 'Login & security';

  @override
  String get privacy => 'Privacy';

  @override
  String get savedPlaces => 'Saved places';

  @override
  String get addHomeAddress => 'Add home address';

  @override
  String get addWorkAddress => 'Add work address';

  @override
  String get addPlace => '+ Add a place';

  @override
  String get language => 'Language';

  @override
  String get communicationPrefs => 'Communication preferences';

  @override
  String get calendars => 'My Trips';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get paymentMethods => 'Payment Methods';

  @override
  String get creditCard => 'Credit Card';

  @override
  String get paypal => 'PayPal';

  @override
  String get wallet => 'Digital Wallet';

  @override
  String get shamCash => 'Sham Cash';

  @override
  String get shamCashAccountLabel => 'Account';

  @override
  String get shamCashScanQr => 'Scan with the Sham Cash app';

  @override
  String get shamCashAccountCode => 'Sham Cash account';

  @override
  String get shamCashReferenceLabel => 'Reference note';

  @override
  String get shamCashReferenceFieldLabel => 'Transfer reference number';

  @override
  String get shamCashReferenceHint => 'Enter the transaction number from Sham Cash';

  @override
  String get shamCashConfirmButton => 'Confirm transfer';

  @override
  String get shamCashReferenceSubmitted => 'Reference number submitted';

  @override
  String get copiedToClipboard => 'Copied';

  @override
  String get enterPromoCode => 'Enter promo code';

  @override
  String get availablePromotions => 'Available promotions';

  @override
  String get balance => 'Balance';

  @override
  String get currencySYP => 'SYP';

  @override
  String get balanceAmount => '0 SYP';

  @override
  String get whatIsBalance => 'What is balance?';

  @override
  String get balanceExplanation => 'Balance is the amount available in your account to pay for rides.';

  @override
  String get seeBalanceTransactions => 'See balance transactions';

  @override
  String get pay => 'Pay';

  @override
  String get applePay => 'Apple Pay';

  @override
  String get cash => 'Cash';

  @override
  String get addCard => 'Add debit/credit card';

  @override
  String get workProfile => 'Set up work profile';

  @override
  String get workProfileDesc => 'Set up a work profile to receive ride payments on your business account.';

  @override
  String get balanceDesc => 'Balance is an in-app virtual payment method used to pay for products.';

  @override
  String get howToTopUp => 'How do I top up my balance?';

  @override
  String get topUpExplanation => 'Unfortunately, you can’t currently top up your balance in your location if you have a zero or positive balance. We’re working on it!\n\nIf you have a negative balance, you can use debit or credit cards (MasterCard, Visa, American Express), cash, Sham Cash, PayPal, Bancontact, iDeal, Diners Club, M-Pesa, and JCB to settle your balance.\n\nYour balance can also be topped up via refunds.';

  @override
  String get howToUseBalance => 'How do I use it?';

  @override
  String get howToUseBalanceDesc => 'Your balance is automatically applied to your order. If your balance reaches zero, another payment method will be used to cover the remaining cost.';

  @override
  String get faq => 'Frequently asked questions';

  @override
  String get whyNegativeBalance => 'Why is my balance negative?';

  @override
  String get whyNegativeBalanceDesc => 'Your balance may be negative if a previous payment failed. You can settle it by placing a new order or using an available payment method.';

  @override
  String get someoneToppedUp => 'Someone already topped up my balance';

  @override
  String get someoneToppedUpDesc => 'Our support team may have issued you a refund for a previous order.';

  @override
  String get balanceExpire => 'Can my balance expire?';

  @override
  String get balanceExpireDesc => 'Balance earned as cashback may expire. Balance added in other ways does not expire.';

  @override
  String get withdrawBalance => 'Can I withdraw my balance?';

  @override
  String get withdrawBalanceDesc => 'No. Balance can be used for payments but cannot be withdrawn.';

  @override
  String get settleBalance => 'Which payment methods can I use to settle my balance?';

  @override
  String get settleBalanceDesc => 'You can use bank cards or mobile wallets. More payment methods are coming soon.';

  @override
  String get balanceCurrency => 'Why did my balance change in another country?';

  @override
  String get balanceCurrencyDesc => 'Your balance uses the currency of the country you’re currently in. Balances in other currencies will be available when you return.';

  @override
  String get onProgress => 'Work in progress';

  @override
  String get scheduledRidesTitle => 'Scheduled Rides - made for your convenience';

  @override
  String get scheduledRidesDesc => 'There\'s no need to stress whether you\'ll get a ride, plan ahead of time and enjoy the peace of mind.';

  @override
  String get past => 'Past';

  @override
  String get noPastRides => 'You don’t have any ride yet';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get noUpcomingRides => 'No upcoming rides';

  @override
  String get upcomingRidesDesc => 'Whatever is on your schedule, a Scheduled Ride can get you there on time';

  @override
  String get learnHowItWorks => 'Learn how it works';

  @override
  String get scheduleTitle1 => 'Ideal for any occasion';

  @override
  String get scheduleDesc1 => 'Dinner reservations? Doctor\'s appointment? Schedule a ride and arrive on time.';

  @override
  String get scheduleTitle2 => 'Peace of mind anywhere you go';

  @override
  String get scheduleDesc2 => 'Traveling abroad? Book rides up to 90 days in advance! Plan your trip stress-free!';

  @override
  String get scheduleTitle3 => 'Flexibility guaranteed';

  @override
  String get scheduleDesc3 => 'Cancel your ride free of charge up to 60 minutes before pickup.';

  @override
  String get scheduleTitle4 => 'Stress-free planning';

  @override
  String get scheduleDesc4 => 'No need to worry whether you\'ll find a ride in time. Just book ahead and we\'ll handle the rest.';

  @override
  String get scheduleRideButton => 'Schedule a ride';

  @override
  String get idealForOccasion => 'Ideal for any occasion';

  @override
  String get idealForOccasionDesc => 'Dinner reservations? Doctor\'s appointment?\nSchedule a ride and arrive on time.';

  @override
  String get peaceOfMind => 'Peace of mind anywhere you go';

  @override
  String get peaceOfMindDesc => 'Traveling abroad? Book rides up to 90 days in advance!';

  @override
  String get planStressFree => 'Plan your trip stress-free!';

  @override
  String get planStressFreeDesc => 'No need to worry whether you\'ll find a ride in time.\nJust book ahead and we\'ll handle the rest.';

  @override
  String get flexibilityGuaranteed => 'Flexibility guaranteed';

  @override
  String get flexibilityGuaranteedDesc => 'Cancel your ride free of charge up to 60 minutes before pickup.';

  @override
  String get scheduleRide => 'Schedule a ride';

  @override
  String get scheduleRideComingSoon => 'Scheduling rides feature coming soon!';

  @override
  String get driverVerification => 'Driver verification';

  @override
  String get driverVerificationDesc => 'All drivers are verified and identity-matched.';

  @override
  String get emergencyAssistance => 'Emergency assistance';

  @override
  String get emergencyAssistanceDesc => 'In-app emergency button for quick contact with authorities.';

  @override
  String get rideSafety => 'Ride safety';

  @override
  String get rideSafetyDesc => 'Ensuring seatbelts and safety measures during the ride.';

  @override
  String get safeBehavior => 'Safe behavior';

  @override
  String get safeBehaviorDesc => 'Guidelines for passengers and drivers on safe behavior during the ride.';

  @override
  String get contactSupport => 'Contact support';

  @override
  String get contactSupportDesc => 'Quick contact with support for any suspicious or emergency situation.';

  @override
  String get reportIssue => 'Report an issue';

  @override
  String get complaintTypeTitle => 'Problem type';

  @override
  String get complaintDescTitle => 'Description';

  @override
  String get complaintDescHint => 'Describe your issue in detail...';

  @override
  String get complaintSubmit => 'Submit complaint';

  @override
  String get complaintSuccessTitle => 'Complaint submitted';

  @override
  String get complaintSuccessBody => 'We will respond within 24 hours';

  @override
  String get complaintOk => 'OK';

  @override
  String get complaintError => 'Could not submit your request';

  @override
  String get complaintTypeDriver => 'Issue with driver';

  @override
  String get complaintTypePassenger => 'Issue with passenger';

  @override
  String get complaintTypeTechnical => 'Technical issue';

  @override
  String get complaintTypeBilling => 'Billing issue';

  @override
  String get complaintTypeSafety => 'Safety issue';

  @override
  String get whatsappUs => 'WhatsApp';

  @override
  String get whatsappUsDesc => 'Chat with us on WhatsApp';

  @override
  String get supportDesc => 'We’re here to help you anytime, anywhere.';

  @override
  String get chatWithUs => 'Chat with us';

  @override
  String get chatWithUsDesc => 'Start a live chat with our support team.';

  @override
  String get chatComingSoon => 'Chat feature coming soon!';

  @override
  String get callUs => 'Call us';

  @override
  String get callUsDesc => 'Call our support hotline.';

  @override
  String get emailUs => 'Email us';

  @override
  String get emailUsDesc => 'Send us an email and we’ll respond promptly.';

  @override
  String get faqDesc => 'Find answers to common questions.';

  @override
  String get faqComingSoon => 'FAQ page coming soon!';

  @override
  String get supportFooter => 'Your safety and satisfaction are our top priority.';

  @override
  String get faqTitle => 'How can we help you?';

  @override
  String get faqSubtitle => 'Find quick answers to the most common questions';

  @override
  String get faqPaymentQ => 'How do I pay for a ride?';

  @override
  String get faqPaymentA => 'You can pay using cash, card, or your in-app balance.';

  @override
  String get faqScheduleQ => 'How do scheduled rides work?';

  @override
  String get faqScheduleA => 'You can book a ride up to 90 days in advance and arrive on time.';

  @override
  String get faqCancelQ => 'Can I cancel a ride?';

  @override
  String get faqCancelA => 'Yes, you can cancel for free up to 60 minutes before pickup.';

  @override
  String get faqSafetyQ => 'Is my ride safe?';

  @override
  String get faqSafetyA => 'All drivers are verified and safety features are available during your ride.';

  @override
  String get faqSupportQ => 'How can I contact support?';

  @override
  String get faqSupportA => 'You can chat with us, call us, or send us an email anytime.';

  @override
  String get appName => 'NovaRide Rider App';

  @override
  String get version => 'Version';

  @override
  String get aboutDesc => 'NovaRide Rider App helps you get where you need to go safely, comfortably, and on time.';

  @override
  String get aboutFeature1Title => 'Comfortable Rides';

  @override
  String get aboutFeature1Desc => 'Enjoy smooth and reliable rides with trusted drivers.';

  @override
  String get aboutFeature2Title => 'Schedule Ahead';

  @override
  String get aboutFeature2Desc => 'Plan your trips in advance and travel stress-free.';

  @override
  String get aboutFeature3Title => 'Safety First';

  @override
  String get aboutFeature3Desc => 'Your safety is our top priority every step of the way.';

  @override
  String get aboutFooter => '© 2026 NovaRide Rider App. All rights reserved.';

  @override
  String get rideExpenses => 'Ride Expenses';

  @override
  String get thisMonth => 'This month';

  @override
  String get lastMonth => 'Last month';

  @override
  String get expenseCustomRange => 'Custom';

  @override
  String get expenseTapToChangeDates => 'Tap to change dates';

  @override
  String get expenseSelectDateRange => 'Select date range';

  @override
  String get selectMonth => 'Select month';

  @override
  String get totalRides => 'Rides';

  @override
  String get avgRide => 'Avg / ride';

  @override
  String get expenseBreakdown => 'Expense breakdown';

  @override
  String get personal => 'Personal';

  @override
  String get other => 'Other';

  @override
  String get rides => 'Rides';

  @override
  String get exportReport => 'Export CSV report';

  @override
  String get exportReportHint => 'Share a spreadsheet with all rides in this period';

  @override
  String get exportSuccess => 'Expense report ready to share';

  @override
  String get exportFailed => 'Could not export report. Try again.';

  @override
  String get exportNoRides => 'No completed rides in this period to export';

  @override
  String get exportInProgress => 'Preparing report…';

  @override
  String get expenseCsvTitle => 'NovaRide — Ride expenses';

  @override
  String get expenseCsvPeriod => 'Period';

  @override
  String get expenseCsvGenerated => 'Generated';

  @override
  String get expenseCsvTotal => 'Total';

  @override
  String get expenseCsvRideCount => 'Rides';

  @override
  String get expenseCsvColRideId => 'Ride ID';

  @override
  String get expenseCsvColDate => 'Date';

  @override
  String get expenseCsvColFrom => 'Pickup';

  @override
  String get expenseCsvColTo => 'Dropoff';

  @override
  String get expenseCsvColAmount => 'Amount (SYP)';

  @override
  String get expenseCsvColPayment => 'Payment';

  @override
  String get expenseCsvColPromo => 'Promo';

  @override
  String get expenseCsvColDiscount => 'Discount (SYP)';

  @override
  String get expenseCsvColDistance => 'Distance (km)';

  @override
  String get expenseCsvCurrency => 'SYP';

  @override
  String get promoSaved => 'Promo savings';

  @override
  String get paymentCard => 'Card';

  @override
  String get retry => 'Try again';

  @override
  String get completeProfile => 'Complete your profile';

  @override
  String get profileSetupTitle => 'Tell us about you';

  @override
  String get profileSetupDesc => 'This information helps us personalize your experience';

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get emailOptional => 'Email (optional)';

  @override
  String get continueText => 'Continue';

  @override
  String get requiredField => 'This field is required';

  @override
  String get safetyTitle => 'Your safety matters';

  @override
  String get safetyDesc => 'Add an emergency contact so we can help you quickly if something goes wrong.';

  @override
  String get emergencyContact => 'Emergency contact';

  @override
  String get contactName => 'Contact name';

  @override
  String get contactPhone => 'Phone number';

  @override
  String get save => 'Save';

  @override
  String get savedSuccessfully => 'Saved successfully';

  @override
  String get callEmergencyContact => 'Call emergency contact';

  @override
  String get shareLocation => 'Share live location';

  @override
  String get shareLocationDesc => 'Your location will be shared with your emergency contact during rides';

  @override
  String get saved => 'Saved';

  @override
  String get basicInfo => 'Basic Info';

  @override
  String get addresses => 'Addresses';

  @override
  String get gender => 'Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get homeAddress => 'Home Address';

  @override
  String get workAddress => 'Work Address';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get start => 'Start';

  @override
  String get familyProfileTitle => 'Keep your family safe and connected';

  @override
  String get familyProfileSubtitle => 'With a family profile, you can manage rides, payments, and safety for your loved ones.';

  @override
  String get familyProfilePoint1 => 'Get real-time updates to track your family\'s rides and ensure their safety.';

  @override
  String get familyProfilePoint2 => 'Manage payments for your whole family with a shared payment method.';

  @override
  String get familyProfilePoint3 => 'Monitor ride history and spending for up to 9 family members.';

  @override
  String get createFamilyProfile => 'Create Family Profile';

  @override
  String get familyProfileTerms => 'By signing up, you agree to the Terms of Use of Family Profile and acknowledge the Privacy Notice.';

  @override
  String get familyAgeTitle => 'Who is this profile for?';

  @override
  String get over18 => 'Over 18';

  @override
  String get over18Desc => 'For adults who can manage their own rides.';

  @override
  String get under18 => 'Under 18';

  @override
  String get under18Desc => 'For minors who need supervision and safety tracking.';

  @override
  String get addFamilyMembers => 'Add family members';

  @override
  String get memberName => 'Member name';

  @override
  String get memberPhone => 'Phone number';

  @override
  String get relation => 'Relation';

  @override
  String get addMember => 'Add member';

  @override
  String get son => 'Son';

  @override
  String get daughter => 'Daughter';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get familyProfileSummary => 'Family Profile Summary';

  @override
  String get age => 'Age';

  @override
  String get familyMembers => 'Family Members';

  @override
  String get familyMaxMembers => 'You can add up to 9 family members';

  @override
  String get familySaveFailed => 'Could not save family profile';

  @override
  String get mother => 'Mother';

  @override
  String get father => 'Father';

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String get familyInviteMother => 'Invite mother';

  @override
  String get familyInviteFather => 'Invite father';

  @override
  String get familyInviteParent => 'Invite co-parent';

  @override
  String get familyInviteParentDesc => 'Links their app account to your family profile — shared trip tracking and payments like Uber Family';

  @override
  String get familySendInvite => 'Send invite';

  @override
  String get familyInviteSent => 'Invite sent';

  @override
  String get familyInviteAccepted => 'You joined the family profile';

  @override
  String get familyPendingInvites => 'Pending invites';

  @override
  String get familyInviteFrom => 'Invite from';

  @override
  String get familyActiveRides => 'Family rides now';

  @override
  String get familyEmptyMembers => 'Invite parents or family by phone number';

  @override
  String get familyStatusPending => 'Pending';

  @override
  String get familyStatusLinked => 'Linked';

  @override
  String get familyStatusDeclined => 'Declined';

  @override
  String get familyStatusContact => 'Contact only';

  @override
  String get familyYouAreOwner => 'You manage this family profile';

  @override
  String get familyManagedBy => 'Family of';

  @override
  String get familyCanManage => 'Co-manage';

  @override
  String get familyCanPay => 'Can pay';

  @override
  String get familyRoleParent => 'Parent';

  @override
  String get familyRoleMember => 'Member';

  @override
  String get familyFillAll => 'Fill in all fields';

  @override
  String get familyRideActive => 'Active ride';

  @override
  String get inviteTitle => 'Invite teenagers and adults';

  @override
  String get inviteSubtitle => 'Create a family profile to help make life easier - for you and your loved ones.';

  @override
  String get featureSafetyTitle => 'Teenager account safety';

  @override
  String get featureSafetyDesc => 'Teenagers get built-in safety features and top-rated drivers.';

  @override
  String get featureTrackingTitle => 'Follow trips in real time';

  @override
  String get featureTrackingDesc => 'Track your family\'s live location.';

  @override
  String get featurePaymentTitle => 'Pay for your family';

  @override
  String get featurePaymentDesc => 'Use a shared payment method.';

  @override
  String get featureLimitsTitle => 'Set spending limits';

  @override
  String get featureLimitsDesc => 'Choose how much members can spend.';

  @override
  String get adult => 'I\'m an adult';

  @override
  String get adultDesc => 'Ages 18 and older';

  @override
  String get teen => 'I\'m a teenager';

  @override
  String get teenDesc => 'Ages 13 - 17';

  @override
  String get inviteAdultsTitle => 'Invite adults to your Family profile';

  @override
  String get inviteAdultsSubtitle => 'Take care of your loved ones. You\'ll be able to:';

  @override
  String get inviteAdultsFeature1 => 'Pay for trips and orders';

  @override
  String get inviteAdultsFeature1Desc => 'Share a payment method.';

  @override
  String get inviteAdultsFeature2 => 'Set spending limits';

  @override
  String get inviteAdultsFeature2Desc => 'Manage your family\'s monthly spending.';

  @override
  String get inviteAdultsFeature3 => 'Follow trips';

  @override
  String get inviteAdultsFeature3Desc => 'Track trips from start to finish.';

  @override
  String get inviteAdultsFeature4 => 'Stay in touch';

  @override
  String get inviteAdultsFeature4Desc => 'Connect with family members anytime.';

  @override
  String get inviteAdultsButton => 'Invite adults';

  @override
  String get inviteTeenAdults => 'Invite teenagers and adults';

  @override
  String get track => 'Follow trips in real time';

  @override
  String get trackDesc => 'Track your family\'s live location.';

  @override
  String get payDesc => 'Use a shared payment method.';

  @override
  String get limit => 'Set spending limits';

  @override
  String get limitDesc => 'Choose how much members can spend.';

  @override
  String get invitePay => 'Pay for trips and orders';

  @override
  String get invitePayDesc => 'Share a payment method.';

  @override
  String get inviteLimit => 'Set spending limits';

  @override
  String get inviteLimitDesc => 'Manage your family\'s monthly spending.';

  @override
  String get inviteFollow => 'Follow trips';

  @override
  String get inviteFollowDesc => 'Track trips from start to finish.';

  @override
  String get brother => 'Brother';

  @override
  String get sister => 'Sister';

  @override
  String get wife => 'Wife';

  @override
  String get husband => 'Husband';

  @override
  String get summary => 'Summary';

  @override
  String get yourPersonalData => 'Your personal data';

  @override
  String get downloadYourData => 'Download a copy of your data';

  @override
  String get downloadYourDataDesc => 'You can request a full copy of all your stored personal information.';

  @override
  String get deleteAccountDesc => 'Permanently delete your account and all associated data.';

  @override
  String get download => 'Download';

  @override
  String get upcomingTrips => 'Upcoming Trips';

  @override
  String get noUpcomingTrips => 'No trips at the moment';

  @override
  String get bookNow => 'Book your trip now';

  @override
  String get waterTankerTitle => 'Water Tanker Order';

  @override
  String get barrels => 'Barrels';

  @override
  String get waterType => 'Water Type';

  @override
  String get selectWaterType => 'Select water type';

  @override
  String get drinkingWater => 'Drinking Water';

  @override
  String get regularWater => 'Regular Water';

  @override
  String get agriculturalWater => 'Agricultural Water';

  @override
  String get location => 'Location';

  @override
  String get selectLocation => 'Select your location';

  @override
  String get estimatedPrice => 'Estimated price';

  @override
  String get eta => 'Estimated Arrival';

  @override
  String get placeOrder => 'Place Order';

  @override
  String get now => 'Now';

  @override
  String get carWashTitle => 'Car Wash Service';

  @override
  String get serviceType => 'Service Type';

  @override
  String get exteriorWash => 'Exterior Wash';

  @override
  String get interiorWash => 'Interior Cleaning';

  @override
  String get fullWash => 'Full Service';

  @override
  String get carsCount => 'Number of Cars';

  @override
  String get carType => 'Car Type';

  @override
  String get smallCar => 'Small Car';

  @override
  String get suv => 'SUV';

  @override
  String get truck => 'Truck';

  @override
  String get movingService => 'Moving Service';

  @override
  String get moveItems => 'Move Items';

  @override
  String get movingDescription => 'Transport furniture, boxes, and more';

  @override
  String get movingTitle => 'Moving Service';

  @override
  String get itemsType => 'Items Type';

  @override
  String get furniture => 'Furniture';

  @override
  String get boxes => 'Boxes';

  @override
  String get mixed => 'Mixed Items';

  @override
  String get vehicleSize => 'Vehicle Size';

  @override
  String get smallTruck => 'Small Truck';

  @override
  String get mediumTruck => 'Medium Truck';

  @override
  String get largeTruck => 'Large Truck';

  @override
  String get workers => 'Workers';

  @override
  String get noData => 'No data available';

  @override
  String get settings => 'Settings';

  @override
  String get guest => 'Guest';

  @override
  String get hey => 'Hey';

  @override
  String get pricesmayvary => 'Prices may vary';

  @override
  String get seats => 'Seats';

  @override
  String get noTransactions => 'No transactions yet';

  @override
  String get deleteAccountConfirm => 'This cannot be undone. Permanently delete your account and all data?';

  @override
  String get dataExportReady => 'Your data export is ready to share';

  @override
  String get cancel => 'Cancel';

  @override
  String get keep_Ride => 'Keep Ride';

  @override
  String get your_driver_is_on_the_way => 'Your driver is on the way.';

  @override
  String get cancel_ride => 'Cancel Ride?';

  @override
  String get cancel_ride_confirm => 'Are you sure you want to cancel this ride?';

  @override
  String cancelRideConfirmWithFee(String amount) {
    return 'Are you sure you want to cancel this ride? A cancellation fee of $amount will be charged, and it is added to your next ride if you don\'t pay it now.';
  }

  @override
  String get ride_cancelled => 'Ride cancelled';

  @override
  String get findYourDriver => 'Finding your driver...';

  @override
  String get yourDriverIsOnTheWay => 'Your driver is on the way';

  @override
  String get driverHasArrived => 'Your driver has arrived!';

  @override
  String get youAreOnBoard => 'You are on board';

  @override
  String get headingToDestination => 'Heading to destination';

  @override
  String get when => 'When?';

  @override
  String get pickup => 'Pickup';

  @override
  String get destination => 'Destination';

  @override
  String get searchDestinationforscudule => 'Search destination...';

  @override
  String get confirmSchedule => 'Confirm Schedule';

  @override
  String get validTime => '✓ Valid time';

  @override
  String get minAhead => '⚠️ Min 30 minutes ahead';

  @override
  String get done => 'Done';

  @override
  String get fare => 'Fare';

  @override
  String get selectDateTime => 'Please select date & time';

  @override
  String get selectDestination => 'Please select destination';

  @override
  String get scheduleAhead => 'Please schedule at least 30 minutes ahead';

  @override
  String get minimumAhead => 'Minimum 30 minutes ahead';

  @override
  String get ready => 'Ready to schedule';

  @override
  String get tapMap => 'Tap map to select destination';

  @override
  String get selectDateDestination => 'Select date & destination';

  @override
  String get confirmLocation => 'Confirm Location';

  @override
  String get tapMapSelect => 'Tap on the map to select your location';

  @override
  String get gettingAddress => 'Getting address...';

  @override
  String get unknownLocation => 'Unknown location';

  @override
  String get gettingYourLocation => 'Getting your location…';

  @override
  String get enableLocationPermission => 'Allow location access in your device settings to book a ride';

  @override
  String get rideNoLongerActive => 'This ride is no longer active';

  @override
  String get rideDismissed => 'Ride screen closed';

  @override
  String get cancelRideConfirm => 'Cancel this ride?';

  @override
  String get cancellingRide => 'Cancelling ride…';

  @override
  String get rideNoDriverPhone => 'Driver phone number is not available';

  @override
  String get rideCallFailed => 'Could not start a phone call';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'No notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get sosButton => 'Emergency SOS';

  @override
  String get sosFailed => 'Could not send the emergency alert. Call emergency services directly.';

  @override
  String get sosActivated => 'Emergency alert sent';

  @override
  String get safetyDuringRide => 'Safety during ride';

  @override
  String get callEmergencyServices => 'Call emergency (112)';

  @override
  String couldNotPlaceCall(String phone) {
    return 'Couldn\'t open the dialer. Please call $phone manually.';
  }

  @override
  String get rideSummary => 'Ride Summary';

  @override
  String get to => 'To';

  @override
  String get rideScheduled => 'Ride Scheduled! 🎉';

  @override
  String rideIdLabel(int id) {
    return 'Ride #$id';
  }

  @override
  String get yourdriver => 'Your driver will be notified 15 minutes before your scheduled time.';

  @override
  String get ride => 'Ride';

  @override
  String get rideStepFinding => 'Searching';

  @override
  String get rideStepAssigned => 'Assigned';

  @override
  String get rideStepArrived => 'Arrived';

  @override
  String get rideStepRiding => 'On trip';

  @override
  String get rateYourRide => 'Rate your ride';

  @override
  String get howWasYourTrip => 'How was your trip?';

  @override
  String get skip => 'Skip';

  @override
  String get submit => 'Submit';

  @override
  String get ratingSubmitted => 'Thank you for your feedback!';

  @override
  String get ratingFailed => 'Could not submit rating';

  @override
  String get comingSoon => 'Coming soon!';

  @override
  String get scheduledRideActivated => 'Your scheduled ride is now searching for a driver';

  @override
  String get chatEmpty => 'No messages yet. Say hello!';

  @override
  String get chatTypeMessage => 'Type a message…';

  @override
  String get chatWithDriver => 'Chat with driver';

  @override
  String get myScheduledRides => 'My scheduled rides';

  @override
  String get noScheduledRides => 'No scheduled rides';

  @override
  String get noScheduledRidesHint => 'Schedule a ride and it will appear here';

  @override
  String get cancelScheduledRideTitle => 'Cancel scheduled ride';

  @override
  String get cancelScheduledRideConfirm => 'Are you sure you want to cancel this scheduled ride?';

  @override
  String get keepIt => 'Keep';

  @override
  String get cancelRideAction => 'Cancel ride';

  @override
  String get rescheduleRideAction => 'Change time';

  @override
  String get rescheduleRideSuccess => 'Ride time updated';

  @override
  String get scheduleMinLeadTime => 'Pickup must be at least 30 minutes from now';

  @override
  String get cancelling => 'Cancelling…';

  @override
  String get rideCancelled => 'Ride cancelled';

  @override
  String get calculatingPrice => 'Calculating price…';

  @override
  String get setDateDestForPrice => 'Set date and destination to see the estimated price';

  @override
  String kmMinutes(String km, String min) {
    return '$km km · $min min';
  }

  @override
  String get surgePricing => 'Surge pricing';

  @override
  String get surgeElevated => 'Rising demand';

  @override
  String get surgeHigh => 'High demand';

  @override
  String get surgeVeryHigh => 'Very high demand';

  @override
  String get surgeExplain => 'High demand has temporarily raised the price';

  @override
  String surgeExplainZone(String zone) {
    return 'High demand in $zone has temporarily raised the price';
  }

  @override
  String surgeDialogBody(String mult) {
    return 'Prices are ×$mult higher than usual due to high demand right now.';
  }

  @override
  String surgeDialogBodyZone(String mult, String zone) {
    return 'Prices are ×$mult higher than usual due to high demand in $zone right now.';
  }

  @override
  String get surgeDialogHint => 'Prices drop as demand eases.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get surgeMapTitle => 'Demand & pricing map';

  @override
  String get surgeMapSubtitle => 'Live demand zones';

  @override
  String get surgeMapNormal => 'Normal';

  @override
  String surgeMapUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String get surgeNoZones => 'No active demand zones right now';

  @override
  String get viewSurgeMap => 'Demand map';

  @override
  String get accessibleRide => 'Accessible';

  @override
  String get vehicleTypeLabel => 'Vehicle type';

  @override
  String get paymentMethodLabel => 'Payment method';

  @override
  String get cashPayment => 'Cash';

  @override
  String get shamCashPayment => 'Sham Cash';

  @override
  String get ratingTagsTitle => 'What went well?';

  @override
  String get ratingCommentHint => 'Add a comment (optional)';

  @override
  String get ratingTagClean => 'Clean car';

  @override
  String get ratingTagFriendly => 'Friendly';

  @override
  String get ratingTagOnTime => 'On time';

  @override
  String get ratingTagSafe => 'Safe driving';

  @override
  String get ratingTagNavigation => 'Good route';

  @override
  String get ratingTagProfessional => 'Professional';

  @override
  String get tipTitle => 'Add a tip for your driver';

  @override
  String get tipNone => 'No tip';

  @override
  String get submitRating => 'Submit rating';

  @override
  String get ratingStarsLabel => 'Star rating';

  @override
  String get addSavedPlace => 'Add saved place';

  @override
  String get placeLabel => 'Place name';

  @override
  String get placeAddress => 'Address';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get noSavedPlaces => 'No saved places yet';

  @override
  String get multiStopTitle => 'Add stops';

  @override
  String get addStop => 'Add stop';

  @override
  String get removeStop => 'Remove';

  @override
  String get splitFareTitle => 'Split fare';

  @override
  String get splitFareHint => 'Friend pays their share via app invite';

  @override
  String get splitFarePhone => 'Friend\'s phone number';

  @override
  String get splitFarePhoneInvalid => 'Enter a valid phone number to split the fare';

  @override
  String get splitFarePercent => 'Their share (%)';

  @override
  String get splitFareInvitesTitle => 'Split fare invites';

  @override
  String get splitFareInvitesEmpty => 'No split fare invites';

  @override
  String get splitFareAccept => 'Accept';

  @override
  String get splitFareDecline => 'Decline';

  @override
  String get splitFareAccepted => 'Split fare accepted';

  @override
  String get splitFareAcceptedStatus => 'You accepted this split';

  @override
  String get splitFareYourShare => 'Your share';

  @override
  String get splitFarePayShare => 'Pay my share';

  @override
  String get splitFareFriendInvite => 'Split fare invite';

  @override
  String get splitFareInviteSent => 'Invite sent to your friend';

  @override
  String get splitFarePending => 'Waiting for friend to accept';

  @override
  String get splitFarePrimaryShare => 'You pay';

  @override
  String promoActivated(String code, String percent) {
    return 'Activated $code — $percent% off';
  }

  @override
  String get promoActiveNextRide => 'Active for your next ride';

  @override
  String get promoApplyCode => 'Apply code';

  @override
  String get promoTapToActivate => 'Tap to activate';

  @override
  String promoMinFare(String amount) {
    return 'Min. fare $amount';
  }

  @override
  String promoValidUntil(String date) {
    return 'Until $date';
  }

  @override
  String get promoPullRefresh => 'Pull down to refresh';

  @override
  String get promoActivatedBadge => 'Active';

  @override
  String get confirmRide => 'Confirm ride';

  @override
  String get offlineRideQueued => 'Ride saved — we\'ll book when you\'re back online';

  @override
  String get offlineScheduledRideQueued => 'Scheduled ride saved — we\'ll confirm when you\'re back online';

  @override
  String get offlineQueueFlushing => 'Sending queued ride requests…';

  @override
  String get offlineQueueFlushDone => 'Queued rides submitted successfully';

  @override
  String offlineQueuePendingOnline(int count) {
    return '$count ride(s) waiting to sync';
  }

  @override
  String offlineQueuePendingScheduled(int count) {
    return '$count scheduled ride(s) queued offline';
  }

  @override
  String offlineQueuePendingInstant(int count) {
    return '$count instant ride(s) queued offline';
  }

  @override
  String offlineQueuePendingMixed(int scheduled, int instant) {
    return '$scheduled scheduled and $instant instant ride(s) queued';
  }

  @override
  String get a11yOpenMenu => 'Open menu';

  @override
  String get a11ySafety => 'Safety options';

  @override
  String get a11ySurgeMap => 'Open demand map';

  @override
  String get a11yRecenterMap => 'Recenter map on your location';

  @override
  String a11ySelectVehicle(String vehicle) {
    return 'Select $vehicle';
  }

  @override
  String get a11yScheduleRide => 'Schedule ride for later';

  @override
  String get a11yWhereTo => 'Choose destination';

  @override
  String get minutesShort => 'min';

  @override
  String discountPromo(String code, String amount) {
    return 'Discount $code: -$amount';
  }

  @override
  String get referralTitle => 'Invite friends';

  @override
  String get referralYourCode => 'Your referral code';

  @override
  String get referralCopied => 'Code copied';

  @override
  String get referralTotal => 'Total referrals';

  @override
  String get referralRewarded => 'Rewarded';

  @override
  String get referralPending => 'Pending';

  @override
  String get referralEarned => 'Total earned';

  @override
  String get referralApplyHint => 'Have a code? Enter it here';

  @override
  String get referralApply => 'Apply code';

  @override
  String get referralApplied => 'Referral code applied';

  @override
  String get splitFareDeclinedStatus => 'Friend declined split fare';

  @override
  String get splitFarePaidStatus => 'Friend paid their share';

  @override
  String get splitFareRequiresShamCash => 'Split fare requires Sham Cash';

  @override
  String rideNumber(int id) {
    return 'Ride #$id';
  }

  @override
  String get actionFailed => 'Something went wrong';

  @override
  String get codeSentSuccess => 'Code sent';

  @override
  String distanceKmUnit(String km) {
    return '$km km';
  }

  @override
  String rideEtaMinutes(int minutes) {
    return 'ETA: $minutes min';
  }

  @override
  String get tripStatusScheduled => 'Scheduled';

  @override
  String get tripStatusSearching => 'Searching';

  @override
  String get tripStatusAssigned => 'Driver on the way';

  @override
  String get tripStatusArrived => 'Driver arrived';

  @override
  String get tripStatusOnboard => 'On board';

  @override
  String get tripStatusStarted => 'In progress';

  @override
  String get tripStatusCompleted => 'Completed';

  @override
  String get tripStatusCancelled => 'Cancelled';

  @override
  String get tripStatusNoDriver => 'No driver';

  @override
  String get availableBalance => 'Available balance';

  @override
  String get outstandingBalance => 'You owe a balance from a past cancellation fee';

  @override
  String get walletTxRidePayment => 'Ride payment';

  @override
  String get walletTxCancellationFee => 'Cancellation fee';

  @override
  String get cardPayment => 'Card';

  @override
  String get noDriverFoundRetry => 'No driver found — you can retry search';

  @override
  String get failedToLoad => 'Failed to load';

  @override
  String get failedToUploadPhoto => 'Failed to upload photo';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get deleteAccountWarning => 'This action is irreversible. Are you sure?';

  @override
  String get deleteAccountAction => 'Delete';

  @override
  String get fillAllFields => 'Please fill all fields';

  @override
  String get failedToSave => 'Failed to save';

  @override
  String get orderPlacedTitle => 'Order placed!';

  @override
  String orderPlacedBody(String id) {
    return 'Order #$id confirmed';
  }

  @override
  String orderEta(String eta) {
    return 'ETA: $eta';
  }

  @override
  String get orderPlaceFailed => 'Failed to place order';

  @override
  String multiStopNumber(int n) {
    return 'Stop $n';
  }

  @override
  String get locationPickFailed => 'Could not determine location';

  @override
  String get loginError => 'Something went wrong';

  @override
  String get fareEstimateFailed => 'Could not calculate fare';

  @override
  String locationPickFor(String place) {
    return '$place — could not determine location';
  }

  @override
  String get reportTypeSafety => 'Safety';

  @override
  String get reportTypeDriver => 'Driver';

  @override
  String get reportTypeBilling => 'Billing';

  @override
  String get reportTypeTechnical => 'Technical';

  @override
  String get reportDescribeHint => 'Describe the issue…';

  @override
  String get reportSubmitted => 'Report submitted';

  @override
  String get benefitsTitle => 'Benefits & offers';

  @override
  String get benefitsHeadline => 'Get more from NovaRide';

  @override
  String get benefitsDesc => 'Family profiles, promotions, referrals, and split fare — all in one place.';

  @override
  String get benefitsFamilySubtitle => 'Track rides for family members';

  @override
  String get benefitsPromosSubtitle => 'Active promo codes';

  @override
  String get benefitsReferralSubtitle => 'Invite friends and earn';

  @override
  String get benefitsSplitFareSubtitle => 'Split fare invitations';

  @override
  String get privacyRequestTitle => 'Privacy request';

  @override
  String get privacyOptionalDetails => 'Optional details…';

  @override
  String get privacyRequestSubmitted => 'Request submitted';

  @override
  String get privacyRequestsGdpr => 'Privacy requests (GDPR)';

  @override
  String get privacyAccessTitle => 'Request data access';

  @override
  String get privacyAccessSubtitle => 'Right to access your data';

  @override
  String get privacyErasureTitle => 'Request data erasure';

  @override
  String get privacyErasureSubtitle => 'Right to erasure';

  @override
  String get policyUpdateTitle => 'Policy update';

  @override
  String get policyUpdateBody => 'Please review the updated policies and accept to continue.';

  @override
  String surgeChipLabel(String mult, String zone) {
    return 'Surge ×$mult$zone';
  }

  @override
  String get updatePersonalInfo => 'Update your personal information';

  @override
  String get gpsLocation => 'GPS location';

  @override
  String get noDriverRetryShort => 'No driver found — retry search';

  @override
  String get poolRideTitle => 'Shared ride (NovaPool)';

  @override
  String get poolRideSubtitle => 'Save up to 30% — share the ride';

  @override
  String get poolPassengersLabel => 'Passengers';

  @override
  String get vehicleMoto => 'Moto';

  @override
  String get vehicleMotoSubtitle => '1 rider · Fast & affordable';

  @override
  String get vehicleVanSeatsSubtitle => '6+ seats';

  @override
  String get vehicleTaxiSubtitle => 'Licensed taxi';

  @override
  String get vehicleCarSeatsSubtitle => '4 seats';

  @override
  String get rideTripDetails => 'Trip details';

  @override
  String get rideTripDetailsHint => 'Meet your driver at the pickup point';

  @override
  String get safetyRecordAudio => 'Record audio for added safety';

  @override
  String get safetyRecordStart => 'Start';

  @override
  String get safetyRecording => 'Recording...';

  @override
  String get sendMessage => 'Send message';

  @override
  String get activeRideMeetDriver => 'Meet your driver at the pickup point';

  @override
  String activeRideMeetDriverEta(int minutes) {
    return 'Pick up in $minutes min';
  }

  @override
  String activeRideArriveDropoffEta(int minutes) {
    return 'Arrive at destination in $minutes min';
  }

  @override
  String get ridePickupLabel => 'Pickup';

  @override
  String get rideDropoffLabel => 'Drop-off';

  @override
  String get mapMeetingPoint => 'Meeting point';

  @override
  String get rideDriverLabel => 'Driver';

  @override
  String get rideOpenSafety => 'Safety';

  @override
  String get rideCancelTitle => 'Cancel ride?';

  @override
  String get multiStopLabel => 'Stop';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get rideAlreadyActive => 'You already have an active ride. Finish or cancel it before requesting another.';

  @override
  String get amountToPay => 'Amount to pay';

  @override
  String get finalPrice => 'Final fare';

  @override
  String includesPreviousDebt(String amount) {
    return 'Includes a previous debt of $amount';
  }

  @override
  String includesDebtOnTop(String amount) {
    return 'A previous debt of $amount was paid with it';
  }

  @override
  String debtAddedToFareNote(String amount) {
    return '$amount from an unpaid cancellation fee will be added to this ride\'s fare.';
  }

  @override
  String get vehicleCarDesc => 'Everyday rides at fair prices';

  @override
  String get vehicleTaxiDesc => 'Licensed taxi, dependable ride';

  @override
  String get vehicleMotoDesc => 'Fastest through traffic, lowest price · 1 rider';

  @override
  String get vehicleVanDesc => 'Fair-priced rides for groups up to 8';

  @override
  String tripMinutes(int n) {
    return '$n min';
  }

  @override
  String get vehicleSuvDesc => 'More room and comfort for family and luggage';

  @override
  String get vehicleVipDesc => 'Premium cars with top-rated drivers';

  @override
  String get vehicleWomenDesc => 'Rides with women drivers';

  @override
  String get vehicleMicrobusDesc => 'For big groups, up to 12 riders';

  @override
  String get vehicleAirportDesc => 'To and from the airport, a driver who greets you and helps with bags';

  @override
  String get chooseYourRide => 'Choose your ride';

  @override
  String get tripSummary => 'Trip summary';

  @override
  String get tripDurationLabel => 'Duration';

  @override
  String get tripDistanceLabel => 'Distance';

  @override
  String get changeDestinationLabel => 'Change destination';

  @override
  String rideDriverArrivesAt(String time) {
    return 'Driver arrives at $time';
  }

  @override
  String rideYouArriveAt(String time) {
    return 'You arrive at $time';
  }

  @override
  String get rideSearchingHint => 'Finding the closest driver, one moment';

  @override
  String get quickAddHome => 'Add home';

  @override
  String get quickAddWork => 'Add work';

  @override
  String get quickSetHomeTitle => 'Home address';

  @override
  String get quickSetWorkTitle => 'Work address';

  @override
  String get quickPlaceSaved => 'Address saved';

  @override
  String get quickPlaceSaveFailed => 'Could not save the address, try again';

  @override
  String get promoActive => 'Active';

  @override
  String promoBannerOff(String percent) {
    return '$percent% off';
  }

  @override
  String promoBannerCode(String code) {
    return 'Code $code';
  }

  @override
  String get loading => 'Loading';

  @override
  String etaMinutesRange(int min, int max) {
    return '$min - $max min';
  }

  @override
  String priceFrom(String price) {
    return 'From $price';
  }

  @override
  String get sameSpotNotice => 'Pickup and drop-off are the same place';
}
