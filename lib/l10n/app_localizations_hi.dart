// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'AasYou';

  @override
  String get appName => 'AasYou';

  @override
  String get welcome => 'स्वागत है';

  @override
  String get login => 'लॉगिन';

  @override
  String get register => 'रजिस्टर करें';

  @override
  String get email => 'ईमेल';

  @override
  String get password => 'पासवर्ड';

  @override
  String get confirmPassword => 'पासवर्ड दोबारा डालें';

  @override
  String get forgotPassword => 'पासवर्ड भूल गए?';

  @override
  String get dontHaveAccount => 'अकाउंट नहीं है?';

  @override
  String get alreadyHaveAccount => 'पहले से अकाउंट है?';

  @override
  String get signUp => 'साइन अप करें';

  @override
  String get signIn => 'साइन इन करें';

  @override
  String get home => 'होम';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get dashboard => 'डैशबोर्ड';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get language => 'भाषा';

  @override
  String get selectLanguage => 'भाषा चुनें';

  @override
  String get hindi => 'हिंदी';

  @override
  String get location => 'लोकेशन';

  @override
  String get selectLocation => 'लोकेशन चुनें';

  @override
  String get currentLocation => 'अभी की लोकेशन';

  @override
  String get search => 'खोजें';

  @override
  String get categories => 'कैटेगरी';

  @override
  String get nearby => 'आस-पास';

  @override
  String get logout => 'लॉगआउट';

  @override
  String get cancel => 'कैंसल करें';

  @override
  String get save => 'सेव करें';

  @override
  String get ok => 'ठीक है';

  @override
  String get error => 'गड़बड़ी';

  @override
  String get success => 'हो गया';

  @override
  String get loading => 'लोड हो रहा है...';

  @override
  String get noData => 'कोई जानकारी नहीं है';

  @override
  String get retry => 'फिर से कोशिश करें';

  @override
  String get networkError => 'नेटवर्क में दिक्कत है';

  @override
  String get tryAgain => 'कृपया फिर से कोशिश करें';

  @override
  String get permissionDenied => 'परमिशन नहीं मिली';

  @override
  String get locationPermissionRequired => 'लोकेशन की परमिशन ज़रूरी है';

  @override
  String get enableLocation => 'कृपया लोकेशन चालू करें';

  @override
  String get appearance => 'दिखावट';

  @override
  String get changeAppTheme => 'ऐप की थीम बदलें';

  @override
  String get systemMode => 'फ़ोन के हिसाब से';

  @override
  String get lightMode => 'लाइट मोड';

  @override
  String get darkMode => 'डार्क मोड';

  @override
  String get apply => 'लगाएँ';

  @override
  String get current => 'अभी';

  @override
  String get cart => 'कार्ट';

  @override
  String get viewCouponOffers => 'कूपन और ऑफ़र देखें';

  @override
  String get placeOrder => 'ऑर्डर करें';

  @override
  String get selectPaymentMethod => 'पेमेंट का तरीका चुनें';

  @override
  String get payUsing => 'इससे पेमेंट करें';

  @override
  String get yourCartIsEmpty => 'आपकी कार्ट खाली है';

  @override
  String get looksLikeYouHaventAddedAnythingYet =>
      'लगता है आपने अभी तक कुछ नहीं जोड़ा';

  @override
  String get browseProducts => 'प्रोडक्ट देखें';

  @override
  String get addMoreItemsTapped => 'और आइटम जोड़ें दबाया!';

  @override
  String get removeItem => 'आइटम हटाएँ';

  @override
  String areYouSureYouWantToRemoveItemFromCart(String item) {
    return 'क्या आप सच में $item को कार्ट से हटाना चाहते हैं?';
  }

  @override
  String get delete => 'हटाएँ';

  @override
  String get saveForLater => 'बाद के लिए रखें';

  @override
  String get billDetails => 'बिल की जानकारी';

  @override
  String get itemsTotal => 'आइटम का कुल';

  @override
  String get saved => 'बचत';

  @override
  String get deliveryCharge => 'डिलीवरी चार्ज';

  @override
  String get free => 'फ़्री';

  @override
  String get perStoreDropOffFees => 'हर दुकान का ड्रॉप-ऑफ़ चार्ज';

  @override
  String get handlingCharge => 'हैंडलिंग चार्ज';

  @override
  String get promoCode => 'प्रोमो कोड';

  @override
  String get promoDiscount => 'प्रोमो छूट';

  @override
  String get removeCoupon => 'कूपन हटाएँ';

  @override
  String get totalPayable => 'कुल देना है';

  @override
  String get grandTotal => 'कुल रकम';

  @override
  String get yourTotalSavings => 'आपकी कुल बचत';

  @override
  String get downloadInvoice => 'बिल डाउनलोड करें';

  @override
  String get myOrders => 'मेरे ऑर्डर';

  @override
  String get noOrdersYet => 'अभी तक कोई ऑर्डर नहीं';

  @override
  String get failedToLoadOrders => 'ऑर्डर लोड नहीं हो पाए';

  @override
  String get rateOrder => 'ऑर्डर को रेटिंग दें';

  @override
  String get howWasYourOrder => 'आपका ऑर्डर कैसा रहा?';

  @override
  String get orderSummary => 'ऑर्डर की जानकारी';

  @override
  String get orderDetailsRefreshed => 'ऑर्डर की जानकारी अपडेट हो गई';

  @override
  String get rateYourExperience => 'अपने अनुभव को रेटिंग दें';

  @override
  String get failedToLoadOrderDetails => 'ऑर्डर की जानकारी लोड नहीं हो पाई';

  @override
  String get noItemsToDisplay => 'दिखाने के लिए कोई आइटम नहीं';

  @override
  String get deleteReview => 'रिव्यू हटाएँ?';

  @override
  String get thisActionCannotBeUndone => 'यह बाद में वापस नहीं होगा।';

  @override
  String get edit => 'बदलें';

  @override
  String get cancelItem => 'आइटम कैंसल करें';

  @override
  String get cancellationPeriodPassed => 'कैंसल करने का समय निकल चुका है';

  @override
  String get areYouSureYouWantToCancelThisItem =>
      'क्या आप सच में यह आइटम कैंसल करना चाहते हैं?';

  @override
  String get cancelReturnRequest => 'रिटर्न की रिक्वेस्ट कैंसल करें';

  @override
  String get areYouSureYouWantToCancelThisReturnRequest =>
      'क्या आप सच में यह रिटर्न रिक्वेस्ट कैंसल करना चाहते हैं?';

  @override
  String get cancelReturnRequestButton => 'रिटर्न रिक्वेस्ट कैंसल करें';

  @override
  String get cancelItemButton => 'आइटम कैंसल करें';

  @override
  String get howWasYourShoppingExperience => 'आपकी खरीदारी कैसी रही?';

  @override
  String get trackDelivery => 'डिलीवरी ट्रैक करें';

  @override
  String get myWishlist => 'मेरी विशलिस्ट';

  @override
  String get createNewWishlist => 'नई विशलिस्ट बनाएँ';

  @override
  String get createNewWishlistTitle => 'नई विशलिस्ट बनाएँ';

  @override
  String get enterWishlistName => 'विशलिस्ट का नाम डालें';

  @override
  String get pleaseEnterAWishlistName => 'कृपया विशलिस्ट का नाम डालें';

  @override
  String get create => 'बनाएँ';

  @override
  String get update => 'अपडेट करें';

  @override
  String get editWishlist => 'विशलिस्ट बदलें';

  @override
  String get noWishlistsYet => 'अभी तक कोई विशलिस्ट नहीं';

  @override
  String get noOtherWishlistsAvailable => 'कोई और विशलिस्ट नहीं है';

  @override
  String get noProductsFound => 'कोई प्रोडक्ट नहीं मिला';

  @override
  String get somethingWentWrong => 'कुछ गड़बड़ हो गई';

  @override
  String deleteWishlistName(String wishlistName) {
    return '$wishlistName हटाएँ';
  }

  @override
  String get myAddresses => 'मेरे पते';

  @override
  String get addAddress => 'पता जोड़ें';

  @override
  String get deleteAddress => 'पता हटाएँ';

  @override
  String get areYouSureYouWantToDeleteThisAddress =>
      'क्या आप सच में यह पता हटाना चाहते हैं?';

  @override
  String get near => 'पास में';

  @override
  String get noAddressSelected => 'कोई पता नहीं चुना';

  @override
  String get pleaseSelectAnImageAndEnterYourName =>
      'कृपया एक फ़ोटो चुनें और अपना नाम डालें';

  @override
  String get loadingProfile => 'प्रोफ़ाइल लोड हो रही है...';

  @override
  String get saveChanges => 'बदलाव सेव करें';

  @override
  String get editProfile => 'प्रोफ़ाइल बदलें';

  @override
  String labelCopiedToClipboard(String label) {
    return '$label कॉपी हो गया';
  }

  @override
  String get yourDeliveryAddress => 'आपका डिलीवरी पता';

  @override
  String get shoppingList => 'शॉपिंग लिस्ट';

  @override
  String get aboutUs => 'हमारे बारे में';

  @override
  String get termsCondition => 'नियम और शर्तें';

  @override
  String get privacyPolicy => 'प्राइवेसी पॉलिसी';

  @override
  String get refundPolicy => 'रिफ़ंड पॉलिसी';

  @override
  String get shippingPolicy => 'शिपिंग पॉलिसी';

  @override
  String get deleteAccount => 'अकाउंट डिलीट करें';

  @override
  String get pleaseEnterYourName => 'कृपया अपना नाम डालें';

  @override
  String get nameMustBeAtLeast2Characters =>
      'नाम कम से कम 2 अक्षर का होना चाहिए';

  @override
  String get productDetails => 'प्रोडक्ट की जानकारी';

  @override
  String get description => 'जानकारी';

  @override
  String get specification => 'स्पेसिफ़िकेशन';

  @override
  String get reviews => 'रिव्यू';

  @override
  String get similarProducts => 'मिलते-जुलते प्रोडक्ट';

  @override
  String get specifications => 'स्पेसिफ़िकेशन';

  @override
  String get customerReviews => 'ग्राहकों के रिव्यू';

  @override
  String get seeAll => 'सब देखें';

  @override
  String get addYourReview => 'अपना रिव्यू लिखें';

  @override
  String get rateThisProduct => 'इस प्रोडक्ट को रेटिंग दें';

  @override
  String get submitReview => 'रिव्यू भेजें';

  @override
  String get questionAndAnswers => 'सवाल और जवाब';

  @override
  String get askAQuestion => 'सवाल पूछें';

  @override
  String get submit => 'भेजें';

  @override
  String get questionSubmittedSuccessfully => 'आपका सवाल भेज दिया गया!';

  @override
  String get pleaseSelectVariant => 'कृपया वैरिएंट चुनें';

  @override
  String get viewProductDetails => 'प्रोडक्ट की जानकारी देखें';

  @override
  String get productAddedToCartSuccessfully => 'प्रोडक्ट कार्ट में जुड़ गया!';

  @override
  String failedToAddProduct(String error) {
    return 'प्रोडक्ट नहीं जुड़ पाया: $error';
  }

  @override
  String get outOfStock => 'स्टॉक खत्म';

  @override
  String get storeClosed => 'बंद है';

  @override
  String get productVariants => 'प्रोडक्ट के वैरिएंट';

  @override
  String get selectVariant => 'वैरिएंट चुनें';

  @override
  String get add => 'जोड़ें';

  @override
  String get noProductFound => 'कोई प्रोडक्ट नहीं मिला';

  @override
  String get filters => 'फ़िल्टर';

  @override
  String get sort => 'सॉर्ट करें';

  @override
  String get popularity => 'लोकप्रिय';

  @override
  String searchResultFor(String title) {
    return '\"$title\" के लिए खोज के नतीजे';
  }

  @override
  String get relevanceDefault => 'सबसे सही (डिफ़ॉल्ट)';

  @override
  String get priceLowToHigh => 'कीमत (कम से ज़्यादा)';

  @override
  String get priceHighToLow => 'कीमत (ज़्यादा से कम)';

  @override
  String get discountHighToLow => 'छूट (ज़्यादा से कम)';

  @override
  String get items => 'आइटम';

  @override
  String get startTypingForSuggestions => 'सुझाव देखने के लिए टाइप करें';

  @override
  String get noSuggestionsFound => 'कोई सुझाव नहीं मिला';

  @override
  String get speak => 'बोलें';

  @override
  String get trySayingSomething => 'कुछ बोलकर देखें';

  @override
  String get speechStoppedTryAgain => 'आवाज़ बंद हो गई। फिर से कोशिश करें।';

  @override
  String get close => 'बंद करें';

  @override
  String get searchProducts => 'प्रोडक्ट खोजें...';

  @override
  String get searchForProducts => 'प्रोडक्ट खोजें';

  @override
  String get typeProductNameBrandOrCategory =>
      'शुरू करने के लिए प्रोडक्ट, ब्रांड या कैटेगरी का नाम लिखें';

  @override
  String get searching => 'खोज रहे हैं...';

  @override
  String get trySearchingWithDifferentKeywords => 'कोई दूसरा शब्द लिखकर खोजें';

  @override
  String get nearbyStores => 'आस-पास की दुकानें';

  @override
  String get noStoresFoundNearby => 'आस-पास कोई दुकान नहीं मिली।';

  @override
  String searchInStore(String storeName) {
    return '$storeName में खोजें';
  }

  @override
  String get savedForLater => 'बाद के लिए रखे गए';

  @override
  String get moveToCart => 'कार्ट में डालें';

  @override
  String get addFirstItem => 'पहला आइटम जोड़ें';

  @override
  String resultFor(String title) {
    return '\"$title\" के नतीजे';
  }

  @override
  String get addMoney => 'पैसे डालें';

  @override
  String get enterAmount => 'रकम डालें';

  @override
  String get note => 'ध्यान दें:';

  @override
  String get hyperlocalWalletBalanceValidFor1Year =>
      'AasYou वॉलेट बैलेंस पैसे डालने की तारीख से 1 साल तक चलेगा';

  @override
  String get hyperlocalWalletBalanceCannotBeTransferred =>
      'RBI के नियमों के हिसाब से AasYou वॉलेट बैलेंस बैंक खाते में नहीं भेजा जा सकता';

  @override
  String get pleaseEnterAnAmountGreaterThanOrEqualTo1 =>
      'कृपया 1 या उससे ज़्यादा रकम डालें';

  @override
  String get transactions => 'लेन-देन';

  @override
  String get promoCodeCoupons => 'प्रोमो कोड और कूपन';

  @override
  String get support => 'मदद';

  @override
  String get callUs => 'हमें कॉल करें';

  @override
  String get phoneNumber => 'फ़ोन नंबर';

  @override
  String get emailUs => 'हमें ईमेल करें';

  @override
  String get tapToContact => 'संपर्क करने के लिए दबाएँ';

  @override
  String rateStoreName(String storeName) {
    return '$storeName को रेटिंग दें';
  }

  @override
  String get editYourFeedback => 'अपना फ़ीडबैक बदलें';

  @override
  String get howWasYourExperience => 'आपका अनुभव कैसा रहा?';

  @override
  String get tapToRate => 'रेटिंग देने के लिए दबाएँ';

  @override
  String star(int rating) {
    return '$rating स्टार';
  }

  @override
  String stars(int rating) {
    return '$rating स्टार';
  }

  @override
  String get titleRequired => 'टाइटल *';

  @override
  String get egGreatService => 'जैसे, बहुत बढ़िया सर्विस!';

  @override
  String get descriptionRequired => 'जानकारी *';

  @override
  String get shareMoreDetails => 'और जानकारी लिखें...';

  @override
  String get submitFeedback => 'फ़ीडबैक भेजें';

  @override
  String get updateFeedback => 'फ़ीडबैक अपडेट करें';

  @override
  String get updating => 'अपडेट हो रहा है...';

  @override
  String get submitting => 'भेजा जा रहा है...';

  @override
  String get deleteFeedback => 'फ़ीडबैक हटाएँ';

  @override
  String get areYouSureYouWantToDeleteThisFeedback =>
      'क्या आप सच में यह फ़ीडबैक हटाना चाहते हैं?';

  @override
  String get pleaseGiveARating => 'कृपया रेटिंग दें';

  @override
  String get pleaseEnterATitle => 'कृपया टाइटल डालें';

  @override
  String get pleaseEnterADescription => 'कृपया जानकारी लिखें';

  @override
  String get deliveryType => 'डिलीवरी का तरीका';

  @override
  String get rushDelivery => 'जल्दी डिलीवरी';

  @override
  String get fulfillmentMode => 'आप ऑर्डर कैसे लेना चाहेंगे?';

  @override
  String get fulfillmentDelivery => 'डिलीवरी';

  @override
  String get selfPickup => 'सेल्फ पिकअप';

  @override
  String get selfPickupSubtitle => 'दुकान से खुद ले जाएँ';

  @override
  String get deliverySubtitle => 'आपके पते पर आम डिलीवरी';

  @override
  String get selfPickupUnavailable =>
      'कार्ट के एक या ज़्यादा आइटम पिकअप के लिए नहीं हैं';

  @override
  String get pickupCode => 'पिकअप कोड';

  @override
  String get pickupCodeInstructions =>
      'अपना ऑर्डर लेने के लिए दुकान के काउंटर पर यह 4 अंकों का कोड दिखाएँ';

  @override
  String get pickupInstructions => 'पिकअप कैसे करें';

  @override
  String get getDirections => 'रास्ता देखें';

  @override
  String get pickupReadyTitle => 'आपका ऑर्डर पिकअप के लिए तैयार है';

  @override
  String get copyPickupCode => 'कोड कॉपी करें';

  @override
  String get pickupCodeCopiedToClipboard => 'कोड कॉपी हो गया';

  @override
  String get prioritizedDeliveryForYourUrgentNeeds =>
      'ज़रूरी सामान के लिए सबसे पहले डिलीवरी।';

  @override
  String get regularDelivery => 'आम डिलीवरी';

  @override
  String get standardDeliveryWithNoExtraCharges =>
      'आम डिलीवरी, कोई अलग चार्ज नहीं।';

  @override
  String get deliverTo => 'यहाँ डिलीवर करें';

  @override
  String get change => 'बदलें';

  @override
  String get noInternetConnection => 'इंटरनेट नहीं चल रहा';

  @override
  String get appUnderMaintenance => 'ऐप पर काम चल रहा है';

  @override
  String get noOrderFound => 'कोई ऑर्डर नहीं मिला';

  @override
  String get noSearchResults => 'कुछ नहीं मिला';

  @override
  String get microphoneUnavailable =>
      'माइक की परमिशन नहीं है या बोलकर खोजना अभी नहीं चल रहा';

  @override
  String get speakNow => 'अब बोलें';

  @override
  String get listening => 'सुन रहे हैं...';

  @override
  String get noSpeechDetected => 'कोई आवाज़ नहीं आई';

  @override
  String get locationServices => 'लोकेशन सर्विस';

  @override
  String get appPermission => 'ऐप परमिशन';

  @override
  String get continueWithGoogle => 'Google से आगे बढ़ें';

  @override
  String get continueWithApple => 'Apple से आगे बढ़ें';

  @override
  String get continueWithMobile => 'मोबाइल नंबर से आगे बढ़ें';

  @override
  String get reviewsRatings => 'रिव्यू और रेटिंग';

  @override
  String get frequentlyAskedQuestions => 'अक्सर पूछे जाने वाले सवाल';

  @override
  String get dialog => 'डायलॉग';

  @override
  String get looksLikeTheStoreCatchingSomeRest =>
      'लगता है दुकान अभी बंद है। थोड़ी देर बाद आएँ!';

  @override
  String get addressLine1 => 'पता (मकान नंबर, गली)';

  @override
  String get addressLine2Optional => 'पता लाइन 2 (ज़रूरी नहीं)';

  @override
  String get country => 'देश';

  @override
  String get state => 'राज्य';

  @override
  String get city => 'शहर';

  @override
  String get zipcode => 'पिन कोड';

  @override
  String get landmark => 'आस-पास की पहचान (लैंडमार्क)';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get soldBy => 'बेचने वाले:';

  @override
  String get searchAnAreaOrAddress => 'इलाका या पता खोजें';

  @override
  String get describeTheIssue => 'दिक्कत बताएँ';

  @override
  String get writeYourReviewHere => 'अपना रिव्यू यहाँ लिखें...';

  @override
  String get typeYourQuestionHere => 'अपना सवाल यहाँ लिखें...';

  @override
  String get enterReviewTitle => 'रिव्यू का टाइटल डालें';

  @override
  String get shareYourThoughts => 'अपनी राय लिखें...';

  @override
  String get searchForAreaStreetName => 'इलाका, गली का नाम खोजें...';

  @override
  String get pleaseSelectADeliveryAddressFirst =>
      'कृपया पहले डिलीवरी का पता चुनें';

  @override
  String get paymentMethodNotSelected => 'पेमेंट का तरीका नहीं चुना';

  @override
  String get inclusiveOfAllTax => '(सभी टैक्स मिलाकर)';

  @override
  String get brand => 'ब्रांड';

  @override
  String get packOf => 'पैक में';

  @override
  String get category => 'कैटेगरी';

  @override
  String get madeIn => 'कहाँ बना';

  @override
  String get indicator => 'निशान';

  @override
  String get guaranteePeriod => 'गारंटी कितने समय की';

  @override
  String get warrantyPeriod => 'वारंटी कितने समय की';

  @override
  String get productWeight => 'वज़न';

  @override
  String get productSize => 'साइज़ (लं × चौ × ऊँ)';

  @override
  String get returnable => 'वापस हो सकता है';

  @override
  String get na => 'नहीं है';

  @override
  String get yes => 'हाँ';

  @override
  String get noDescriptionAvailable => 'कोई जानकारी नहीं है।';

  @override
  String get wallet => 'वॉलेट';

  @override
  String get wishlist => 'विशलिस्ट';

  @override
  String get stores => 'दुकानें';

  @override
  String get account => 'अकाउंट';

  @override
  String get paymentMethod => 'पेमेंट का तरीका';

  @override
  String get currentLanguage => 'अभी की भाषा';

  @override
  String get promoApplied => 'प्रोमो लग गया';

  @override
  String get on => 'चालू';

  @override
  String get rushDeliveryActive => 'जल्दी डिलीवरी चालू है';

  @override
  String get cashbackApplied => 'कैशबैक लग गया';

  @override
  String get instantDiscountApplied => 'तुरंत छूट लग गई';

  @override
  String get willBeAdded => 'जुड़ जाएगा';

  @override
  String get areYouSure => 'क्या आप पक्का करना चाहते हैं?';

  @override
  String get clearCartConfirm => 'क्या आप सच में कार्ट खाली करना चाहते हैं?';

  @override
  String get no => 'नहीं';

  @override
  String get yesClear => 'हाँ, खाली करें';

  @override
  String get logoutConfirmation => 'क्या आप सच में लॉगआउट करना चाहते हैं?';

  @override
  String get maxCartItemLimitReached =>
      'कार्ट में इससे ज़्यादा आइटम नहीं जुड़ सकते';

  @override
  String get all => 'सभी';

  @override
  String get shopByCategories => 'कैटेगरी के हिसाब से खरीदें';

  @override
  String get topBrands => 'टॉप ब्रांड';

  @override
  String get addItemsToGetStarted => 'शुरू करने के लिए आइटम जोड़ें';

  @override
  String get yourShoppingListIsEmpty => 'आपकी शॉपिंग लिस्ट खाली है';

  @override
  String get listItem => 'लिस्ट आइटम';

  @override
  String get itemsAdded => 'आइटम जुड़ गए';

  @override
  String get startShopping => 'खरीदारी शुरू करें';

  @override
  String get typeItemName => 'आइटम का नाम लिखें...';

  @override
  String get pleaseAdd1ItemInShoppingList =>
      'कृपया शॉपिंग लिस्ट में कम से कम 1 आइटम जोड़ें';

  @override
  String get selectDeliveryLocation => 'डिलीवरी की लोकेशन चुनें';

  @override
  String get searchForAreaStreet => 'इलाका, गली का नाम खोजें...';

  @override
  String get useCurrentLocation => 'अभी की लोकेशन लें';

  @override
  String get addNewAddress => 'नया पता जोड़ें';

  @override
  String get savedAddresses => 'सेव किए हुए पते';

  @override
  String get notLoggedIn => 'लॉगिन नहीं किया है';

  @override
  String get pleaseLoginToViewYourProfile =>
      'अपनी प्रोफ़ाइल देखने के लिए कृपया लॉगिन करें';

  @override
  String get goToLogin => 'लॉगिन करें';

  @override
  String get trackYourDelivery => 'अपनी डिलीवरी ट्रैक करें';

  @override
  String get returnItem => 'आइटम वापस करें';

  @override
  String get failedToLoadTrackingData => 'ट्रैकिंग की जानकारी लोड नहीं हो पाई';

  @override
  String get delivered => 'डिलीवर हो गया';

  @override
  String get onTheWay => 'रास्ते में है';

  @override
  String get trackingLiveLocation => 'लाइव लोकेशन देख रहे हैं';

  @override
  String get arrivingIn => 'पहुँचने में';

  @override
  String get mins => 'मिनट';

  @override
  String get deliveryPartner => 'डिलीवरी पार्टनर';

  @override
  String get orderDetails => 'ऑर्डर की जानकारी';

  @override
  String get orderId => 'ऑर्डर ID';

  @override
  String get payment => 'पेमेंट';

  @override
  String get orderPlaced => 'ऑर्डर हो गया';

  @override
  String get deliveryDetails => 'डिलीवरी की जानकारी';

  @override
  String copiedToClipboard(String label) {
    return '$label कॉपी हो गया';
  }

  @override
  String get orderIdCopied => 'ऑर्डर ID कॉपी हो गई!';

  @override
  String get reasonForReturn => 'वापस करने की वजह';

  @override
  String get submitReturn => 'रिटर्न भेजें';

  @override
  String get thisProductIsNotCancelable => 'यह प्रोडक्ट कैंसल नहीं हो सकता';

  @override
  String get productCanNoLongerBeCancelled =>
      'यह प्रोडक्ट अब कैंसल नहीं हो सकता';

  @override
  String get thisProductIsNotReturnable => 'यह प्रोडक्ट वापस नहीं हो सकता';

  @override
  String get returnButton => 'वापस करें';

  @override
  String get qty => 'मात्रा';

  @override
  String get moveToEllipsis => 'यहाँ ले जाएँ…';

  @override
  String get addToEllipsis => 'इसमें जोड़ें…';

  @override
  String get locationAccessNeeded => 'लोकेशन की परमिशन चाहिए';

  @override
  String get later => 'बाद में';

  @override
  String get openSettings => 'सेटिंग्स खोलें';

  @override
  String get appPermissions => 'ऐप परमिशन';

  @override
  String get checkingEmail => 'ईमेल जाँच रहे हैं...';

  @override
  String searchInStoreName(String storeName) {
    return '$storeName में खोजें';
  }

  @override
  String get descriptionOptional => 'जानकारी (ज़रूरी नहीं)';

  @override
  String get greatService => 'जैसे, बहुत बढ़िया सर्विस!';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get enterYourFullName => 'अपना पूरा नाम डालें';

  @override
  String get enterYourEmail => 'अपना ईमेल डालें';

  @override
  String get enterYourPhoneNumber => 'अपना फ़ोन नंबर डालें';

  @override
  String get enterYourPassword => 'अपना पासवर्ड डालें';

  @override
  String get confirmYourPassword => 'पासवर्ड दोबारा डालें';

  @override
  String get emailOrPhoneNumber => 'ईमेल या फ़ोन नंबर';

  @override
  String get emailAddress => 'ईमेल';

  @override
  String get uploadImages => 'फ़ोटो अपलोड करें';

  @override
  String get tapToUploadPhotos => 'फ़ोटो अपलोड करने के लिए दबाएँ';

  @override
  String get helpUsUnderstandYourExperience => 'हमें बताएँ आपका अनुभव कैसा रहा';

  @override
  String youCanUploadUpToMaxImages(int max) {
    return 'आप ज़्यादा से ज़्यादा $max फ़ोटो ही अपलोड कर सकते हैं।';
  }

  @override
  String onlyRemainingMoreImagesAdded(int remaining, int max) {
    return 'सिर्फ़ $remaining और फ़ोटो जुड़ीं। ज़्यादा से ज़्यादा: $max।';
  }

  @override
  String maxImagesAllowedExtensions(int max, String extensions, String size) {
    return '• ज़्यादा से ज़्यादा $max फ़ोटो • $extensions • हर फ़ोटो $size तक';
  }

  @override
  String get product => 'प्रोडक्ट';

  @override
  String get quantity => 'मात्रा';

  @override
  String get price => 'कीमत';

  @override
  String get clearCart => 'कार्ट खाली करें';

  @override
  String get clearAllItems => 'सारे आइटम हटाएँ?';

  @override
  String get allItemsWillBeRemovedCannotBeUndone =>
      'सारे आइटम हट जाएँगे और यह वापस नहीं होगा';

  @override
  String get paymentSuccessful => 'पेमेंट हो गया!';

  @override
  String get paymentFailedOrCancelled => 'पेमेंट नहीं हुआ या कैंसल हो गया';

  @override
  String get failedToDeleteAddress => 'पता नहीं हट पाया';

  @override
  String get pressAgainToExitTheApp => 'ऐप बंद करने के लिए फिर से दबाएँ';

  @override
  String get youHaveReachedMaximumLimitOfCart => 'कार्ट की लिमिट पूरी हो गई है';

  @override
  String get sellerInformationNotAvailable => 'बेचने वाले की जानकारी नहीं है';

  @override
  String get failedToRefreshOrderDetails =>
      'ऑर्डर की जानकारी अपडेट नहीं हो पाई';

  @override
  String productSavedForLater(String productName) {
    return '$productName बाद के लिए रख लिया गया';
  }

  @override
  String get promoCodeAppliedOnYourCart => 'आपकी कार्ट पर प्रोमो कोड लग गया';

  @override
  String get youHaveCrossedMaximumCartAmountLimit =>
      'कार्ट की रकम लिमिट से ज़्यादा हो गई है। कृपया कुछ प्रोडक्ट हटाएँ';

  @override
  String get feedbackSubmittedSuccessfully => 'फ़ीडबैक भेज दिया गया!';

  @override
  String get feedbackUpdatedSuccessfully => 'फ़ीडबैक अपडेट हो गया!';

  @override
  String get paymentFailed => 'पेमेंट नहीं हो पाया';

  @override
  String copiedToClipboardWithLabel(String label) {
    return '$label कॉपी हो गया!';
  }

  @override
  String get pleaseEnterCompleteOTP => 'कृपया पूरा OTP डालें';

  @override
  String get verificationIdNotFound =>
      'वेरिफ़िकेशन ID नहीं मिली। कृपया फिर से कोशिश करें।';

  @override
  String otpSentTo(String phoneNumber) {
    return 'OTP $phoneNumber पर भेजा गया';
  }

  @override
  String get registrationDataNotFound =>
      'रजिस्ट्रेशन की जानकारी नहीं मिली। कृपया फिर से कोशिश करें।';

  @override
  String get noAccountFoundWithEmailOrPhone =>
      'इस ईमेल या फ़ोन से कोई अकाउंट नहीं मिला';

  @override
  String get pleaseEnterValidPhoneNumber => 'कृपया सही फ़ोन नंबर डालें';

  @override
  String get emailAlreadyRegistered =>
      'यह ईमेल पहले से रजिस्टर है। कृपया दूसरा ईमेल डालें।';

  @override
  String get pleaseEnterYourFullName => 'कृपया अपना पूरा नाम डालें';

  @override
  String get pleaseEnterYourEmail => 'कृपया अपना ईमेल डालें';

  @override
  String get pleaseEnterAValidEmail => 'कृपया सही ईमेल डालें';

  @override
  String get pleaseEnterYourPhoneNumber => 'कृपया अपना फ़ोन नंबर डालें';

  @override
  String get pleaseEnterYourPassword => 'कृपया अपना पासवर्ड डालें';

  @override
  String get passwordMustBeAtLeast8Characters =>
      'पासवर्ड कम से कम 8 अक्षर का होना चाहिए';

  @override
  String get pleaseConfirmYourPassword => 'कृपया पासवर्ड दोबारा डालें';

  @override
  String get passwordsDoNotMatch => 'दोनों पासवर्ड एक जैसे नहीं हैं';

  @override
  String get otpVerified => 'OTP वेरिफ़ाई हो गया';

  @override
  String get pleaseSelectAPaymentMethodFirst =>
      'कृपया पहले पेमेंट का तरीका चुनें';

  @override
  String get fetchingAddress => 'पता ढूँढ रहे हैं...';

  @override
  String get selectedLocation => 'चुनी हुई लोकेशन';

  @override
  String get gettingAddress => 'पता ढूँढ रहे हैं...';

  @override
  String get unknownLocation => 'लोकेशन का पता नहीं';

  @override
  String get deliveryNotAvailableAtThisLocation =>
      'इस लोकेशन पर डिलीवरी नहीं होती';

  @override
  String get sorryWeDontDeliverHereYet =>
      'माफ़ कीजिए! हम अभी यहाँ डिलीवरी नहीं करते';

  @override
  String get thisLocationIsOutsideOurDeliveryZone =>
      'यह लोकेशन अभी हमारे डिलीवरी एरिया से बाहर है। पास का कोई इलाका खोजें या बाद में देखें।';

  @override
  String get addressDetails => 'पते की जानकारी';

  @override
  String get pleaseEnterAddressLine1 => 'कृपया पता (मकान नंबर, गली) डालें';

  @override
  String get pleaseEnterCountry => 'कृपया देश डालें';

  @override
  String get pleaseEnterState => 'कृपया राज्य डालें';

  @override
  String get pleaseEnterCity => 'कृपया शहर डालें';

  @override
  String get pleaseEnterZipcode => 'कृपया पिन कोड डालें';

  @override
  String get contactDetails => 'संपर्क की जानकारी';

  @override
  String get pleaseEnterMobileNumber => 'कृपया मोबाइल नंबर डालें';

  @override
  String get saveAddressAs => 'पता इस नाम से सेव करें';

  @override
  String get work => 'ऑफ़िस';

  @override
  String get other => 'दूसरा';

  @override
  String get enterCompleteAddress => 'पूरा पता डालें';

  @override
  String get confirm => 'पक्का करें';

  @override
  String get checkingDelivery => 'डिलीवरी जाँच रहे हैं...';

  @override
  String get confirmLocation => 'लोकेशन पक्की करें';

  @override
  String get confirmAddressToProceed => 'आगे बढ़ने के लिए पता पक्का करें';

  @override
  String get addAddressToProceed => 'आगे बढ़ने के लिए पता जोड़ें';

  @override
  String get deliveryNotAvailable => 'डिलीवरी नहीं होती';

  @override
  String get skip => 'छोड़ें';

  @override
  String get welcomeBack => 'फिर से स्वागत है';

  @override
  String get signInToYourAccount =>
      'आगे बढ़ने के लिए अपने अकाउंट में साइन इन करें';

  @override
  String get verifying => 'वेरिफ़ाई हो रहा है...';

  @override
  String get or => 'या';

  @override
  String get dontHaveAnAccount => 'अकाउंट नहीं है? ';

  @override
  String get emailVerifiedSuccessfully => 'ईमेल वेरिफ़ाई हो गया';

  @override
  String get phoneNumberVerifiedSuccessfully => 'फ़ोन नंबर वेरिफ़ाई हो गया';

  @override
  String get thisEmailIsNotRegistered =>
      'यह ईमेल रजिस्टर नहीं है। कृपया पहले साइन अप करें।';

  @override
  String get thisPhoneNumberIsNotRegistered =>
      'यह फ़ोन नंबर रजिस्टर नहीं है। कृपया पहले साइन अप करें।';

  @override
  String get unableToVerifyUser =>
      'वेरिफ़ाई नहीं हो पाया। कृपया फिर से कोशिश करें।';

  @override
  String get emailOrPhoneNumberIsRequired => 'ईमेल या फ़ोन नंबर ज़रूरी है';

  @override
  String get enterValidEmailOrPhone => 'सही ईमेल या फ़ोन नंबर डालें';

  @override
  String get passwordIsRequired => 'पासवर्ड ज़रूरी है';

  @override
  String get passwordMustBeAtLeast6Characters =>
      'पासवर्ड कम से कम 6 अक्षर का होना चाहिए';

  @override
  String get alreadyHaveAnAccount => 'पहले से अकाउंट है? ';

  @override
  String get createAccount => 'अकाउंट बनाएँ';

  @override
  String get emailAlreadyRegisteredUseDifferent =>
      'यह ईमेल पहले से रजिस्टर है। कृपया दूसरा ईमेल डालें।';

  @override
  String get changeLocation => 'लोकेशन बदलें';

  @override
  String get chooseAddressForDelivery => 'डिलीवरी के लिए पता चुनें';

  @override
  String get balance => 'बैलेंस';

  @override
  String get tapCoinToRefresh => 'रिफ़्रेश करने के लिए सिक्के पर दबाएँ';

  @override
  String get viewTransactions => 'लेन-देन देखें';

  @override
  String get verifyOtp => 'OTP वेरिफ़ाई करें';

  @override
  String get pleaseFillDetailsCreateYourAccount =>
      'अकाउंट बनाने के लिए अपनी जानकारी भरें';

  @override
  String get emailAvailable => 'यह ईमेल ले सकते हैं';

  @override
  String get errorVerifyingEmail => 'ईमेल वेरिफ़ाई नहीं हो पाया';

  @override
  String get pleaseAddYourDeliveryAddress => 'कृपया अपना डिलीवरी पता जोड़ें';

  @override
  String get areYouSureDeleteFeedback =>
      'क्या आप सच में फ़ीडबैक हटाना चाहते हैं';

  @override
  String get addTo => 'इसमें जोड़ें…';

  @override
  String get moveTo => 'यहाँ ले जाएँ…';

  @override
  String get accountInformation => 'अकाउंट की जानकारी';

  @override
  String get mobile => 'मोबाइल';

  @override
  String get rewardPoints => 'रिवॉर्ड पॉइंट';

  @override
  String get referralCode => 'रेफ़रल कोड (ज़रूरी नहीं)';

  @override
  String get notProvided => 'नहीं दिया';

  @override
  String get notAvailable => 'नहीं है';

  @override
  String get failedToLoadProfile => 'प्रोफ़ाइल लोड नहीं हो पाई';

  @override
  String get pleaseCheckConnection =>
      'कृपया अपना इंटरनेट देखें और फिर से कोशिश करें';

  @override
  String get noProfileDataAvailable => 'प्रोफ़ाइल की कोई जानकारी नहीं है';

  @override
  String get giveYourDeliveryHeroFeedback =>
      'अपने डिलीवरी हीरो को फ़ीडबैक दें!';

  @override
  String editYourFeedbackFor(String name) {
    return '$name के लिए अपना फ़ीडबैक बदलें';
  }

  @override
  String get leaveFeedback => 'फ़ीडबैक दें';

  @override
  String get editFeedback => 'फ़ीडबैक बदलें';

  @override
  String get editSellerFeedback => 'दुकान का फ़ीडबैक बदलें';

  @override
  String get leaveSellerFeedback => 'दुकान को फ़ीडबैक दें';

  @override
  String get productNotApprovedBySeller =>
      'दुकान ने यह प्रोडक्ट मंज़ूर नहीं किया';

  @override
  String get leaveItemFeedback => 'आइटम का फ़ीडबैक दें';

  @override
  String get cashOnDelivery => 'कैश ऑन डिलीवरी';

  @override
  String get paidOnline => 'ऑनलाइन पेमेंट हो गया';

  @override
  String orderPlacedOn(String date) {
    return 'ऑर्डर $date को किया गया';
  }

  @override
  String get locationAccessDescription =>
      'यह ऐप आपके आस-पास की दुकानें दिखाता है। सही नतीजों के लिए कृपया लोकेशन चालू करें।';

  @override
  String get turnOnLocationServicesDescription =>
      'आगे बढ़ने के लिए लोकेशन चालू करें और ऐप को लोकेशन की परमिशन दें।';

  @override
  String get loadingPaymentPage => 'पेमेंट पेज लोड हो रहा है...';

  @override
  String youCanUploadUpToImagesOnly(int count) {
    return 'आप ज़्यादा से ज़्यादा $count फ़ोटो ही अपलोड कर सकते हैं।';
  }

  @override
  String onlyMoreImagesAddedMaxLimit(int remaining, int max) {
    return 'सिर्फ़ $remaining और फ़ोटो जुड़ीं। ज़्यादा से ज़्यादा: $max।';
  }

  @override
  String get onlinePaymentMethods => 'ऑनलाइन पेमेंट के तरीके';

  @override
  String get noCategoryFound => 'कोई कैटेगरी नहीं मिली';

  @override
  String get noStoreFound => 'कोई दुकान नहीं मिली';

  @override
  String get wereNotHereYet => 'हम अभी यहाँ नहीं हैं';

  @override
  String get weCouldntFindAnyCategories => 'हमें कोई कैटेगरी नहीं मिली।';

  @override
  String get weCouldntFindAnyStoreInYourSelectLocation =>
      'आपकी चुनी हुई लोकेशन पर कोई दुकान नहीं मिली।';

  @override
  String get phoneNumberCopied => 'फ़ोन नंबर कॉपी हो गया!';

  @override
  String get emailCopied => 'ईमेल कॉपी हो गया!';

  @override
  String get pleaseWaitBeforeResending => 'दोबारा भेजने से पहले थोड़ा रुकें।';

  @override
  String get toPay => 'देना है:';

  @override
  String get currentlyUnavailable => 'अभी नहीं मिल रहा';

  @override
  String get noStoresOrProductsAreAvailableInThisAreaRightNow =>
      'इस इलाके में अभी कोई दुकान या प्रोडक्ट नहीं है।';

  @override
  String get checkConnectionAndTryAgain =>
      'कृपया अपना इंटरनेट देखें और फिर से कोशिश करें।';

  @override
  String get weWillBeBackSoon => 'हम जल्दी वापस आएँगे। थोड़ा इंतज़ार करें!';

  @override
  String get noOrdersYetDescription =>
      'लगता है आपने अभी तक कोई ऑर्डर नहीं किया।';

  @override
  String get tryAdjustingSearchTerms => 'कुछ और लिखकर खोजें।';

  @override
  String get noProductMatchingSearch =>
      'आपकी खोज से मिलता कोई प्रोडक्ट नहीं मिला।';

  @override
  String get feedbackDeletedSuccessfully => 'रिव्यू हट गया!';

  @override
  String get rateDeliveryHero => 'डिलीवरी हीरो को रेटिंग दें';

  @override
  String get howWasTheDelivery => 'डिलीवरी कैसी रही?';

  @override
  String get egSuperFastDelivery => 'जैसे, बहुत जल्दी डिलीवरी!';

  @override
  String get youMightAlsoLike => 'आपको यह भी पसंद आ सकता है';

  @override
  String get storeCurrentlyClosed => 'दुकान अभी बंद है';

  @override
  String minimumQuantityRequired(Object minQty) {
    return 'कम से कम $minQty लेना ज़रूरी है';
  }

  @override
  String maximumQuantityAllowed(Object maxQty) {
    return 'ज़्यादा से ज़्यादा $maxQty आइटम ले सकते हैं';
  }

  @override
  String onlyXItemsInStock(Object stock) {
    return 'स्टॉक में सिर्फ़ $stock आइटम हैं';
  }

  @override
  String minimumCartAmountRequired(
      Object minAmount, Object miniCheckoutAmount) {
    return 'कम से कम $miniCheckoutAmount का ऑर्डर ज़रूरी है, $minAmount का सामान और जोड़ें।';
  }

  @override
  String get youHaveReachedMaximumLimitOfTheCart => 'आइटम की लिमिट पूरी हो गई';

  @override
  String get onlyOneStoreAtATime =>
      'आप एक बार में एक ही दुकान से ऑर्डर कर सकते हैं';

  @override
  String onlyFewLeft(Object stock) {
    return 'सिर्फ़ $stock बचे हैं!';
  }

  @override
  String get inStock => 'स्टॉक में है';

  @override
  String get noTransactionYet => 'अभी तक कोई लेन-देन नहीं';

  @override
  String get noTransactionDescriptionMsg => 'आपके वॉलेट का हिसाब यहाँ दिखेगा';

  @override
  String get noTransactionDescriptionSecondaryMsg =>
      'जब आप पहला लेन-देन करेंगे।';

  @override
  String cannotAddMoreThanXItems(Object remaining) {
    return 'आप कार्ट में सिर्फ़ $remaining और आइटम जोड़ सकते हैं।';
  }

  @override
  String youCanAddOnlyXMoreItems(Object count) {
    return 'आप सिर्फ़ $count और आइटम जोड़ सकते हैं।';
  }

  @override
  String cartIsAlreadyAtMaximumLimit(Object maxAllowed) {
    return 'आपकी कार्ट आइटम की लिमिट ($maxAllowed) तक भर गई है।';
  }

  @override
  String get cannotAddFromDifferentStore =>
      'आप एक ही दुकान के आइटम जोड़ सकते हैं। कार्ट खाली करें या इसी दुकान से आइटम चुनें।';

  @override
  String get cartAlreadyContainsMultipleStores =>
      'आपकी कार्ट में पहले से कई दुकानों के आइटम हैं। पहले यह ऑर्डर पूरा करें या कार्ट खाली करें।';

  @override
  String get inCart => 'कार्ट में';

  @override
  String get thisActionIsPermanent => 'यह हमेशा के लिए होगा।';

  @override
  String get allYourDataWillBeLostForever =>
      'आपकी सारी जानकारी हमेशा के लिए मिट जाएगी।';

  @override
  String get addYourFirstAddressToStart =>
      'शुरू करने के लिए अपना पहला पता जोड़ें';

  @override
  String get noAddressFound => 'कोई पता नहीं मिला';

  @override
  String get includingAllTax => '(सभी टैक्स मिलाकर)';

  @override
  String get dataPlaceholder => 'जानकारी';

  @override
  String get writeYourNoteHere => 'अपना नोट यहाँ लिखें...';

  @override
  String get clearingYourCart => 'आपकी कार्ट खाली हो रही है...';

  @override
  String get imagesLabel => 'फ़ोटो';

  @override
  String get imagesSubtitle => 'JPG, PNG (ज़्यादा से ज़्यादा 5MB)';

  @override
  String get pdfDocumentLabel => 'PDF फ़ाइल';

  @override
  String get pdfDocumentSubtitle => 'PDF फ़ाइल (ज़्यादा से ज़्यादा 10MB)';

  @override
  String get wordDocumentLabel => 'Word फ़ाइल';

  @override
  String get wordDocumentSubtitle => 'DOCX फ़ाइल (ज़्यादा से ज़्यादा 10MB)';

  @override
  String cannotOpenFile(String url) {
    return 'फ़ाइल नहीं खुल पाई: $url';
  }

  @override
  String errorOpeningAttachment(String error) {
    return 'अटैचमेंट नहीं खुल पाया: $error';
  }

  @override
  String get paystackPaymentTitle => 'Paystack पेमेंट';

  @override
  String get enableLocationTitle => 'लोकेशन चालू करें';

  @override
  String get failed => 'नहीं हो पाया';

  @override
  String get youWillBeResponsible => 'ज़िम्मेदारी आपकी होगी';

  @override
  String get deleteWishlistConfirmation =>
      'क्या आप सच में यह विशलिस्ट हटाना चाहते हैं?';

  @override
  String get noReviewsAvailable => 'अभी कोई रिव्यू नहीं है';

  @override
  String get noRatingsYet => 'अभी कोई रेटिंग नहीं';

  @override
  String get searchForStore => 'दुकान का नाम या टाइप खोजें (मोबाइल, किराना...)';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get next => 'आगे';

  @override
  String get introPage1Title => 'भरोसे से खरीदारी करें';

  @override
  String get introPage1Description =>
      'भरोसेमंद दुकानों के हज़ारों प्रोडक्ट, सुरक्षित पेमेंट और जल्दी डिलीवरी के साथ।';

  @override
  String get introPage2Title => 'अपने ऑर्डर ट्रैक करें';

  @override
  String get introPage2Description =>
      'लाइव ट्रैकिंग देखें और अपने ऑर्डर की हर खबर पाएँ।';

  @override
  String get introPage3Title => 'आसानी से रिटर्न';

  @override
  String get introPage3Description =>
      'पसंद नहीं आया? 30 दिन की रिटर्न पॉलिसी में आसानी से वापस करें।';

  @override
  String get pleaseEnterAtleast2Letters => 'कृपया कम से कम 2 अक्षर डालें';

  @override
  String get atleast1ItemIsRequired => 'कम से कम 1 आइटम ज़रूरी है';

  @override
  String get enterYourPhoneNumberToReceiveOtp =>
      'अपना फ़ोन नंबर डालें, हम वेरिफ़ाई करने के लिए OTP भेजेंगे।';

  @override
  String get sendOtp => 'OTP भेजें';

  @override
  String get phoneNumberTooShort => 'फ़ोन नंबर बहुत छोटा है';

  @override
  String get deliveryZones => 'डिलीवरी एरिया';

  @override
  String get searchDeliveryZone => 'डिलीवरी एरिया खोजें';

  @override
  String get zoneDetails => 'एरिया की जानकारी';

  @override
  String get viewDetailsAboutDeliveryZone => 'डिलीवरी एरिया की जानकारी देखें';

  @override
  String get zoneInformation => 'एरिया की जानकारी';

  @override
  String get zoneId => 'एरिया ID';

  @override
  String get zoneName => 'एरिया का नाम';

  @override
  String get status => 'स्टेटस';

  @override
  String get deliveryFees => 'डिलीवरी चार्ज';

  @override
  String get deliveryFee => 'डिलीवरी चार्ज';

  @override
  String get freeDeliveryAbove => 'इससे ऊपर फ़्री डिलीवरी';

  @override
  String get perKMCharge => 'हर km का चार्ज';

  @override
  String get perStoreFee => 'हर दुकान का चार्ज';

  @override
  String get deliveryTimes => 'डिलीवरी का समय';

  @override
  String get regularTimePerKM => 'हर km का आम समय';

  @override
  String get bufferTime => 'एक्स्ट्रा समय';

  @override
  String get coverageDetails => 'कहाँ तक डिलीवरी';

  @override
  String get radius => 'दायरा';

  @override
  String get centerCoordinates => 'बीच की लोकेशन (कोऑर्डिनेट)';

  @override
  String get boundaryPoints => 'सीमा के पॉइंट';

  @override
  String get handlingFee => 'हैंडलिंग चार्ज';

  @override
  String get coverageRadius => 'डिलीवरी का दायरा';

  @override
  String get noteThisStoreIsNOtAvailableInYourLocation =>
      'ध्यान दें: यह दुकान आपकी लोकेशन पर नहीं है।';

  @override
  String get rush => 'जल्दी';

  @override
  String get clearFilters => 'फ़िल्टर हटाएँ';

  @override
  String get applyFilters => 'फ़िल्टर लगाएँ';

  @override
  String get notifications => 'नोटिफ़िकेशन';

  @override
  String get markAllAsRead => 'सब पढ़ लिया';

  @override
  String get yourWishlistIsEmpty => 'आपकी विशलिस्ट खाली है';

  @override
  String get createYourFirstWishlistToOrganizeAndSaveItemsYouHave =>
      'अपनी पहली विशलिस्ट बनाएँ और पसंद की चीज़ें सँभालकर रखें';

  @override
  String get viewOrderDetails => 'ऑर्डर की जानकारी देखें';

  @override
  String get phoneNumberAlreadyRegistered => 'यह फ़ोन नंबर पहले से रजिस्टर है';

  @override
  String get pleaseSelectAValidCountryCode => 'कृपया सही देश कोड चुनें';

  @override
  String get phoneNumberAvailable => 'यह फ़ोन नंबर ले सकते हैं';

  @override
  String get totalItems => 'कुल आइटम';

  @override
  String get noPromoCodesAvailable => 'कोई प्रोमो कोड नहीं है';

  @override
  String get thereAreNoActivePromoCodeOrCouponsAvailableRightNow =>
      'अभी कोई प्रोमो कोड या कूपन चालू नहीं है';

  @override
  String get phoneNumberTooLong => 'फ़ोन नंबर बहुत लंबा है';

  @override
  String get updateAvailable => 'नया अपडेट आया है';

  @override
  String get forceUpdateDialogMessage =>
      'ऐप का नया वर्शन आ गया है। ऐप चलाते रहने के लिए कृपया अपडेट करें।';

  @override
  String get doItLater => 'बाद में करें';

  @override
  String get updateNow => 'अभी अपडेट करें';

  @override
  String get comingSoonTitle => 'जल्दी आ रहा है';

  @override
  String get comingSoonMessage =>
      'ऐप का नया वर्शन तैयार हो रहा है। जल्दी ही स्टोर पर मिलेगा।\n\nइंतज़ार के लिए धन्यवाद!';

  @override
  String get referralCodeHintText => 'रेफ़रल कोड (ज़रूरी नहीं)';

  @override
  String get referAndEarn => 'दोस्तों को बुलाएँ और कमाएँ';

  @override
  String get failedToLoadReferralData => 'रेफ़रल की जानकारी लोड नहीं हो पाई';

  @override
  String get yourReferralCode => 'आपका रेफ़रल कोड';

  @override
  String get codeCopied => 'कोड कॉपी हो गया!';

  @override
  String get appLink => 'ऐप का लिंक';

  @override
  String get linkCopied => 'लिंक कॉपी हो गया!';

  @override
  String get howItWorks => 'यह कैसे काम करता है';

  @override
  String get shareYourCode => 'अपना कोड शेयर करें';

  @override
  String get sendYourReferralCodeOrAppLinkToFriends =>
      'अपना रेफ़रल कोड या ऐप का लिंक दोस्तों को भेजें।';

  @override
  String get friendSignsUp => 'दोस्त जुड़ता है';

  @override
  String get theyRegisterUsingYourReferralCode =>
      'वे आपके रेफ़रल कोड से रजिस्टर करते हैं।';

  @override
  String get youEarn => 'आप कमाते हैं';

  @override
  String get whenTheyCompleteTheirFirstOrderYouEarn =>
      'जब वे पहला ऑर्डर पूरा करते हैं, आपको मिलते हैं';

  @override
  String get upTo => 'ज़्यादा से ज़्यादा';

  @override
  String get shareNow => 'अभी शेयर करें';

  @override
  String get referAndEarnTitle => 'दोस्तों को बुलाएँ और इनाम पाएँ';

  @override
  String get referAndEarnDescription =>
      'अपने रेफ़रल कोड से दोस्तों को बुलाएँ। जब वे साइन अप करके पहला ऑर्डर करेंगे, आपको इनाम मिलेगा';

  @override
  String get share => 'शेयर करें';

  @override
  String get subCategories => 'सब-कैटेगरी';

  @override
  String get addonGroupRequiredError => 'कृपया कम से कम एक ऑप्शन चुनें';

  @override
  String get editAddOnsTitle => 'ऐड-ऑन बदलें';

  @override
  String get noAddOnsAvailable => 'इस आइटम के लिए कोई ऐड-ऑन नहीं है';

  @override
  String get addOnsLoadError => 'ऐड-ऑन लोड नहीं हो पाए';

  @override
  String get addonsTitle => 'ऐड-ऑन';

  @override
  String get addonHintSelectOneRequired => '1 चुनें (ज़रूरी)';

  @override
  String get addonHintSelectOne => 'कोई भी 1 चुनें';

  @override
  String get addonHintSelectAtLeastOneRequired => 'कम से कम 1 चुनें (ज़रूरी)';

  @override
  String get addonHintSelectAny => 'जो चाहें चुनें';

  @override
  String get addonRequiredBadge => 'ज़रूरी';

  @override
  String get addonUnavailable => 'नहीं मिल रहा';

  @override
  String get yourCustomisations => 'आपकी पसंद';

  @override
  String get addNewCustomisation => 'नई पसंद जोड़ें';

  @override
  String get verify => 'वेरिफ़ाई करें';

  @override
  String get verified => 'वेरिफ़ाई हो गया';

  @override
  String get pleaseVerifyEmailAndMobileBeforePlacingOrder =>
      'ऑर्डर करने से पहले कृपया अपना ईमेल और मोबाइल नंबर वेरिफ़ाई करें।';

  @override
  String get pleaseVerifyMobileBeforePlacingOrder =>
      'ऑर्डर करने से पहले कृपया अपना मोबाइल नंबर वेरिफ़ाई करें।';

  @override
  String get emailVerification => 'ईमेल वेरिफ़िकेशन';

  @override
  String get mobileVerification => 'मोबाइल वेरिफ़िकेशन';

  @override
  String get sendVerificationEmail => 'वेरिफ़िकेशन ईमेल भेजें';

  @override
  String get resendEmail => 'ईमेल दोबारा भेजें';

  @override
  String get checkVerificationStatus => 'वेरिफ़िकेशन देखें';

  @override
  String get verificationLinkSentMessage =>
      'हमने आपके ईमेल पर वेरिफ़िकेशन लिंक भेजा है। वेरिफ़ाई करने के लिए उसे ब्राउज़र में खोलें।';

  @override
  String get verificationEmailSentSuccessfully => 'वेरिफ़िकेशन ईमेल भेज दिया';

  @override
  String get emailIsNowVerified => 'आपका ईमेल वेरिफ़ाई हो गया';

  @override
  String get emailStillNotVerified =>
      'ईमेल अभी वेरिफ़ाई नहीं हुआ। कृपया अपना इनबॉक्स देखें और लिंक खोलें।';

  @override
  String get addEmail => 'ईमेल जोड़ें';

  @override
  String get addMobile => 'मोबाइल नंबर जोड़ें';

  @override
  String get customisable => 'अपनी पसंद से बदल सकते हैं';

  @override
  String get onlyNumbersAllowed => 'सिर्फ़ नंबर डालें';

  @override
  String get verifyYourPhone => 'अपना फ़ोन नंबर वेरिफ़ाई करें';

  @override
  String get weSentVerificationCodeTo => 'हमने वेरिफ़िकेशन कोड भेजा है';

  @override
  String get didntReceiveCode => 'कोड नहीं मिला?';

  @override
  String get resendOtp => 'OTP दोबारा भेजें';

  @override
  String resendInSeconds(int seconds) {
    return '$seconds सेकंड में दोबारा भेजें';
  }

  @override
  String get recommended => 'हमारी सलाह';

  @override
  String get sponsored => 'स्पॉन्सर्ड';

  @override
  String get repeatOrder => 'फिर से ऑर्डर करें';

  @override
  String get orderNote => 'ऑर्डर नोट';

  @override
  String get noteForDeliveryPartner => 'डिलीवरी पार्टनर के लिए नोट';

  @override
  String get needHelpWithOrder => 'इस ऑर्डर में मदद चाहिए?';

  @override
  String get statusPlaced => 'ऑर्डर हो गया';

  @override
  String get statusPartiallyAccepted => 'कुछ आइटम मंज़ूर';

  @override
  String get statusConfirmed => 'पक्का हो गया';

  @override
  String get statusPreparing => 'तैयार हो रहा है';

  @override
  String get statusShipped => 'भेज दिया';

  @override
  String get statusOutForDelivery => 'डिलीवरी के लिए निकला';

  @override
  String get statusDelivered => 'डिलीवर हो गया';

  @override
  String get statusCancelled => 'कैंसल हो गया';

  @override
  String get statusReturned => 'वापस हो गया';

  @override
  String get statusFailed => 'नहीं हो पाया';

  @override
  String get statusReadyForPickup => 'पिकअप के लिए तैयार';

  @override
  String get statusAssigned => 'डिलीवरी पार्टनर मिल गया';

  @override
  String get statusPacked => 'पैक हो गया';

  @override
  String get statusPickedUp => 'पिकअप हो गया';

  @override
  String get heroAwaitingConfirmation => 'दुकान के पक्का करने का इंतज़ार';

  @override
  String get heroReadyForPickup => 'आपका ऑर्डर पिकअप के लिए तैयार है';

  @override
  String get heroAssigned => 'डिलीवरी पार्टनर मिल गया';

  @override
  String get secondaryAssigned => 'डिलीवरी पार्टनर आपका ऑर्डर लेने जा रहा है';

  @override
  String get heroPartiallyAccepted => 'ऑर्डर के कुछ आइटम मंज़ूर हुए';

  @override
  String get heroStorePreparing => 'दुकान आपका ऑर्डर तैयार कर रही है';

  @override
  String heroArrivingBy(String time) {
    return '$time तक पहुँचेगा';
  }

  @override
  String get heroOnTheWay => 'रास्ते में है';

  @override
  String get secondaryReadyForPickup => 'अपना ऑर्डर लेने दुकान पर जाएँ';

  @override
  String get heroPackedReady => 'पैक होकर तैयार';

  @override
  String get secondaryWaitingForRider => 'डिलीवरी पार्टनर के आने का इंतज़ार है';

  @override
  String get heroPickedUp => 'दुकान से पिकअप हो गया';

  @override
  String get heroDeliveredOnTime => 'समय पर डिलीवर हो गया';

  @override
  String get heroDelivered => 'डिलीवर हो गया';

  @override
  String get heroOrderCancelled => 'ऑर्डर कैंसल हो गया';

  @override
  String get heroReturnedAndRefunded => 'वापस हुआ और रिफ़ंड मिल गया';

  @override
  String get heroPaymentFailed => 'पेमेंट नहीं हो पाया';

  @override
  String get heroRunningLate => 'थोड़ी देर हो रही है';

  @override
  String secondaryPlacedAndEta(String placed, String eta) {
    return '$placed को किया · पहुँचेगा $eta';
  }

  @override
  String get secondaryUsuallyAccepted =>
      'आमतौर पर 2 मिनट में मंज़ूर हो जाता है';

  @override
  String secondaryPartialItems(int count) {
    return '$count आइटम नहीं मिले';
  }

  @override
  String itemCountAccepted(int count) {
    return '$count मंज़ूर';
  }

  @override
  String itemCountPreparing(int count) {
    return '$count तैयार हो रहे';
  }

  @override
  String itemCountRejected(int count) {
    return '$count मना';
  }

  @override
  String itemCountPending(int count) {
    return '$count बाकी';
  }

  @override
  String secondaryDistanceAway(String name, String distance, int minutes) {
    return '$name $distance दूर है · ~$minutes मिनट';
  }

  @override
  String secondaryDeliveredOn(String date, String time) {
    return '$date · $time';
  }

  @override
  String secondaryCancelledByYou(String date) {
    return 'आपने कैंसल किया · $date';
  }

  @override
  String secondaryCancelledByStore(String date) {
    return 'दुकान ने कैंसल किया · $date';
  }

  @override
  String secondaryItemsReturned(int count, String date) {
    return '$count आइटम वापस हुए · $date';
  }

  @override
  String secondaryExpectedBy(String time) {
    return '$time तक आने की उम्मीद';
  }

  @override
  String get actionTrackDelivery => 'डिलीवरी ट्रैक करें';

  @override
  String get actionTrackOrder => 'ऑर्डर ट्रैक करें';

  @override
  String get actionCancelOrder => 'ऑर्डर कैंसल करें';

  @override
  String get actionReorder => 'फिर से ऑर्डर करें';

  @override
  String get actionReturn => 'वापस करें';

  @override
  String get actionRetryPayment => 'फिर से पेमेंट करें';

  @override
  String get refundProcessing => 'चल रहा है';

  @override
  String get refundCredited => 'मिल गया';

  @override
  String refundProcessingNote(String amount) {
    return '$amount 1–3 दिन में आपके वॉलेट में आ जाएँगे';
  }

  @override
  String refundCreditedNote(String amount, String date) {
    return '$date को आपके वॉलेट में $amount आ गए';
  }

  @override
  String get refundStatusLabel => 'रिफ़ंड का स्टेटस';

  @override
  String get refundLabel => 'रिफ़ंड';

  @override
  String itemsCount(int count) {
    return '$count आइटम';
  }

  @override
  String viewMoreItems(int count) {
    return '$count और आइटम देखें';
  }

  @override
  String get subtotalLabel => 'कुल (टैक्स/चार्ज से पहले)';

  @override
  String qtyShort(int count) {
    return 'मात्रा $count';
  }

  @override
  String get otpChip => 'OTP';

  @override
  String get ratingExperience => 'अपने अनुभव को रेटिंग दें';

  @override
  String get totalPaid => 'कुल पेमेंट';

  @override
  String get totalLabel => 'कुल';

  @override
  String get deliveredTo => 'यहाँ डिलीवर हुआ';

  @override
  String get deliveryAddress => 'डिलीवरी का पता';

  @override
  String get placedOn => 'ऑर्डर की तारीख';

  @override
  String get invoiceLabel => 'बिल';

  @override
  String get downloadLabel => 'डाउनलोड करें';

  @override
  String get addressTypeHome => 'घर';

  @override
  String get addressTypeWork => 'ऑफ़िस';

  @override
  String get addressTypeOther => 'दूसरा';

  @override
  String get errorLoadingOrder => 'ऑर्डर की जानकारी लोड नहीं हो पाई';

  @override
  String get retryLabel => 'फिर से कोशिश करें';

  @override
  String get waitingForStoreToAccept =>
      'दुकान के ऑर्डर मंज़ूर करने का इंतज़ार है';

  @override
  String get partialOrderAccepted =>
      'कुछ आइटम नहीं मिले। कृपया अपना ऑर्डर देख लें';

  @override
  String get trackingOrder => 'ऑर्डर ट्रैकिंग';

  @override
  String get orderDelivered => 'ऑर्डर डिलीवर हो गया';

  @override
  String get successfullyDelivered => 'डिलीवर हो गया';

  @override
  String get orderDeliveredSuccessfully => 'आपका ऑर्डर डिलीवर हो गया है';

  @override
  String get shortly => 'थोड़ी देर में';

  @override
  String get minutesLabel => 'मिनट';

  @override
  String get destinationLabel => 'पहुँचने की जगह';

  @override
  String get paidLabel => 'पेमेंट हुआ';

  @override
  String hurryOnlyLeft(int count) {
    return 'जल्दी करें! सिर्फ़ $count बचे हैं';
  }

  @override
  String nReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिव्यू',
      one: '1 रिव्यू',
    );
    return '$_temp0';
  }

  @override
  String get checkOutThisProduct => 'यह प्रोडक्ट देखिए!';

  @override
  String get information => 'जानकारी';

  @override
  String get rewards => 'इनाम';

  @override
  String get orderTransaction => 'ऑर्डर के लेन-देन';

  @override
  String get authMessage =>
      'आगे बढ़ने के लिए कृपया लॉगिन करें। इससे आपकी पसंद सेव रहती है और खरीदारी आसान होती है।';

  @override
  String get referralCodeTitle => 'इनवाइट कोड है?';

  @override
  String get referralCodeSubtitle =>
      'इनाम पाने के लिए दोस्त का इनवाइट कोड डालें। चाहें तो इसे छोड़ भी सकते हैं।';

  @override
  String get referralCodeHint => 'रेफ़रल कोड डालें';

  @override
  String get referralCodePrefilledHint =>
      'आपके इनवाइट लिंक से कोड डाल दिया गया';

  @override
  String get applyReferralCode => 'लगाएँ';

  @override
  String get skipReferral => 'छोड़ें';

  @override
  String get referralAppliedSuccess => 'रेफ़रल कोड लग गया';

  @override
  String get referralFailedRetry =>
      'रेफ़रल नहीं लग पाया। कृपया फिर से कोशिश करें।';

  @override
  String get marketCategories => 'मार्केट';

  @override
  String get marketCategoriesDescription => 'अपने पास के मार्केट देखें';

  @override
  String get shopByMarketCategory => 'मार्केट के हिसाब से खरीदें';

  @override
  String get browseMarkets => 'मार्केट देखें';

  @override
  String get storesInThisMarket => 'इस मार्केट की दुकानें';

  @override
  String get noMarketsInYourAreaYet => 'आपके इलाके में अभी कोई मार्केट नहीं';

  @override
  String get noMarketsInYourAreaYetDescription =>
      'हम अभी आपके इलाके में नहीं हैं — दूसरी जगह के मार्केट देखने के लिए लोकेशन बदलें।';

  @override
  String get noMarketCategoriesFound => 'हमें कोई मार्केट नहीं मिला।';

  @override
  String get noStoresInMarket => 'इस मार्केट में अभी कोई दुकान नहीं है।';

  @override
  String storeCountOne(int count) {
    return '$count दुकान';
  }

  @override
  String storeCountOther(int count) {
    return '$count दुकानें';
  }

  @override
  String get addressCopied => 'पता कॉपी हो गया';

  @override
  String get copyAddress => 'पता कॉपी करें';

  @override
  String get pickupAddressNotAvailable => 'पिकअप का पता नहीं मिला';

  @override
  String get pickupOtpLoading => 'पिकअप कोड लोड हो रहा है...';

  @override
  String get pickupOtpFetchFailed => 'पिकअप कोड लोड नहीं हो पाया';

  @override
  String get pickupCallStore => 'दुकान को कॉल करें';

  @override
  String get pickupCallFailed => 'कॉल नहीं लग पाई';

  @override
  String get pickupMapsFailed => 'मैप नहीं खुल पाया';

  @override
  String get fulfillmentSelfPickup => 'सेल्फ पिकअप';

  @override
  String get fulfillmentSelfPickupSubtitle => 'दुकान से खुद ले जाएँ';

  @override
  String get fulfillmentSelfPickupUnavailable => 'अभी सेल्फ पिकअप नहीं हो सकता';

  @override
  String get fulfillmentDeliverySubtitle => 'आपके पते पर आम डिलीवरी';

  @override
  String get pickupOtpTitle => 'पिकअप कोड';

  @override
  String get pickupOtpCopy => 'कॉपी करें';

  @override
  String get pickupOtpCopied => 'कोड कॉपी हो गया';

  @override
  String get pickupAddressCopied => 'पता कॉपी हो गया';

  @override
  String get pickupOpenMaps => 'रास्ता देखें';

  @override
  String get store => 'दुकान';

  @override
  String get pickup => 'पिकअप';

  @override
  String get meraKhata => 'मेरा खाता';

  @override
  String get khataTotalDue => 'कुल उधार';

  @override
  String get khataAdvanceTotal => 'दुकानों के पास एडवांस';

  @override
  String get khataEmpty => 'अभी किसी दुकान पर आपका खाता नहीं है।';

  @override
  String get khataVerifyMobile =>
      'अपना खाता देखने के लिए मोबाइल नंबर वेरिफ़ाई करें।';

  @override
  String get khataYouOwe => 'आपको देना है';

  @override
  String get khataAdvance => 'एडवांस';

  @override
  String get khataSettled => 'हिसाब बराबर';

  @override
  String get khataUdhaar => 'उधार';

  @override
  String get khataPayment => 'पेमेंट';

  @override
  String get khataAdjustment => 'हिसाब में बदलाव';

  @override
  String get khataOpeningBalance => 'शुरुआती बाकी';

  @override
  String get khataNoEntries => 'अभी कोई एंट्री नहीं।';

  @override
  String get khataLoadFailed =>
      'खाता लोड नहीं हुआ। फिर से कोशिश करने के लिए नीचे खींचें।';

  @override
  String khataBalanceAfter(String amount) {
    return 'बाकी $amount';
  }

  @override
  String get deliveryOtpTitle => 'डिलीवरी कोड';

  @override
  String get deliveryOtpHint => 'यह कोड दरवाज़े पर डिलीवरी पार्टनर को बताएँ';

  @override
  String get searchShopsHint => 'दुकान का नाम या टाइप खोजें';

  @override
  String get billTitle => 'बिल';

  @override
  String get billLoadFailed => 'यह बिल नहीं खुल पाया';

  @override
  String get billOrderOnline => 'इस दुकान से ऑनलाइन ऑर्डर करें';

  @override
  String get fulfilmentPickupOnlyNote => 'यह दुकान सिर्फ़ सेल्फ पिकअप देती है';

  @override
  String get selfPickupOnlyTag => 'सिर्फ़ सेल्फ पिकअप';

  @override
  String cartPickupOnlyMixed(String store) {
    return '$store सिर्फ़ सेल्फ पिकअप देती है, और सेल्फ पिकअप में सारे आइटम एक ही दुकान के होने चाहिए। यह ऑर्डर करने के लिए दूसरी दुकानों के आइटम हटाएँ।';
  }

  @override
  String get startNewCartTitle => 'नई कार्ट शुरू करें?';

  @override
  String get pickupOnlyCartConflict =>
      'सिर्फ़ सेल्फ पिकअप वाली दुकान का सामान दूसरी दुकान के सामान के साथ एक कार्ट में नहीं रह सकता। यह आइटम जोड़ने के लिए कार्ट खाली करें।';

  @override
  String get clearCartAndAdd => 'कार्ट खाली करके जोड़ें';

  @override
  String get promoCodesComeLater => 'दुकानें ऑफ़र डालेंगी तो यहाँ दिखेंगे।';

  @override
  String get wishlistAddAllToCart => 'सब कार्ट में डालें';

  @override
  String get wishlistShareList => 'लिस्ट शेयर करें';

  @override
  String get wishlistStopSharing => 'शेयर करना बंद करें';

  @override
  String get wishlistSharingStopped =>
      'शेयर करना बंद हो गया। पुराना लिंक अब नहीं खुलेगा।';

  @override
  String wishlistShareText(String title) {
    return 'AasYou पर मेरी लिस्ट \"$title\" देखें:';
  }

  @override
  String wishlistItemsCount(int count) {
    return '$count आइटम';
  }

  @override
  String wishlistAddedCount(int count) {
    return '$count आइटम कार्ट में डाले गए';
  }

  @override
  String wishlistAlreadyInCartCount(int count) {
    return '$count पहले से कार्ट में हैं';
  }

  @override
  String get wishlistNothingAdded => 'कोई भी आइटम कार्ट में नहीं डाला जा सका।';

  @override
  String get wishlistCouldNotAdd => 'ये नहीं डाले जा सके';

  @override
  String get wishlistGoToCart => 'कार्ट देखें';

  @override
  String get wishlistReasonOutOfStock => 'स्टॉक खत्म';

  @override
  String get wishlistReasonStoreClosed => 'दुकान अभी ऑर्डर नहीं ले रही';

  @override
  String get wishlistReasonNotDeliverable =>
      'दुकान आपकी लोकेशन पर डिलीवरी नहीं करती';

  @override
  String get wishlistReasonCartConflict =>
      'आपकी कार्ट के बाकी सामान के साथ नहीं जा सकता';

  @override
  String get wishlistReasonCartFull => 'आपकी कार्ट भर गई है';

  @override
  String get wishlistReasonChooseVariant => 'ऑप्शन चुनने के लिए प्रोडक्ट खोलें';

  @override
  String get wishlistReasonUnavailable => 'अभी नहीं मिल रहा';

  @override
  String get sharedWishlistTitle => 'शेयर की गई लिस्ट';

  @override
  String get sharedWishlistNote =>
      'यह लिस्ट आपके साथ शेयर की गई है। आप ये आइटम अपनी कार्ट में डाल सकते हैं।';

  @override
  String get sharedWishlistNotFound => 'यह शेयर की गई लिस्ट अब नहीं है।';

  @override
  String get sharedWishlistLoginToAdd =>
      'ये आइटम कार्ट में डालने के लिए लॉगिन करें';

  @override
  String get parcelTrackTitle => 'पार्सल ट्रैकिंग';

  @override
  String parcelSentBy(String store) {
    return '$store ने आपके लिए पार्सल भेजा है';
  }

  @override
  String parcelForStore(String store) {
    return '$store के लिए पार्सल';
  }

  @override
  String get parcelStatusPending => 'राइडर ढूँढ रहे हैं';

  @override
  String get parcelStatusAssigned => 'राइडर पिकअप के लिए जा रहा है';

  @override
  String get parcelStatusPickedUp => 'रास्ते में';

  @override
  String get parcelStatusDelivered => 'डिलीवर हो गया';

  @override
  String get parcelStatusCancelled => 'कैंसल हो गया';

  @override
  String parcelRider(String name) {
    return 'राइडर: $name';
  }

  @override
  String parcelEta(int minutes) {
    return 'लगभग $minutes मिनट में पहुँचेगा';
  }

  @override
  String parcelCodDue(String amount) {
    return 'डिलीवरी पर $amount देना है';
  }

  @override
  String parcelCodPaid(String amount) {
    return '$amount का पेमेंट हो गया';
  }

  @override
  String get parcelLoadFailed =>
      'पार्सल नहीं मिला या अभी लोड नहीं हुआ। लिंक देखकर फिर से कोशिश करें।';

  @override
  String get cmnAdjustPhoto => 'फ़ोटो एडजस्ट करें';

  @override
  String get cmnAdjustProfilePhoto => 'प्रोफ़ाइल फ़ोटो एडजस्ट करें';

  @override
  String get cmnDone => 'हो गया';

  @override
  String get cmnCouldntOpenPhoto =>
      'यह फ़ोटो नहीं खुल पाई — कोई दूसरी फ़ोटो चुनें';

  @override
  String get cmnCropHint =>
      'हिलाने के लिए खींचें, ज़ूम करने के लिए दो उँगलियों से पिंच करें या स्लाइडर चलाएँ।';

  @override
  String get cmnUpdateRequired => 'अपडेट ज़रूरी है';

  @override
  String get cmnUpdateRequiredMessage =>
      'ऐप इस्तेमाल करते रहने के लिए कृपया ऐप अपडेट करें।';

  @override
  String get cmnUpdateAvailableMessage =>
      'ऐप का नया वर्शन आ गया है। क्या आप अपडेट करना चाहते हैं?';

  @override
  String get cmnUnknown => 'अनजान';

  @override
  String get cmnInvalidTab => 'गलत टैब';

  @override
  String get cmnNoValuesAvailable => 'कोई ऑप्शन नहीं है';

  @override
  String get cmnNoCategoriesAvailable => 'कोई कैटेगरी नहीं है';

  @override
  String get cmnNoBrandsAvailable => 'कोई ब्रांड नहीं है';

  @override
  String get cmnFailedToLoadCategories => 'कैटेगरी लोड नहीं हो पाईं';

  @override
  String get cmnFailedToLoadBrands => 'ब्रांड लोड नहीं हो पाए';

  @override
  String get cmnBrands => 'ब्रांड';

  @override
  String cmnPercentOff(int percent) {
    return '$percent% छूट';
  }

  @override
  String get cmnSortBy => 'सॉर्ट करें';

  @override
  String get cmnSortTopRated => 'सबसे ज़्यादा रेटिंग वाले';

  @override
  String get cmnSortBestSeller => 'सबसे ज़्यादा बिकने वाले';

  @override
  String get cmnSortFeatured => 'फ़ीचर्ड';

  @override
  String get cmnJustNow => 'अभी-अभी';

  @override
  String get cmnYesterday => 'कल';

  @override
  String cmnDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन पहले',
      one: '1 दिन पहले',
    );
    return '$_temp0';
  }

  @override
  String cmnHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count घंटे पहले',
      one: '1 घंटा पहले',
    );
    return '$_temp0';
  }

  @override
  String cmnMinutesAgo(int count) {
    return '$count मिनट पहले';
  }

  @override
  String get cmnMaintenanceTitle => 'हम जल्दी ही वापस आएँगे!';

  @override
  String get cmnMaintenanceDescription =>
      'बेहतर सर्विस देने के लिए हमारा सिस्टम अभी मेंटेनेंस में है। हम थोड़ी देर में वापस आ जाएँगे।';

  @override
  String get cmnOfflineDescription =>
      'लगता है आप ऑफ़लाइन हैं। कृपया अपना नेटवर्क जाँचें और फिर से कोशिश करें।';

  @override
  String get cmnStillOffline =>
      'अभी भी ऑफ़लाइन हैं। अपना कनेक्शन जाँचें और फिर से कोशिश करें।';

  @override
  String get cmnChecking => 'जाँच रहे हैं…';

  @override
  String get cmnUnknownStore => 'अनजान दुकान';

  @override
  String get cmnFollow => 'फ़ॉलो करें';

  @override
  String get cmnUnfollow => 'अनफ़ॉलो करें';

  @override
  String get cmnAdBadge => 'ऐड';

  @override
  String get cmnNoAddress => 'पता नहीं है';

  @override
  String cmnCartItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम',
      one: '1 आइटम',
    );
    return '$_temp0';
  }

  @override
  String get cmnDefaultLocation => 'डिफ़ॉल्ट लोकेशन';

  @override
  String get cmnCouldNotClearCart => 'कार्ट खाली नहीं हो पाई';

  @override
  String get cmnFailedToAddItemToCart => 'आइटम कार्ट में नहीं जुड़ पाया';

  @override
  String get cmnMarkets => 'मार्केट';

  @override
  String get cmnDemoModeNotAllowed => 'डेमो मोड में यह काम नहीं हो सकता।';

  @override
  String get cmnDemoModeLocation =>
      'डेमो मोड चालू है। लोकेशन अपने-आप डिफ़ॉल्ट हो जाएगी।';

  @override
  String get cmnMonthJan => 'जनवरी';

  @override
  String get cmnMonthFeb => 'फ़रवरी';

  @override
  String get cmnMonthMar => 'मार्च';

  @override
  String get cmnMonthApr => 'अप्रैल';

  @override
  String get cmnMonthMay => 'मई';

  @override
  String get cmnMonthJun => 'जून';

  @override
  String get cmnMonthJul => 'जुलाई';

  @override
  String get cmnMonthAug => 'अगस्त';

  @override
  String get cmnMonthSep => 'सितंबर';

  @override
  String get cmnMonthOct => 'अक्टूबर';

  @override
  String get cmnMonthNov => 'नवंबर';

  @override
  String get cmnMonthDec => 'दिसंबर';

  @override
  String get cmnReturnRequested => 'रिटर्न की रिक्वेस्ट भेज दी गई है';

  @override
  String get cmnReturnPickupScheduled =>
      'पिकअप तय हो गया! डिलीवरी पार्टनर जल्दी ही आपको कॉल करेगा';

  @override
  String get cmnReturnPartnerOnTheWay =>
      'डिलीवरी पार्टनर आपका रिटर्न लेने के लिए निकल चुका है';

  @override
  String get cmnReturnPickedUp => 'आपका रिटर्न उठा लिया गया है';

  @override
  String get cmnReturnPickupFailed =>
      'पिकअप नहीं हो पाया। जल्दी ही दोबारा तय किया जाएगा';

  @override
  String get cmnReturnApprovedWaiting =>
      'रिटर्न मंज़ूर हो गया! पिकअप तय होने का इंतज़ार है';

  @override
  String get cmnReturnCollected =>
      'रिटर्न ले लिया गया है और वेयरहाउस जा रहा है';

  @override
  String get cmnReturnReceivedWarehouse =>
      'वेयरहाउस में रिटर्न मिल गया है। आपका रिफ़ंड प्रोसेस हो रहा है...';

  @override
  String cmnReturnRefunded(String amount) {
    return '₹$amount रिफ़ंड हो गया!';
  }

  @override
  String get cmnReturnRejected => 'दुकानदार ने रिटर्न रिक्वेस्ट मना कर दी';

  @override
  String get cmnReturnCancelled => 'रिटर्न रिक्वेस्ट कैंसल हो गई है।';

  @override
  String get cmnReturnReceivedBySeller => 'दुकानदार को मिल गया';

  @override
  String get cmnCompleted => 'पूरा हुआ';

  @override
  String get cmnReturnInProgress => 'रिटर्न चल रहा है';

  @override
  String get cmnCouldNotLaunchDialer => 'डायलर नहीं खुल पाया';

  @override
  String get cmnServerNotResponding =>
      'कुछ गड़बड़ हो गई, सर्वर जवाब नहीं दे रहा';

  @override
  String get cmnServerError => 'सर्वर में गड़बड़ है';

  @override
  String cmnServerErrorWithMessage(String message) {
    return 'सर्वर में गड़बड़: $message';
  }

  @override
  String get cmnDownloadedFileEmpty =>
      'डाउनलोड की गई फ़ाइल खाली है या मिली नहीं';

  @override
  String get cmnServerReturnedHtml =>
      'सर्वर ने PDF की जगह HTML भेजा। लॉगिन या लिंक जाँचें।';

  @override
  String get cmnNotifChannelName => 'कस्टम साउंड नोटिफ़िकेशन';

  @override
  String get cmnNotifChannelDescription =>
      'ऑर्डर और अपडेट के लिए कस्टम साउंड वाले नोटिफ़िकेशन';

  @override
  String get cmnNoTitle => 'कोई टाइटल नहीं';

  @override
  String get cmnNoBody => 'कोई मैसेज नहीं';

  @override
  String cmnSampleAddress(String lat, String lng) {
    return 'नमूना पता, $lat, $lng';
  }

  @override
  String get cmnAddressUpdated => 'पता अपडेट हो गया';

  @override
  String get cmnFailedToUpdateAddress => 'पता अपडेट नहीं हो पाया';

  @override
  String get cmnFailedToRemoveAddress => 'पता हट नहीं पाया';

  @override
  String get cmnFailedToAddAddress => 'पता जुड़ नहीं पाया';

  @override
  String get cmnFailedToGetAddressList => 'पतों की लिस्ट लोड नहीं हो पाई';

  @override
  String get cmnFailedToRemoveItemFromCart => 'आइटम कार्ट से हट नहीं पाया';

  @override
  String get cmnFailedToCheckDeliveryZone => 'डिलीवरी ज़ोन चेक नहीं हो पाया';

  @override
  String get cmnNoNotifications => 'कोई नोटिफ़िकेशन नहीं';

  @override
  String get cmnAllCaughtUp => 'आपने सब देख लिया! नए अपडेट के लिए बाद में आएँ।';

  @override
  String get cmnNotification => 'नोटिफ़िकेशन';

  @override
  String get cmnFailedToFetchNotifications => 'नोटिफ़िकेशन लोड नहीं हो पाए';

  @override
  String get cmnFailedToMarkAsRead => 'पढ़ा हुआ मार्क नहीं हो पाया';

  @override
  String get cmnFailedToMarkAllAsRead => 'सब पढ़ा हुआ मार्क नहीं हो पाया';

  @override
  String cmnNotifItemReturn(String id, String status) {
    return 'आइटम #$id • स्टेटस: $status';
  }

  @override
  String cmnNotifSettlementSettled(String reference, String settledAt) {
    return 'रेफ़रेंस: $reference • सेटल हुआ: $settledAt';
  }

  @override
  String cmnNotifWalletTransaction(String id, String type, String status) {
    return 'ट्रांज़ैक्शन #$id • टाइप: $type • स्टेटस: $status';
  }

  @override
  String cmnNotifStatement(String id, String type) {
    return 'स्टेटमेंट #$id • टाइप: $type';
  }

  @override
  String cmnNotifWithdrawalRequest(String id, String status) {
    return 'रिक्वेस्ट #$id • स्टेटस: $status';
  }

  @override
  String get cmnWishlistAddFailed => 'विशलिस्ट में नहीं जुड़ पाया';

  @override
  String get cmnWishlistUpdateFailed => 'अपडेट नहीं हो पाया';

  @override
  String get cmnWishlistDeleteFailed => 'डिलीट नहीं हो पाया';

  @override
  String get cmnWishlistRemoveFailed => 'हट नहीं पाया';

  @override
  String get cmnProductRemovedFromWishlist =>
      'प्रोडक्ट विशलिस्ट से हटा दिया गया';

  @override
  String get cmnUnnamedWishlist => 'बिना नाम की विशलिस्ट';

  @override
  String get cmnUpdateWishlistName => 'अपनी विशलिस्ट का नाम बदलें';

  @override
  String get cmnWishlistDeleteWarning =>
      'इसे पूरा करने की ज़िम्मेदारी आपकी होगी।';

  @override
  String get cmnStatusActive => 'चालू';

  @override
  String get cmnStatusInactive => 'बंद';

  @override
  String get cmnZoneCenter => 'ज़ोन का सेंटर';

  @override
  String get cmnZoneCenterPoint => 'डिलीवरी ज़ोन का सेंटर पॉइंट';

  @override
  String get cmnFailedToFetchZoneDetail => 'ज़ोन की जानकारी लोड नहीं हो पाई';

  @override
  String cmnMinutesValue(String value) {
    return '$value मिनट';
  }

  @override
  String get cmnNoReferralCode => 'कोई कोड नहीं';

  @override
  String cmnReferralShareMessage(String code, String appName, String link) {
    return 'अरे! $appName जॉइन करने के लिए मेरा रेफ़रल कोड *$code* इस्तेमाल करें।\n\nअभी डाउनलोड करें: $link';
  }

  @override
  String get cmnOurApp => 'हमारा ऐप';

  @override
  String get cmnShareReferralTitle => 'रेफ़रल कोड शेयर करें';

  @override
  String get cmnContentComingSoon => 'कंटेंट जल्द आएगा';

  @override
  String get cmnUpdatingThisPage =>
      'हम यह पेज अपडेट कर रहे हैं। कृपया बाद में देखें।';

  @override
  String get cmnSupportRequestSubject => 'सपोर्ट रिक्वेस्ट';

  @override
  String get cmnNoName => 'नाम नहीं है';

  @override
  String get cmnNoEmail => 'ईमेल नहीं है';

  @override
  String get cmnFailedToGetUserProfile => 'प्रोफ़ाइल लोड नहीं हो पाई';

  @override
  String get cmnFailedToSendVerificationEmail =>
      'वेरिफ़िकेशन ईमेल नहीं भेजा जा सका';

  @override
  String get authLoginSuccessful => 'लॉगिन हो गया';

  @override
  String get authLoginFailed => 'लॉगिन नहीं हो पाया';

  @override
  String get authRegisterSuccessful => 'रजिस्ट्रेशन हो गया';

  @override
  String get authRegisterFailed => 'रजिस्ट्रेशन नहीं हो पाया';

  @override
  String get authMobileAlreadyRegistered =>
      'यह मोबाइल नंबर पहले से रजिस्टर है। कृपया दूसरा नंबर डालें या लॉगिन करें।';

  @override
  String get authVerificationFailed => 'वेरिफ़िकेशन नहीं हो पाया';

  @override
  String get authVerificationFailedTryAgain =>
      'वेरिफ़िकेशन नहीं हो पाया। कृपया फिर से कोशिश करें।';

  @override
  String get authOtpIncorrect =>
      'डाला गया OTP गलत है। कृपया फिर से कोशिश करें।';

  @override
  String get authOtpExpired => 'OTP का समय खत्म हो गया। कृपया नया OTP मँगाएँ।';

  @override
  String get authSessionInvalid =>
      'यह वेरिफ़िकेशन अब काम नहीं करेगा। कृपया नया OTP मँगाएँ।';

  @override
  String get authNetworkError =>
      'नेटवर्क में दिक्कत है। कृपया अपना इंटरनेट देखें।';

  @override
  String get authTooManyRequestsMinutes =>
      'बहुत बार कोशिश हो गई। कुछ मिनट बाद फिर से कोशिश करें।';

  @override
  String get authTooManyRequestsLater =>
      'बहुत बार कोशिश हो गई। कृपया बाद में कोशिश करें।';

  @override
  String get authPhoneFormatInvalid => 'फ़ोन नंबर सही नहीं है।';

  @override
  String get authPhoneFormatIncorrect =>
      'फ़ोन नंबर सही नहीं है। कृपया देश के कोड के साथ सही नंबर डालें।';

  @override
  String get authUnableToSendOtp =>
      'अभी OTP नहीं भेज पाए। कृपया फिर से कोशिश करें।';

  @override
  String get authPhoneAuthDisabled => 'फ़ोन नंबर से लॉगिन अभी चालू नहीं है।';

  @override
  String get authSmsQuotaExceeded =>
      'आज के SMS की लिमिट पूरी हो गई। कृपया कल कोशिश करें।';

  @override
  String get authSocialLoginFailed => 'लॉगिन नहीं हो पाया';

  @override
  String get authTruecallerFailedUseOtp =>
      'Truecaller से लॉगिन नहीं हो पाया। कृपया OTP से लॉगिन करें।';

  @override
  String get authOpeningTruecaller => 'Truecaller खुल रहा है…';

  @override
  String get authContinueWithTruecaller => 'Truecaller से आगे बढ़ें';

  @override
  String authContinueAsGuest(String guest) {
    return '$guest बनकर आगे बढ़ें';
  }

  @override
  String get authGuest => 'गेस्ट';

  @override
  String get authBecomeSeller => 'अपनी दुकान जोड़ें';

  @override
  String get authTagline => 'मार्केट से डायरेक्ट, आपके घर तक';

  @override
  String get authResetLinkSent => 'पासवर्ड बदलने का लिंक आपके ईमेल पर भेज दिया';

  @override
  String get authUserNotFoundEmail => 'इस ईमेल से कोई अकाउंट नहीं मिला।';

  @override
  String get authResetLinkFailed => 'लिंक नहीं भेज पाए';

  @override
  String get authForgotPasswordDescription =>
      'चिंता न करें! अपना ईमेल डालें, हम पासवर्ड बदलने का तरीका भेज देंगे।';

  @override
  String get authSending => 'भेज रहे हैं...';

  @override
  String get authSendResetLink => 'रीसेट लिंक भेजें';

  @override
  String get introAllInOneTitle => 'सब कुछ एक ही ऐप में';

  @override
  String get introAllInOneBody =>
      'इलेक्ट्रॉनिक्स, फ़ैशन, मंडी, मॉल, बेकरी और बिल्डिंग मटीरियल — सब लोकल दुकानें एक जगह।';

  @override
  String get introFastTitle => 'आपके इलाके तक, बहुत जल्दी';

  @override
  String get introFastBody =>
      'सिर्फ़ पास की दुकानें दिखेंगी — आपके पते पर सबसे जल्दी डिलीवरी।';

  @override
  String get introLoginTitle => '10 सेकंड में लॉगिन';

  @override
  String get introLoginBody =>
      'फ़ोन नंबर डालें, OTP डालें, बस हो गया। अकाउंट नहीं है? अपने-आप बन जाएगा।';

  @override
  String get langPickerTitle => 'अपनी भाषा चुनें';

  @override
  String get langPickerSubtitle =>
      'इसे कभी भी अकाउंट > भाषा में जाकर बदल सकते हैं।';

  @override
  String get langContinue => 'आगे बढ़ें';

  @override
  String get ordStatusPending => 'पेंडिंग';

  @override
  String get ordStatusAwaitingStoreResponse => 'दुकान के जवाब का इंतज़ार';

  @override
  String get ordStatusAccepted => 'मंज़ूर हो गया';

  @override
  String get ordStatusRejected => 'मना कर दिया';

  @override
  String get ordStatusPreparing => 'तैयार हो रहा है';

  @override
  String get ordStatusCollected => 'ले लिया गया';

  @override
  String get ordStatusReturned => 'रिटर्न हो गया';

  @override
  String get ordStatusRefunded => 'रिफ़ंड हो गया';

  @override
  String get ordStatusCancelled => 'कैंसल हो गया';

  @override
  String get ordStatusPlaced => 'ऑर्डर हो गया';

  @override
  String get ordStatusPartiallyAccepted => 'कुछ आइटम मंज़ूर हुए';

  @override
  String get ordStatusConfirmed => 'कन्फ़र्म हो गया';

  @override
  String get ordStatusPacked => 'पैक हो गया';

  @override
  String get ordStatusReadyForPickup => 'पिकअप के लिए तैयार';

  @override
  String get ordStatusPickedUp => 'पिकअप हो गया';

  @override
  String get ordStatusAssigned => 'डिलीवरी पार्टनर मिल गया';

  @override
  String get ordStatusShipped => 'भेज दिया गया';

  @override
  String get ordStatusOutForDelivery => 'डिलीवरी के लिए निकल चुका है';

  @override
  String get ordStatusRejectedBySeller => 'दुकान ने मना किया';

  @override
  String get ordStatusAcceptedBySeller => 'दुकान ने मंज़ूर किया';

  @override
  String get ordDateLast30Minutes => 'पिछले 30 मिनट';

  @override
  String get ordDateLast1Hour => 'पिछला 1 घंटा';

  @override
  String get ordDateLast5Hours => 'पिछले 5 घंटे';

  @override
  String get ordDateLast1Day => 'पिछला 1 दिन';

  @override
  String get ordDateLast7Days => 'पिछले 7 दिन';

  @override
  String get ordDateLast30Days => 'पिछले 30 दिन';

  @override
  String get ordDateLast365Days => 'पिछले 365 दिन';

  @override
  String get ordBilling => 'बिलिंग';

  @override
  String get ordBillingOnline => 'ऑनलाइन';

  @override
  String get ordBillingOffline => 'ऑफ़लाइन';

  @override
  String get ordBillingKhata => 'खाता';

  @override
  String get ordClearAll => 'सब हटाएँ';

  @override
  String get ordDateRange => 'तारीख़ की रेंज';

  @override
  String get ordSortBy => 'सॉर्ट करें';

  @override
  String get ordPayKhataStore => 'खाता (उधार) · दुकान';

  @override
  String get ordPayCashStore => 'कैश · दुकान';

  @override
  String get ordPayUpiStore => 'UPI · दुकान';

  @override
  String get ordPayStoreBilling => 'दुकान का बिल';

  @override
  String get ordUnknownStore => 'अनजान दुकान';

  @override
  String get ordUnknownProduct => 'अनजान प्रोडक्ट';

  @override
  String ordProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रोडक्ट',
      one: '1 प्रोडक्ट',
    );
    return '$_temp0';
  }

  @override
  String ordRejectionReason(String reason) {
    return 'वजह: $reason';
  }

  @override
  String ordAttachmentsCount(int count) {
    return 'अटैचमेंट ($count)';
  }

  @override
  String get ordFileTypeImage => 'फ़ोटो';

  @override
  String get ordFileTypeFile => 'फ़ाइल';

  @override
  String ordDeliveryToType(String type) {
    return '$type पर डिलीवरी';
  }

  @override
  String get ordDeliveredThankYou =>
      'आपका ऑर्डर डिलीवर हो गया है। हमें चुनने के लिए धन्यवाद!';

  @override
  String get ordDeliveryPartnerWillBeAssigned =>
      'आपका ऑर्डर पैक होते ही हम डिलीवरी पार्टनर लगा देंगे';

  @override
  String get ordTrackYourOrder => 'अपना ऑर्डर ट्रैक करें';

  @override
  String get ordProductUnavailable =>
      'यह प्रोडक्ट अब नहीं मिल रहा या हटा दिया गया है।';

  @override
  String ordImageRulesNote(int max, String formats, String size) {
    return '• ज़्यादा से ज़्यादा $max फ़ोटो • $formats • हर फ़ोटो $size तक';
  }

  @override
  String get ordReturnDeadlinePassed =>
      'इस आइटम की रिटर्न की आख़िरी तारीख़ निकल चुकी है।';

  @override
  String ordReturnDeadlineCrossed(String date) {
    return 'रिटर्न की आख़िरी तारीख़ $date को निकल गई।';
  }

  @override
  String get ordCopyOrderId => 'ऑर्डर ID कॉपी करें';

  @override
  String get ordReviewImages => 'रिव्यू की फ़ोटो';

  @override
  String get ordDeliveryHero => 'डिलीवरी हीरो';

  @override
  String get ordSearchTransactionsHint => 'ऑर्डर ID या पेमेंट ID से खोजें...';

  @override
  String get ordDateAndTime => 'तारीख़ और समय';

  @override
  String get ordPaymentId => 'पेमेंट ID';

  @override
  String get ordCopy => 'कॉपी करें';

  @override
  String get ordPaymentPending => 'पेमेंट बाकी है';

  @override
  String get ordPaymentReceived => 'पेमेंट मिल गया';

  @override
  String get ordPaymentAttempted => 'पेमेंट की कोशिश हुई';

  @override
  String ordOrderNumber(String id) {
    return 'ऑर्डर #$id';
  }

  @override
  String ordTodayAt(String time) {
    return 'आज, $time';
  }

  @override
  String ordYesterdayAt(String time) {
    return 'कल, $time';
  }

  @override
  String get ordUnknown => 'अनजान';

  @override
  String get ordPayMethodCard => 'कार्ड';

  @override
  String get ordPayStatusSuccess => 'हो गया';

  @override
  String get ordPayStatusCompleted => 'पूरा हुआ';

  @override
  String get ordJustNow => 'अभी-अभी';

  @override
  String get ordYesterday => 'कल';

  @override
  String ordMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मिनट पहले',
      one: '1 मिनट पहले',
    );
    return '$_temp0';
  }

  @override
  String ordHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count घंटे पहले',
      one: '1 घंटा पहले',
    );
    return '$_temp0';
  }

  @override
  String ordDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन पहले',
      one: '1 दिन पहले',
    );
    return '$_temp0';
  }

  @override
  String ordWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count हफ़्ते पहले',
      one: '1 हफ़्ता पहले',
    );
    return '$_temp0';
  }

  @override
  String get ordWalletTransaction => 'वॉलेट ट्रांज़ैक्शन';

  @override
  String get ordPaymentOptions => 'पेमेंट के तरीके';

  @override
  String get ordPaymentCompletedSuccessfully => 'पेमेंट हो गया';

  @override
  String get ordPaymentFailedTryAgain =>
      'पेमेंट नहीं हो पाया। फिर से कोशिश करें।';

  @override
  String ordUnexpectedError(String error) {
    return 'कुछ गड़बड़ हो गई: $error';
  }

  @override
  String get ordPaymentMethodNotSupported => 'यह पेमेंट तरीका अभी चालू नहीं है';

  @override
  String ordPaymentFailedWithError(String error) {
    return 'पेमेंट नहीं हो पाया: $error';
  }

  @override
  String get ordRazorpayIntegrationPending => 'Razorpay अभी चालू नहीं है';

  @override
  String ordRazorpayPaymentFailed(String error) {
    return 'Razorpay पेमेंट नहीं हो पाया: $error';
  }

  @override
  String get ordPaymentCancelledExternalWallet =>
      'पेमेंट कैंसल हो गया - बाहरी वॉलेट चुना गया';

  @override
  String get ordStripeNotConfigured => 'Stripe अभी सेट नहीं है';

  @override
  String get ordPaystackNotConfigured => 'Paystack अभी सेट नहीं है';

  @override
  String get ordInvalidPaymentResponse => 'पेमेंट का जवाब सही नहीं है';

  @override
  String get ordPaymentCancelled => 'पेमेंट कैंसल हो गया';

  @override
  String get ordFailedToCreateOrder => 'ऑर्डर नहीं बन पाया';

  @override
  String get ordAccessCodeNotReceived => 'सर्वर से एक्सेस कोड नहीं मिला';

  @override
  String ordPaystackPaymentFailed(String error) {
    return 'Paystack पेमेंट नहीं हो पाया: $error';
  }

  @override
  String get ordFailedToAddFeedback => 'फ़ीडबैक नहीं जुड़ पाया';

  @override
  String get ordFailedToUpdateFeedback => 'फ़ीडबैक अपडेट नहीं हो पाया';

  @override
  String get ordFailedToDeleteFeedback => 'फ़ीडबैक हटाया नहीं जा सका';

  @override
  String get ordUnknownError => 'कुछ गड़बड़ हो गई';

  @override
  String get shopSyncingCart => 'आपकी कार्ट सिंक हो रही है...';

  @override
  String get shopItem => 'आइटम';

  @override
  String shopAttachmentRequiredFor(String products) {
    return 'इनके लिए अटैचमेंट ज़रूरी है:\n$products\nकृपया ज़रूरी फ़ाइल जोड़ें।';
  }

  @override
  String get shopSelectDeliveryAddress => 'डिलीवरी का पता चुनें';

  @override
  String get shopNoPhone => 'फ़ोन नंबर नहीं है';

  @override
  String get shopFailedToLoadAddresses => 'पते लोड नहीं हो पाए';

  @override
  String get shopNoAddressesFound => 'कोई पता नहीं मिला';

  @override
  String get shopAddNewAddressToContinue => 'आगे बढ़ने के लिए नया पता जोड़ें';

  @override
  String shopDiscountPercentOff(String amount) {
    return '$amount% छूट';
  }

  @override
  String shopDiscountCashback(String amount) {
    return '$amount कैशबैक';
  }

  @override
  String shopDiscountInstant(String amount) {
    return '$amount इंस्टेंट छूट';
  }

  @override
  String shopDiscountOff(String amount) {
    return '$amount छूट';
  }

  @override
  String get shopApplied => 'लग गया';

  @override
  String get shopFastestOption => 'सबसे तेज़ विकल्प';

  @override
  String get shopCurrentlyClosed => 'अभी बंद है';

  @override
  String shopProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रोडक्ट',
      one: '1 प्रोडक्ट',
    );
    return '$_temp0';
  }

  @override
  String get shopAttachments => 'अटैचमेंट';

  @override
  String get shopAddMoreAttachments => 'और अटैचमेंट जोड़ें';

  @override
  String get shopViewAttachment => 'अटैचमेंट देखें';

  @override
  String get shopAddAttachment => 'अटैचमेंट जोड़ें';

  @override
  String get shopChooseFileType => 'अपलोड करने के लिए फ़ाइल का टाइप चुनें';

  @override
  String get shopCouldNotGetFilePath => 'फ़ाइल का पाथ नहीं मिल पाया';

  @override
  String get shopUnknownStore => 'अनजान दुकान';

  @override
  String get shopGstInvoiceBusiness => 'GST बिल (बिज़नेस खरीद के लिए)';

  @override
  String get shopGstinHint => 'GSTIN (जैसे 22AAAAA0000A1Z5)';

  @override
  String get shopBusinessNameHint => 'बिज़नेस / कानूनी नाम (GSTIN के अनुसार)';

  @override
  String get shopInvalidGstin => '15 अक्षर का सही GSTIN डालें।';

  @override
  String get shopAddOrderNote => 'ऑर्डर नोट जोड़ें';

  @override
  String get shopOrderNoteHelp =>
      'दुकान के लिए कोई खास बात (जैसे डिलीवरी का समय, नाज़ुक सामान, आदि)';

  @override
  String get shopNotDeliverableHere => 'इस लोकेशन पर डिलीवरी नहीं हो सकती।';

  @override
  String shopItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम',
      one: '1 आइटम',
    );
    return '$_temp0';
  }

  @override
  String get shopUnknownProduct => 'अनजान प्रोडक्ट';

  @override
  String get shopUseWalletBalance => 'वॉलेट बैलेंस इस्तेमाल करें';

  @override
  String get shopAvailableBalance => 'उपलब्ध बैलेंस';

  @override
  String get shopWalletAmountUsed => 'इस्तेमाल हुआ वॉलेट बैलेंस';

  @override
  String get shopRemainingWalletBalance => 'वॉलेट में बचा बैलेंस';

  @override
  String get shopInsufficientWalletBalance => 'वॉलेट में बैलेंस कम है';

  @override
  String get shopPickupOnlyNotAdded =>
      'कुछ आइटम नहीं जुड़े: जो दुकान सिर्फ़ सेल्फ पिकअप देती है, उसका कार्ट दूसरी दुकान के साथ नहीं चल सकता।';

  @override
  String get shopFailedToGetCurrentLocation => 'मौजूदा लोकेशन नहीं मिल पाई';

  @override
  String get shopNoResultFound => 'कुछ नहीं मिला';

  @override
  String get shopLocationDataNotAvailable => 'लोकेशन की जानकारी नहीं मिली';

  @override
  String shopFailedToFetchLocationDetails(int code) {
    return 'लोकेशन की जानकारी लोड नहीं हो पाई (HTTP $code)';
  }

  @override
  String shopErrorFetchingDetails(String error) {
    return 'जानकारी लोड करने में गड़बड़ हुई: $error';
  }

  @override
  String get shopQuickAccess => 'क्विक एक्सेस';

  @override
  String get shopOpen => 'खुला है';

  @override
  String get shopOpenNow => 'अभी खुला है';

  @override
  String get shopMarketsNearYou => 'आपके पास के मार्केट';

  @override
  String get shopDiscoverMarketsNearLocation =>
      'अपनी लोकेशन के पास के मार्केट देखें';

  @override
  String get shopFollowedShops => 'फ़ॉलो की हुई दुकानें';

  @override
  String shopSearchTermHint(String term) {
    return '\"$term\" खोजें';
  }

  @override
  String get shopFailedToSubmitFeedback => 'फ़ीडबैक भेजा नहीं जा सका';

  @override
  String get shopFailedToUpdateFeedback => 'फ़ीडबैक बदला नहीं जा सका';

  @override
  String get shopFailedToDeleteFeedback => 'फ़ीडबैक हटाया नहीं जा सका';

  @override
  String get shopCustomer => 'ग्राहक';

  @override
  String get shopProductsPlus120 => '120+ प्रोडक्ट';

  @override
  String shopRatingWithReviews(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिव्यू',
      one: '1 रिव्यू',
    );
    return '$rating ($_temp0)';
  }

  @override
  String shopRatingDotReviews(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिव्यू',
      one: '1 रिव्यू',
    );
    return '$rating  •  $_temp0';
  }

  @override
  String shopShareStoreText(String storeName, String url) {
    return '$storeName को AasYou पर देखें — $url';
  }

  @override
  String get shopDirections => 'रास्ता देखें';

  @override
  String get shopCall => 'कॉल करें';

  @override
  String get shopFilter => 'फ़िल्टर';

  @override
  String get shopFollow => 'फ़ॉलो करें';

  @override
  String get shopFollowing => 'फ़ॉलो कर रहे हैं';

  @override
  String get shopReviewsLoadFailed =>
      'रिव्यू लोड नहीं हो पाए, थोड़ी देर बाद देखें।';

  @override
  String get shopNoAddress => 'पता नहीं है';

  @override
  String get shopShareProduct => 'प्रोडक्ट शेयर करें';

  @override
  String get shopKeyFeatures => 'खास बातें';

  @override
  String get shopSeller => 'सेलर';

  @override
  String get shopFeature => 'खासियत';

  @override
  String get shopVideo => 'वीडियो';

  @override
  String shopPercentOff(String percent) {
    return '$percent% छूट';
  }

  @override
  String shopUnitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count यूनिट',
      one: '1 यूनिट',
    );
    return '$_temp0';
  }

  @override
  String shopItemsText(String count) {
    return '$count आइटम';
  }

  @override
  String get shopRecentlyViewed => 'हाल में देखे गए';

  @override
  String get a11yIncreaseQuantity => 'मात्रा बढ़ाएं';

  @override
  String get a11yDecreaseQuantity => 'मात्रा घटाएं';

  @override
  String get a11yShowPassword => 'पासवर्ड दिखाएं';

  @override
  String get a11yHidePassword => 'पासवर्ड छिपाएं';

  @override
  String get a11yVoiceSearch => 'बोलकर खोजें';

  @override
  String get a11yCallDeliveryPartner => 'डिलीवरी पार्टनर को कॉल करें';

  @override
  String get a11yClearText => 'टेक्स्ट मिटाएं';

  @override
  String get a11yVeg => 'शाकाहारी';

  @override
  String get a11yNonVeg => 'मांसाहारी';

  @override
  String a11yAddToWishlist(String wishlistName) {
    return '$wishlistName में जोड़ें';
  }

  @override
  String a11yRemoveFromWishlist(String wishlistName) {
    return '$wishlistName से हटाएं';
  }

  @override
  String get dsViewAll => 'सभी देखें';

  @override
  String get dsBack => 'वापस';

  @override
  String get dsMoreOptions => 'और विकल्प';

  @override
  String get dsRemove => 'हटाएं';

  @override
  String get dsRequired => 'ज़रूरी';

  @override
  String get dsSelectOption => 'एक विकल्प चुनें';

  @override
  String get dsUpload => 'अपलोड करें';

  @override
  String get dsUnread => 'बिना पढ़ा';

  @override
  String dsAddToCart(String name) {
    return '$name कार्ट में जोड़ें';
  }

  @override
  String dsInCart(int count) {
    return 'कार्ट में $count';
  }

  @override
  String dsPercentOff(int percent) {
    return '$percent% छूट';
  }

  @override
  String dsPriceA11y(String price, String mrp) {
    return 'कीमत $price, एमआरपी $mrp';
  }

  @override
  String dsItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सामान',
      one: '1 सामान',
    );
    return '$_temp0';
  }

  @override
  String get dsViewCart => 'कार्ट देखें';

  @override
  String dsYouSave(String amount) {
    return 'आपकी बचत $amount';
  }

  @override
  String dsDistanceKm(String distance) {
    return '$distance कि.मी.';
  }

  @override
  String get dsOpenNow => 'खुला है';

  @override
  String dsRatingA11y(String rating) {
    return '5 में से $rating रेटिंग';
  }

  @override
  String dsDeliveryIn(String minutes) {
    return '$minutes मिनट में डिलीवरी';
  }

  @override
  String get dsStepDone => 'पूरा हुआ';

  @override
  String get dsStepNow => 'चल रहा है';

  @override
  String get dsStepPending => 'बाकी है';

  @override
  String dsVariantOptions(int count) {
    return '$count विकल्प';
  }

  @override
  String get dsShopByCategory => 'कैटेगरी से खरीदें';

  @override
  String get dsStoresNearYou => 'आपके पास की दुकानें';

  @override
  String get dsBillTotal => 'बिल का कुल';

  @override
  String get dsItemsTotal => 'सामान का कुल';

  @override
  String get dsProceedToPay => 'भुगतान करें';

  @override
  String dsSoldBy(String store) {
    return '$store द्वारा बेचा गया';
  }

  @override
  String get cartAddMoreItems => 'और सामान जोड़ें';

  @override
  String get pdpAddToCart => 'कार्ट में जोड़ें';

  @override
  String pdpRatingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रेटिंग',
      one: '1 रेटिंग',
    );
    return '$_temp0';
  }

  @override
  String get pdpSoldByCaption => 'विक्रेता';

  @override
  String pdpPhotoOf(int current, int total) {
    return 'फोटो $current / $total';
  }

  @override
  String get acctSignInHint =>
      'अपने ऑर्डर, वॉलेट और बहुत कुछ देखने के लिए लॉग इन करें';

  @override
  String get acctGroupShopping => 'खरीदारी और भुगतान';

  @override
  String get acctGroupPreferences => 'पसंद';

  @override
  String get acctGroupHelp => 'मदद और नीतियाँ';

  @override
  String get acctWalletSub => 'बैलेंस और पैसे जोड़ें';

  @override
  String get acctReferSub => 'दोस्तों को बुलाएँ और इनाम पाएँ';

  @override
  String get acctOrderTxnSub => 'आपके ऑर्डर के भुगतान';

  @override
  String get acctSupportSub => 'हमें कॉल या ईमेल करें';

  @override
  String get acctRefreshBalance => 'बैलेंस रिफ्रेश करें';

  @override
  String get acctWalletBalanceHint =>
      'ऑर्डर के भुगतान में बैलेंस इस्तेमाल करें';

  @override
  String get acctQuickAmounts => 'जल्दी राशि चुनें';

  @override
  String acctCouponSaveFlat(String amount) {
    return '$amount बचाएँ';
  }

  @override
  String acctCouponPercentOff(String percent) {
    return '$percent% की छूट';
  }

  @override
  String acctCouponPercentUpTo(String percent, String amount) {
    return '$percent% की छूट, अधिकतम $amount';
  }

  @override
  String acctCouponMinOrder(String amount) {
    return 'न्यूनतम ऑर्डर $amount';
  }

  @override
  String acctCouponValidTill(String date) {
    return '$date तक मान्य';
  }

  @override
  String get acctCopyCode => 'कोड कॉपी करें';

  @override
  String get acctReferFriendsJoined => 'जुड़े दोस्त';

  @override
  String get acctReferTotalEarned => 'आपकी कमाई';

  @override
  String get acctReferYourCode => 'आपका रेफरल कोड';

  @override
  String get acctPaymentSelectHint => 'भुगतान का तरीका चुनें';

  @override
  String get acctPaymentAddMoneyFor => 'वॉलेट में जोड़ रहे हैं';

  @override
  String get b6LoginSellerHint => 'दुकान है? AasYou पर बेचें';

  @override
  String get b6LoginTerms =>
      'आगे बढ़ने पर आप हमारी नियम व शर्तें और प्राइवेसी पॉलिसी मानते हैं।';

  @override
  String get b6IntroShopsTitle => 'अपने पास की दुकानों से खरीदें';

  @override
  String get b6IntroShopsBody =>
      'किराना, ताज़ा सामान और बहुत कुछ, भरोसेमंद लोकल दुकानों से, एक ही ऐप में।';

  @override
  String get b6IntroFastTitle => 'तेज़ डिलीवरी या पिकअप';

  @override
  String get b6IntroFastBody =>
      'मिनटों में ऑर्डर घर पर पाएँ, या दुकान से खुद ले लें।';

  @override
  String get b6IntroOffersTitle => 'ऑफ़र और वॉलेट, सब साथ में';

  @override
  String get b6IntroOffersBody =>
      'कूपन और वॉलेट के पैसे इस्तेमाल करें, दोस्तों को बुलाएँ और हर ऑर्डर पर बचाएँ।';

  @override
  String get b6IntroTrackTitle => 'अपना ऑर्डर लाइव ट्रैक करें';

  @override
  String get b6IntroTrackBody =>
      'पैकिंग से डिलीवरी तक हर कदम देखें, और रास्ते में अपना राइडर भी।';

  @override
  String get b6IntroDeliverTo => 'यहाँ डिलीवर करें';

  @override
  String get b6IntroNearby => 'पास में';

  @override
  String get b6IntroOpen => 'खुला';

  @override
  String get b6IntroDelivery => 'डिलीवरी';

  @override
  String get b6IntroPickup => 'पिकअप';

  @override
  String get b6IntroRiderOnWay => 'राइडर रास्ते में है';

  @override
  String get b6IntroCouponTitle => '₹50 की फ़्लैट छूट';

  @override
  String get b6IntroCouponBody => 'आपके पहले ऑर्डर पर';

  @override
  String get b6IntroApply => 'लगाएँ';

  @override
  String get b6IntroWallet => 'AasYou वॉलेट';

  @override
  String get b6IntroSaved => 'आज आपने ₹68 बचाए';

  @override
  String get b6IntroStepPlaced => 'ऑर्डर हो गया';

  @override
  String get b6IntroStepPacked => 'पैक हो गया';

  @override
  String get b6IntroStepOut => 'डिलीवरी के लिए निकला';

  @override
  String get b6IntroStepDelivered => 'डिलीवर हुआ';

  @override
  String get ordRdStepPlaced => 'ऑर्डर दिया गया';

  @override
  String get ordRdStepConfirmed => 'पक्का हुआ';

  @override
  String get ordRdStepPacked => 'पैक हो गया';

  @override
  String get ordRdStepOutForDelivery => 'डिलीवरी के लिए निकला';

  @override
  String get ordRdStepDelivered => 'पहुँच गया';

  @override
  String get ordRdStepReadyForPickup => 'लेने के लिए तैयार';

  @override
  String get ordRdStepPickedUp => 'ले लिया गया';

  @override
  String ordRdOrderNo(String id) {
    return 'ऑर्डर #$id';
  }

  @override
  String get ordRdTotalLabel => 'कुल';

  @override
  String ordRdAndMore(String first, int count) {
    return '$first + $count और';
  }

  @override
  String get ordRdContinueShopping => 'खरीदारी जारी रखें';

  @override
  String get ordRdRefreshTracking => 'लोकेशन रिफ्रेश करें';

  @override
  String get addrSelected => 'चुना हुआ';

  @override
  String get addrFullScreenMap => 'फुल स्क्रीन मैप खोलें';

  @override
  String get homePopularMarkets => 'लोकप्रिय मार्केट';

  @override
  String get homeFeaturedStores => 'चुनिंदा दुकानें';

  @override
  String get ordCancelNotAllowedNote => 'इस ऑर्डर के आइटम अब रद्द नहीं हो सकते';

  @override
  String cartOrderingFromShop(String shop) {
    return '$shop से ऑर्डर कर रहे हैं';
  }

  @override
  String cartOrderingFromShops(int count) {
    return 'आप $count दुकानों से ऑर्डर कर रहे हैं';
  }

  @override
  String get cartUpdatedCheckBeforeOrder =>
      'आपका कार्ट अभी अपडेट हुआ है। एक बार देख लें, फिर आगे बढ़ने के लिए दोबारा टैप करें।';

  @override
  String cartItemsNotAddedYet(String items) {
    return '$items अभी कार्ट में नहीं जुड़ पाया। इंटरनेट देखें, या इसके बिना आगे बढ़ने के लिए दोबारा टैप करें।';
  }

  @override
  String get homeSearchPlaceholder => 'मार्केट, दुकानें, प्रोडक्ट खोजें…';

  @override
  String get homeMarketCategoriesSubtitle => 'अपने पास के मार्केट देखें';

  @override
  String get storeAllProducts => 'सभी प्रोडक्ट';

  @override
  String get storeWhatsApp => 'व्हाट्सऐप';

  @override
  String storeClosesAt(String time) {
    return '$time बजे बंद होगा';
  }

  @override
  String get storeVerifiedShop => 'वेरिफ़ाइड दुकान';

  @override
  String get storeCategoryTabsLabel => 'प्रोडक्ट कैटेगरी';

  @override
  String storeOpensAt(String time) {
    return '$time बजे खुलेगा';
  }

  @override
  String storeOpensTomorrowAt(String time) {
    return 'कल $time बजे खुलेगा';
  }

  @override
  String storeOpensDayAt(String day, String time) {
    return '$day को $time बजे खुलेगा';
  }

  @override
  String get storeDayMon => 'सोमवार';

  @override
  String get storeDayTue => 'मंगलवार';

  @override
  String get storeDayWed => 'बुधवार';

  @override
  String get storeDayThu => 'गुरुवार';

  @override
  String get storeDayFri => 'शुक्रवार';

  @override
  String get storeDaySat => 'शनिवार';

  @override
  String get storeDaySun => 'रविवार';

  @override
  String get chooseYourLocation => 'अपनी लोकेशन चुनें';

  @override
  String get chooseYourLocationDescription =>
      'अपने पास के मार्केट, दुकानें और प्रोडक्ट देखने के लिए डिलीवरी लोकेशन चुनें।';

  @override
  String get homeFollowedShopsSubtitle => 'आपकी सेव और फ़ॉलो की हुई दुकानें';

  @override
  String get homeNearbyShops => 'आस-पास की दुकानें';

  @override
  String get homeNearbyShopsSubtitle => 'आपकी लोकेशन के पास की दुकानें';

  @override
  String get homeVoiceSearch => 'बोलकर खोजें';

  @override
  String get navScanAndGo => 'स्कैन ऐंड गो';

  @override
  String get scanGoSubtitle =>
      'QR स्कैन करें, दुकान देखें, खरीदारी करें और समय बचाएँ';

  @override
  String get scanGoCaption =>
      'दुकान का QR कोड स्कैन करें और तुरंत दुकान, प्रोडक्ट और ऑफ़र देखें';

  @override
  String get scanGoOr => 'या';

  @override
  String get scanGoEnterCode => 'दुकान का कोड डालें';

  @override
  String get scanGoEnterCodeSub => 'कोड से दुकान खोलें';

  @override
  String get scanGoNearby => 'पास की दुकानें खोजें';

  @override
  String get scanGoNearbySub => 'आपके आस-पास की दुकानें देखें';

  @override
  String get scanGoHistory => 'स्कैन हिस्ट्री';

  @override
  String get scanGoHistorySub => 'हाल के स्कैन देखें';

  @override
  String get scanGoPromoTitle => 'स्कैन • शॉप • सेव';

  @override
  String get scanGoPromoSub => 'लोकल खरीदारी का तेज़ और स्मार्ट तरीका';

  @override
  String get scanGoTorch => 'टॉर्च';

  @override
  String get scanGoGallery => 'फ़ोटो से स्कैन करें';

  @override
  String get scanGoCameraDenied =>
      'दुकान का QR स्कैन करने के लिए कैमरा की अनुमति दें';

  @override
  String get scanGoAllowCamera => 'कैमरा की अनुमति दें';

  @override
  String get scanGoCameraUnavailable =>
      'कैमरा उपलब्ध नहीं है। दुकान का कोड डालें।';

  @override
  String get scanGoUnknownCode => 'यह AasYou की दुकान का QR कोड नहीं है।';

  @override
  String get scanGoIdOnlyCode =>
      'इस कोड में सिर्फ़ दुकान का नंबर है। दुकान का QR स्कैन करें या उसका कोड डालें।';

  @override
  String get scanGoShopNotFound =>
      'दुकान नहीं मिली। कोड जाँचकर फिर कोशिश करें।';

  @override
  String get scanGoNoCodeInPhoto => 'इस फ़ोटो में कोई QR कोड नहीं मिला।';

  @override
  String get scanGoCodeHint => 'दुकान का कोड, जैसे AY1023';

  @override
  String get voiceSearchHint => 'दुकान, मार्केट या सामान का नाम बोलें';

  @override
  String get voiceSearchPermissionDenied =>
      'आवाज़ से खोजने के लिए माइक की अनुमति दें।';

  @override
  String get voiceSearchUnavailable =>
      'इस फ़ोन पर आवाज़ से खोज उपलब्ध नहीं है।';

  @override
  String get voiceSearchNoMatch => 'सुनाई नहीं दिया। फिर से बोलें।';

  @override
  String get voiceSearchTryAgain => 'फिर से बोलें';

  @override
  String get scanGoOpenShop => 'दुकान खोलें';

  @override
  String get scanGoFinding => 'दुकान ढूँढ रहे हैं…';

  @override
  String get scanGoHistoryEmpty => 'अभी कोई स्कैन नहीं';

  @override
  String get scanGoHistoryEmptySub =>
      'जो दुकानें आप स्कैन करेंगे या कोड से खोलेंगे, वे यहाँ दिखेंगी।';

  @override
  String get scanGoClearHistory => 'हिस्ट्री मिटाएँ';

  @override
  String scanGoScannedOn(String date) {
    return '$date को स्कैन किया';
  }
}

/// The translations for Hindi, using the Latin script (`hi_Latn`).
class AppLocalizationsHiLatn extends AppLocalizationsHi {
  AppLocalizationsHiLatn() : super('hi_Latn');

  @override
  String get appTitle => 'AasYou';

  @override
  String get appName => 'AasYou';

  @override
  String get welcome => 'Swagat hai';

  @override
  String get login => 'Login';

  @override
  String get register => 'Register karo';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Password dobara daalo';

  @override
  String get forgotPassword => 'Password bhool gaye?';

  @override
  String get dontHaveAccount => 'Account nahi hai?';

  @override
  String get alreadyHaveAccount => 'Pehle se account hai?';

  @override
  String get signUp => 'Sign up karo';

  @override
  String get signIn => 'Sign in karo';

  @override
  String get home => 'Home';

  @override
  String get profile => 'Profile';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Bhasha';

  @override
  String get selectLanguage => 'Bhasha chuno';

  @override
  String get hindi => 'Hindi';

  @override
  String get location => 'Location';

  @override
  String get selectLocation => 'Location chuno';

  @override
  String get currentLocation => 'Current location';

  @override
  String get search => 'Search karo';

  @override
  String get categories => 'Categories';

  @override
  String get nearby => 'Aas-paas';

  @override
  String get logout => 'Logout';

  @override
  String get cancel => 'Cancel karo';

  @override
  String get save => 'Save karo';

  @override
  String get ok => 'Theek hai';

  @override
  String get error => 'Error';

  @override
  String get success => 'Ho gaya';

  @override
  String get loading => 'Load ho raha hai...';

  @override
  String get noData => 'Koi data nahi hai';

  @override
  String get retry => 'Dobara try karo';

  @override
  String get networkError => 'Network problem hai';

  @override
  String get tryAgain => 'Please dobara try karo';

  @override
  String get permissionDenied => 'Permission nahi mili';

  @override
  String get locationPermissionRequired => 'Location permission zaroori hai';

  @override
  String get enableLocation => 'Please location on karo';

  @override
  String get appearance => 'Look';

  @override
  String get changeAppTheme => 'App ki theme badlo';

  @override
  String get systemMode => 'Phone ke hisaab se';

  @override
  String get lightMode => 'Light mode';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get apply => 'Lagao';

  @override
  String get current => 'Current';

  @override
  String get cart => 'Cart';

  @override
  String get viewCouponOffers => 'Coupon aur offers dekho';

  @override
  String get placeOrder => 'Order karo';

  @override
  String get selectPaymentMethod => 'Payment ka tareeka chuno';

  @override
  String get payUsing => 'Isse payment karo';

  @override
  String get yourCartIsEmpty => 'Aapki cart khaali hai';

  @override
  String get looksLikeYouHaventAddedAnythingYet =>
      'Lagta hai aapne abhi tak kuch add nahi kiya';

  @override
  String get browseProducts => 'Products dekho';

  @override
  String get addMoreItemsTapped => 'Aur items add karo dabaya!';

  @override
  String get removeItem => 'Item hatao';

  @override
  String areYouSureYouWantToRemoveItemFromCart(String item) {
    return 'Kya aap sach mein $item ko cart se hatana chahte ho?';
  }

  @override
  String get delete => 'Hatao';

  @override
  String get saveForLater => 'Baad ke liye rakho';

  @override
  String get billDetails => 'Bill details';

  @override
  String get itemsTotal => 'Items ka total';

  @override
  String get saved => 'Bachat';

  @override
  String get deliveryCharge => 'Delivery charge';

  @override
  String get free => 'FREE';

  @override
  String get perStoreDropOffFees => 'Har dukaan ka drop-off charge';

  @override
  String get handlingCharge => 'Handling charge';

  @override
  String get promoCode => 'Promo code';

  @override
  String get promoDiscount => 'Promo discount';

  @override
  String get removeCoupon => 'Coupon hatao';

  @override
  String get totalPayable => 'Total dena hai';

  @override
  String get grandTotal => 'Grand total';

  @override
  String get yourTotalSavings => 'Aapki total bachat';

  @override
  String get downloadInvoice => 'Bill download karo';

  @override
  String get myOrders => 'Mere Orders';

  @override
  String get noOrdersYet => 'Abhi tak koi order nahi';

  @override
  String get failedToLoadOrders => 'Orders load nahi hue';

  @override
  String get rateOrder => 'Order ko rating do';

  @override
  String get howWasYourOrder => 'Aapka order kaisa raha?';

  @override
  String get orderSummary => 'Order summary';

  @override
  String get orderDetailsRefreshed => 'Order details update ho gayi';

  @override
  String get rateYourExperience => 'Apne experience ko rating do';

  @override
  String get failedToLoadOrderDetails => 'Order details load nahi hui';

  @override
  String get noItemsToDisplay => 'Dikhane ke liye koi item nahi';

  @override
  String get deleteReview => 'Review hatana hai?';

  @override
  String get thisActionCannotBeUndone => 'Yeh baad mein wapas nahi hoga.';

  @override
  String get edit => 'Edit karo';

  @override
  String get cancelItem => 'Item cancel karo';

  @override
  String get cancellationPeriodPassed => 'Cancel karne ka time nikal chuka hai';

  @override
  String get areYouSureYouWantToCancelThisItem =>
      'Kya aap sach mein yeh item cancel karna chahte ho?';

  @override
  String get cancelReturnRequest => 'Return request cancel karo';

  @override
  String get areYouSureYouWantToCancelThisReturnRequest =>
      'Kya aap sach mein yeh return request cancel karna chahte ho?';

  @override
  String get cancelReturnRequestButton => 'Return request cancel karo';

  @override
  String get cancelItemButton => 'Item cancel karo';

  @override
  String get howWasYourShoppingExperience => 'Aapki shopping kaisi rahi?';

  @override
  String get trackDelivery => 'Delivery track karo';

  @override
  String get myWishlist => 'Meri Wishlist';

  @override
  String get createNewWishlist => 'Nayi wishlist banao';

  @override
  String get createNewWishlistTitle => 'Nayi wishlist banao';

  @override
  String get enterWishlistName => 'Wishlist ka naam daalo';

  @override
  String get pleaseEnterAWishlistName => 'Please wishlist ka naam daalo';

  @override
  String get create => 'Banao';

  @override
  String get update => 'Update karo';

  @override
  String get editWishlist => 'Wishlist edit karo';

  @override
  String get noWishlistsYet => 'Abhi tak koi wishlist nahi';

  @override
  String get noOtherWishlistsAvailable => 'Koi aur wishlist nahi hai';

  @override
  String get noProductsFound => 'Koi product nahi mila';

  @override
  String get somethingWentWrong => 'Kuch gadbad ho gayi';

  @override
  String deleteWishlistName(String wishlistName) {
    return '$wishlistName hatao';
  }

  @override
  String get myAddresses => 'Mere Address';

  @override
  String get addAddress => 'Address add karo';

  @override
  String get deleteAddress => 'Address hatao';

  @override
  String get areYouSureYouWantToDeleteThisAddress =>
      'Kya aap sach mein yeh address hatana chahte ho?';

  @override
  String get near => 'Paas mein';

  @override
  String get noAddressSelected => 'Koi address nahi chuna';

  @override
  String get pleaseSelectAnImageAndEnterYourName =>
      'Please ek photo chuno aur apna naam daalo';

  @override
  String get loadingProfile => 'Profile load ho rahi hai...';

  @override
  String get saveChanges => 'Changes save karo';

  @override
  String get editProfile => 'Profile edit karo';

  @override
  String labelCopiedToClipboard(String label) {
    return '$label copy ho gaya';
  }

  @override
  String get yourDeliveryAddress => 'Aapka delivery address';

  @override
  String get shoppingList => 'Shopping List';

  @override
  String get aboutUs => 'Humare baare mein';

  @override
  String get termsCondition => 'Terms & Conditions';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get refundPolicy => 'Refund Policy';

  @override
  String get shippingPolicy => 'Shipping Policy';

  @override
  String get deleteAccount => 'Account delete karo';

  @override
  String get pleaseEnterYourName => 'Please apna naam daalo';

  @override
  String get nameMustBeAtLeast2Characters =>
      'Naam kam se kam 2 letter ka hona chahiye';

  @override
  String get productDetails => 'Product details';

  @override
  String get description => 'Description';

  @override
  String get specification => 'Specification';

  @override
  String get reviews => 'Reviews';

  @override
  String get similarProducts => 'Milte-julte products';

  @override
  String get specifications => 'Specifications';

  @override
  String get customerReviews => 'Customers ke reviews';

  @override
  String get seeAll => 'Sab dekho';

  @override
  String get addYourReview => 'Apna review likho';

  @override
  String get rateThisProduct => 'Is product ko rating do';

  @override
  String get submitReview => 'Review bhejo';

  @override
  String get questionAndAnswers => 'Sawaal aur jawaab';

  @override
  String get askAQuestion => 'Sawaal poocho';

  @override
  String get submit => 'Bhejo';

  @override
  String get questionSubmittedSuccessfully => 'Aapka sawaal bhej diya gaya!';

  @override
  String get pleaseSelectVariant => 'Please variant chuno';

  @override
  String get viewProductDetails => 'Product details dekho';

  @override
  String get productAddedToCartSuccessfully => 'Product cart mein add ho gaya!';

  @override
  String failedToAddProduct(String error) {
    return 'Product add nahi hua: $error';
  }

  @override
  String get outOfStock => 'Stock khatam';

  @override
  String get storeClosed => 'Band hai';

  @override
  String get productVariants => 'Product variants';

  @override
  String get selectVariant => 'Variant chuno';

  @override
  String get add => 'Add karo';

  @override
  String get noProductFound => 'Koi product nahi mila';

  @override
  String get filters => 'Filters';

  @override
  String get sort => 'Sort karo';

  @override
  String get popularity => 'Popular';

  @override
  String searchResultFor(String title) {
    return '\"$title\" ke search results';
  }

  @override
  String get relevanceDefault => 'Sabse sahi (default)';

  @override
  String get priceLowToHigh => 'Price (kam se zyada)';

  @override
  String get priceHighToLow => 'Price (zyada se kam)';

  @override
  String get discountHighToLow => 'Discount (zyada se kam)';

  @override
  String get items => 'items';

  @override
  String get startTypingForSuggestions => 'Suggestions ke liye type karo';

  @override
  String get noSuggestionsFound => 'Koi suggestion nahi mila';

  @override
  String get speak => 'Bolo';

  @override
  String get trySayingSomething => 'Kuch bol ke dekho';

  @override
  String get speechStoppedTryAgain => 'Awaaz band ho gayi. Dobara try karo.';

  @override
  String get close => 'Band karo';

  @override
  String get searchProducts => 'Products search karo...';

  @override
  String get searchForProducts => 'Products search karo';

  @override
  String get typeProductNameBrandOrCategory =>
      'Shuru karne ke liye product, brand ya category ka naam likho';

  @override
  String get searching => 'Search ho raha hai...';

  @override
  String get trySearchingWithDifferentKeywords =>
      'Koi doosra word likh ke search karo';

  @override
  String get nearbyStores => 'Aas-paas ki dukaanein';

  @override
  String get noStoresFoundNearby => 'Aas-paas koi dukaan nahi mili.';

  @override
  String searchInStore(String storeName) {
    return '$storeName mein search karo';
  }

  @override
  String get savedForLater => 'Baad ke liye rakhe gaye';

  @override
  String get moveToCart => 'Cart mein daalo';

  @override
  String get addFirstItem => 'Pehla item add karo';

  @override
  String resultFor(String title) {
    return '\"$title\" ke results';
  }

  @override
  String get addMoney => 'Paise daalo';

  @override
  String get enterAmount => 'Amount daalo';

  @override
  String get note => 'Note:';

  @override
  String get hyperlocalWalletBalanceValidFor1Year =>
      'AasYou Wallet balance paise daalne ki date se 1 saal tak chalega';

  @override
  String get hyperlocalWalletBalanceCannotBeTransferred =>
      'RBI ke rules ke hisaab se AasYou Wallet balance bank account mein nahi bheja ja sakta';

  @override
  String get pleaseEnterAnAmountGreaterThanOrEqualTo1 =>
      'Please 1 ya usse zyada amount daalo';

  @override
  String get transactions => 'Transactions';

  @override
  String get promoCodeCoupons => 'Promo code aur coupons';

  @override
  String get support => 'Help';

  @override
  String get callUs => 'Humein call karo';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get emailUs => 'Humein email karo';

  @override
  String get tapToContact => 'Contact karne ke liye dabao';

  @override
  String rateStoreName(String storeName) {
    return '$storeName ko rating do';
  }

  @override
  String get editYourFeedback => 'Apna feedback edit karo';

  @override
  String get howWasYourExperience => 'Aapka experience kaisa raha?';

  @override
  String get tapToRate => 'Rating dene ke liye dabao';

  @override
  String star(int rating) {
    return '$rating Star';
  }

  @override
  String stars(int rating) {
    return '$rating Stars';
  }

  @override
  String get titleRequired => 'Title *';

  @override
  String get egGreatService => 'Jaise, bahut badhiya service!';

  @override
  String get descriptionRequired => 'Description *';

  @override
  String get shareMoreDetails => 'Aur details likho...';

  @override
  String get submitFeedback => 'Feedback bhejo';

  @override
  String get updateFeedback => 'Feedback update karo';

  @override
  String get updating => 'Update ho raha hai...';

  @override
  String get submitting => 'Bhej rahe hain...';

  @override
  String get deleteFeedback => 'Feedback hatao';

  @override
  String get areYouSureYouWantToDeleteThisFeedback =>
      'Kya aap sach mein yeh feedback hatana chahte ho?';

  @override
  String get pleaseGiveARating => 'Please rating do';

  @override
  String get pleaseEnterATitle => 'Please title daalo';

  @override
  String get pleaseEnterADescription => 'Please description likho';

  @override
  String get deliveryType => 'Delivery type';

  @override
  String get rushDelivery => 'Rush Delivery';

  @override
  String get fulfillmentMode => 'Order kaise lena hai?';

  @override
  String get fulfillmentDelivery => 'Delivery';

  @override
  String get selfPickup => 'Self Pickup';

  @override
  String get selfPickupSubtitle => 'Dukaan se khud le jao';

  @override
  String get deliverySubtitle => 'Aapke address pe normal delivery';

  @override
  String get selfPickupUnavailable =>
      'Cart ke ek ya zyada items pickup ke liye nahi hain';

  @override
  String get pickupCode => 'Pickup Code';

  @override
  String get pickupCodeInstructions =>
      'Order lene ke liye dukaan ke counter pe yeh 4-digit code dikhao';

  @override
  String get pickupInstructions => 'Pickup kaise karein';

  @override
  String get getDirections => 'Rasta dekho';

  @override
  String get pickupReadyTitle => 'Aapka order pickup ke liye ready hai';

  @override
  String get copyPickupCode => 'Code copy karo';

  @override
  String get pickupCodeCopiedToClipboard => 'Code copy ho gaya';

  @override
  String get prioritizedDeliveryForYourUrgentNeeds =>
      'Zaroori saman ke liye sabse pehle delivery.';

  @override
  String get regularDelivery => 'Regular Delivery';

  @override
  String get standardDeliveryWithNoExtraCharges =>
      'Normal delivery, koi extra charge nahi.';

  @override
  String get deliverTo => 'Yahan deliver karo';

  @override
  String get change => 'Badlo';

  @override
  String get noInternetConnection => 'Internet nahi chal raha';

  @override
  String get appUnderMaintenance => 'App pe kaam chal raha hai';

  @override
  String get noOrderFound => 'Koi order nahi mila';

  @override
  String get noSearchResults => 'Kuch nahi mila';

  @override
  String get microphoneUnavailable =>
      'Mic permission nahi hai ya voice search abhi nahi chal raha';

  @override
  String get speakNow => 'Ab bolo';

  @override
  String get listening => 'Sun rahe hain...';

  @override
  String get noSpeechDetected => 'Koi awaaz nahi aayi';

  @override
  String get locationServices => 'Location services';

  @override
  String get appPermission => 'App permission';

  @override
  String get continueWithGoogle => 'Google se aage badho';

  @override
  String get continueWithApple => 'Apple se aage badho';

  @override
  String get continueWithMobile => 'Mobile number se aage badho';

  @override
  String get reviewsRatings => 'Reviews aur ratings';

  @override
  String get frequentlyAskedQuestions => 'Aksar pooche jaane wale sawaal';

  @override
  String get dialog => 'Dialog';

  @override
  String get looksLikeTheStoreCatchingSomeRest =>
      'Lagta hai dukaan abhi band hai. Thodi der baad aana!';

  @override
  String get addressLine1 => 'Address line 1';

  @override
  String get addressLine2Optional => 'Address line 2 (optional)';

  @override
  String get country => 'Desh';

  @override
  String get state => 'State';

  @override
  String get city => 'Shehar';

  @override
  String get zipcode => 'Pin code';

  @override
  String get landmark => 'Landmark';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get soldBy => 'Bechne wale:';

  @override
  String get searchAnAreaOrAddress => 'Area ya address search karo';

  @override
  String get describeTheIssue => 'Problem batao';

  @override
  String get writeYourReviewHere => 'Apna review yahan likho...';

  @override
  String get typeYourQuestionHere => 'Apna sawaal yahan likho...';

  @override
  String get enterReviewTitle => 'Review ka title daalo';

  @override
  String get shareYourThoughts => 'Apni raay likho...';

  @override
  String get searchForAreaStreetName => 'Area, gali ka naam search karo...';

  @override
  String get pleaseSelectADeliveryAddressFirst =>
      'Please pehle delivery address chuno';

  @override
  String get paymentMethodNotSelected => 'Payment ka tareeka nahi chuna';

  @override
  String get inclusiveOfAllTax => '(sab tax milake)';

  @override
  String get brand => 'Brand';

  @override
  String get packOf => 'Pack of';

  @override
  String get category => 'Category';

  @override
  String get madeIn => 'Kahan bana';

  @override
  String get indicator => 'Indicator';

  @override
  String get guaranteePeriod => 'Guarantee period';

  @override
  String get warrantyPeriod => 'Warranty period';

  @override
  String get productWeight => 'Vajan';

  @override
  String get productSize => 'Size (L × B × H)';

  @override
  String get returnable => 'Return ho sakta hai';

  @override
  String get na => 'N/A';

  @override
  String get yes => 'Haan';

  @override
  String get noDescriptionAvailable => 'Koi description nahi hai.';

  @override
  String get wallet => 'Wallet';

  @override
  String get wishlist => 'Wishlist';

  @override
  String get stores => 'Dukaanein';

  @override
  String get account => 'Account';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get currentLanguage => 'Abhi ki bhasha';

  @override
  String get promoApplied => 'Promo lag gaya';

  @override
  String get on => 'ON';

  @override
  String get rushDeliveryActive => 'Rush delivery on hai';

  @override
  String get cashbackApplied => 'Cashback lag gaya';

  @override
  String get instantDiscountApplied => 'Instant discount lag gaya';

  @override
  String get willBeAdded => 'Add ho jayega';

  @override
  String get areYouSure => 'Pakka?';

  @override
  String get clearCartConfirm =>
      'Kya aap sach mein cart khaali karna chahte ho?';

  @override
  String get no => 'Nahi';

  @override
  String get yesClear => 'Haan, khaali karo';

  @override
  String get logoutConfirmation => 'Kya aap sach mein logout karna chahte ho?';

  @override
  String get maxCartItemLimitReached =>
      'Cart mein isse zyada items add nahi ho sakte';

  @override
  String get all => 'Sab';

  @override
  String get shopByCategories => 'Category ke hisaab se kharido';

  @override
  String get topBrands => 'Top Brands';

  @override
  String get addItemsToGetStarted => 'Shuru karne ke liye items add karo';

  @override
  String get yourShoppingListIsEmpty => 'Aapki shopping list khaali hai';

  @override
  String get listItem => 'List item';

  @override
  String get itemsAdded => 'items add ho gaye';

  @override
  String get startShopping => 'Shopping shuru karo';

  @override
  String get typeItemName => 'Item ka naam likho...';

  @override
  String get pleaseAdd1ItemInShoppingList =>
      'Please shopping list mein kam se kam 1 item add karo';

  @override
  String get selectDeliveryLocation => 'Delivery location chuno';

  @override
  String get searchForAreaStreet => 'Area, gali ka naam search karo...';

  @override
  String get useCurrentLocation => 'Current location use karo';

  @override
  String get addNewAddress => 'Naya address add karo';

  @override
  String get savedAddresses => 'Saved address';

  @override
  String get notLoggedIn => 'Login nahi kiya hai';

  @override
  String get pleaseLoginToViewYourProfile =>
      'Apni profile dekhne ke liye please login karo';

  @override
  String get goToLogin => 'Login karo';

  @override
  String get trackYourDelivery => 'Apni delivery track karo';

  @override
  String get returnItem => 'Item return karo';

  @override
  String get failedToLoadTrackingData => 'Tracking details load nahi hui';

  @override
  String get delivered => 'Deliver ho gaya';

  @override
  String get onTheWay => 'Raste mein hai';

  @override
  String get trackingLiveLocation => 'Live location dekh rahe hain';

  @override
  String get arrivingIn => 'Pahunchne mein';

  @override
  String get mins => 'min';

  @override
  String get deliveryPartner => 'Delivery Partner';

  @override
  String get orderDetails => 'Order details';

  @override
  String get orderId => 'Order ID';

  @override
  String get payment => 'Payment';

  @override
  String get orderPlaced => 'Order ho gaya';

  @override
  String get deliveryDetails => 'Delivery details';

  @override
  String copiedToClipboard(String label) {
    return '$label copy ho gaya';
  }

  @override
  String get orderIdCopied => 'Order ID copy ho gayi!';

  @override
  String get reasonForReturn => 'Return karne ki wajah';

  @override
  String get submitReturn => 'Return bhejo';

  @override
  String get thisProductIsNotCancelable => 'Yeh product cancel nahi ho sakta';

  @override
  String get productCanNoLongerBeCancelled =>
      'Yeh product ab cancel nahi ho sakta';

  @override
  String get thisProductIsNotReturnable => 'Yeh product return nahi ho sakta';

  @override
  String get returnButton => 'Return karo';

  @override
  String get qty => 'Qty';

  @override
  String get moveToEllipsis => 'Yahan le jao…';

  @override
  String get addToEllipsis => 'Isme add karo…';

  @override
  String get locationAccessNeeded => 'Location permission chahiye';

  @override
  String get later => 'Baad mein';

  @override
  String get openSettings => 'Settings kholo';

  @override
  String get appPermissions => 'App permissions';

  @override
  String get checkingEmail => 'Email check ho raha hai...';

  @override
  String searchInStoreName(String storeName) {
    return '$storeName mein search karo';
  }

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String get greatService => 'Jaise, bahut badhiya service!';

  @override
  String get fullName => 'Poora naam';

  @override
  String get enterYourFullName => 'Apna poora naam daalo';

  @override
  String get enterYourEmail => 'Apna email daalo';

  @override
  String get enterYourPhoneNumber => 'Apna phone number daalo';

  @override
  String get enterYourPassword => 'Apna password daalo';

  @override
  String get confirmYourPassword => 'Password dobara daalo';

  @override
  String get emailOrPhoneNumber => 'Email ya phone number';

  @override
  String get emailAddress => 'Email address';

  @override
  String get uploadImages => 'Photos upload karo';

  @override
  String get tapToUploadPhotos => 'Photo upload karne ke liye dabao';

  @override
  String get helpUsUnderstandYourExperience =>
      'Humein batao aapka experience kaisa raha';

  @override
  String youCanUploadUpToMaxImages(int max) {
    return 'Aap max $max photos hi upload kar sakte ho.';
  }

  @override
  String onlyRemainingMoreImagesAdded(int remaining, int max) {
    return 'Sirf $remaining aur photos add hui. Max: $max.';
  }

  @override
  String maxImagesAllowedExtensions(int max, String extensions, String size) {
    return '• Max $max photos • $extensions • har photo $size tak';
  }

  @override
  String get product => 'Product';

  @override
  String get quantity => 'Quantity';

  @override
  String get price => 'Price';

  @override
  String get clearCart => 'Cart khaali karo';

  @override
  String get clearAllItems => 'Saare items hatane hain?';

  @override
  String get allItemsWillBeRemovedCannotBeUndone =>
      'Saare items hat jayenge aur yeh wapas nahi hoga';

  @override
  String get paymentSuccessful => 'Payment ho gaya!';

  @override
  String get paymentFailedOrCancelled => 'Payment nahi hua ya cancel ho gaya';

  @override
  String get failedToDeleteAddress => 'Address hata nahi paya';

  @override
  String get pressAgainToExitTheApp => 'App band karne ke liye phir se dabao';

  @override
  String get youHaveReachedMaximumLimitOfCart =>
      'Cart ki limit poori ho gayi hai';

  @override
  String get sellerInformationNotAvailable => 'Seller ki details nahi hain';

  @override
  String get failedToRefreshOrderDetails => 'Order details update nahi hui';

  @override
  String productSavedForLater(String productName) {
    return '$productName baad ke liye rakh liya gaya';
  }

  @override
  String get promoCodeAppliedOnYourCart => 'Aapki cart pe promo code lag gaya';

  @override
  String get youHaveCrossedMaximumCartAmountLimit =>
      'Cart ka amount limit se zyada ho gaya hai. Please kuch products hatao';

  @override
  String get feedbackSubmittedSuccessfully => 'Feedback bhej diya gaya!';

  @override
  String get feedbackUpdatedSuccessfully => 'Feedback update ho gaya!';

  @override
  String get paymentFailed => 'Payment nahi ho paya';

  @override
  String copiedToClipboardWithLabel(String label) {
    return '$label copy ho gaya!';
  }

  @override
  String get pleaseEnterCompleteOTP => 'Please poora OTP daalo';

  @override
  String get verificationIdNotFound =>
      'Verification ID nahi mili. Please dobara try karo.';

  @override
  String otpSentTo(String phoneNumber) {
    return 'OTP $phoneNumber pe bheja gaya';
  }

  @override
  String get registrationDataNotFound =>
      'Registration details nahi mili. Please dobara try karo.';

  @override
  String get noAccountFoundWithEmailOrPhone =>
      'Is email ya phone se koi account nahi mila';

  @override
  String get pleaseEnterValidPhoneNumber => 'Please sahi phone number daalo';

  @override
  String get emailAlreadyRegistered =>
      'Yeh email pehle se registered hai. Please doosra email daalo.';

  @override
  String get pleaseEnterYourFullName => 'Please apna poora naam daalo';

  @override
  String get pleaseEnterYourEmail => 'Please apna email daalo';

  @override
  String get pleaseEnterAValidEmail => 'Please sahi email daalo';

  @override
  String get pleaseEnterYourPhoneNumber => 'Please apna phone number daalo';

  @override
  String get pleaseEnterYourPassword => 'Please apna password daalo';

  @override
  String get passwordMustBeAtLeast8Characters =>
      'Password kam se kam 8 character ka hona chahiye';

  @override
  String get pleaseConfirmYourPassword => 'Please password dobara daalo';

  @override
  String get passwordsDoNotMatch => 'Dono password same nahi hain';

  @override
  String get otpVerified => 'OTP verify ho gaya';

  @override
  String get pleaseSelectAPaymentMethodFirst =>
      'Please pehle payment ka tareeka chuno';

  @override
  String get fetchingAddress => 'Address dhoondh rahe hain...';

  @override
  String get selectedLocation => 'Chuni hui location';

  @override
  String get gettingAddress => 'Address dhoondh rahe hain...';

  @override
  String get unknownLocation => 'Location pata nahi';

  @override
  String get deliveryNotAvailableAtThisLocation =>
      'Is location pe delivery nahi hoti';

  @override
  String get sorryWeDontDeliverHereYet =>
      'Sorry! Hum abhi yahan delivery nahi karte';

  @override
  String get thisLocationIsOutsideOurDeliveryZone =>
      'Yeh location abhi humare delivery area se bahar hai. Paas ka koi area search karo ya baad mein dekho.';

  @override
  String get addressDetails => 'Address details';

  @override
  String get pleaseEnterAddressLine1 => 'Please address line 1 daalo';

  @override
  String get pleaseEnterCountry => 'Please desh daalo';

  @override
  String get pleaseEnterState => 'Please state daalo';

  @override
  String get pleaseEnterCity => 'Please shehar daalo';

  @override
  String get pleaseEnterZipcode => 'Please pin code daalo';

  @override
  String get contactDetails => 'Contact details';

  @override
  String get pleaseEnterMobileNumber => 'Please mobile number daalo';

  @override
  String get saveAddressAs => 'Address is naam se save karo';

  @override
  String get work => 'Office';

  @override
  String get other => 'Other';

  @override
  String get enterCompleteAddress => 'Poora address daalo';

  @override
  String get confirm => 'Confirm karo';

  @override
  String get checkingDelivery => 'Delivery check ho rahi hai...';

  @override
  String get confirmLocation => 'Location confirm karo';

  @override
  String get confirmAddressToProceed =>
      'Aage badhne ke liye address confirm karo';

  @override
  String get addAddressToProceed => 'Aage badhne ke liye address add karo';

  @override
  String get deliveryNotAvailable => 'Delivery nahi hoti';

  @override
  String get skip => 'Skip karo';

  @override
  String get welcomeBack => 'Wapas swagat hai';

  @override
  String get signInToYourAccount =>
      'Aage badhne ke liye apne account mein sign in karo';

  @override
  String get verifying => 'Verify ho raha hai...';

  @override
  String get or => 'ya';

  @override
  String get dontHaveAnAccount => 'Account nahi hai? ';

  @override
  String get emailVerifiedSuccessfully => 'Email verify ho gaya';

  @override
  String get phoneNumberVerifiedSuccessfully => 'Phone number verify ho gaya';

  @override
  String get thisEmailIsNotRegistered =>
      'Yeh email registered nahi hai. Please pehle sign up karo.';

  @override
  String get thisPhoneNumberIsNotRegistered =>
      'Yeh phone number registered nahi hai. Please pehle sign up karo.';

  @override
  String get unableToVerifyUser =>
      'Verify nahi ho paya. Please dobara try karo.';

  @override
  String get emailOrPhoneNumberIsRequired =>
      'Email ya phone number zaroori hai';

  @override
  String get enterValidEmailOrPhone => 'Sahi email ya phone number daalo';

  @override
  String get passwordIsRequired => 'Password zaroori hai';

  @override
  String get passwordMustBeAtLeast6Characters =>
      'Password kam se kam 6 character ka hona chahiye';

  @override
  String get alreadyHaveAnAccount => 'Pehle se account hai? ';

  @override
  String get createAccount => 'Account banao';

  @override
  String get emailAlreadyRegisteredUseDifferent =>
      'Yeh email pehle se registered hai. Please doosra email daalo.';

  @override
  String get changeLocation => 'Location badlo';

  @override
  String get chooseAddressForDelivery => 'Delivery ke liye address chuno';

  @override
  String get balance => 'Balance';

  @override
  String get tapCoinToRefresh => 'Refresh karne ke liye coin pe dabao';

  @override
  String get viewTransactions => 'Transactions dekho';

  @override
  String get verifyOtp => 'OTP verify karo';

  @override
  String get pleaseFillDetailsCreateYourAccount =>
      'Account banane ke liye apni details bharo';

  @override
  String get emailAvailable => 'Yeh email available hai';

  @override
  String get errorVerifyingEmail => 'Email verify nahi ho paya';

  @override
  String get pleaseAddYourDeliveryAddress =>
      'Please apna delivery address add karo';

  @override
  String get areYouSureDeleteFeedback =>
      'Kya aap sach mein feedback hatana chahte ho';

  @override
  String get addTo => 'Isme add karo…';

  @override
  String get moveTo => 'Yahan le jao…';

  @override
  String get accountInformation => 'Account details';

  @override
  String get mobile => 'Mobile';

  @override
  String get rewardPoints => 'Reward points';

  @override
  String get referralCode => 'Referral code (optional)';

  @override
  String get notProvided => 'Nahi diya';

  @override
  String get notAvailable => 'Nahi hai';

  @override
  String get failedToLoadProfile => 'Profile load nahi hui';

  @override
  String get pleaseCheckConnection =>
      'Please apna internet check karo aur dobara try karo';

  @override
  String get noProfileDataAvailable => 'Profile ki koi details nahi hain';

  @override
  String get giveYourDeliveryHeroFeedback =>
      'Apne delivery hero ko feedback do!';

  @override
  String editYourFeedbackFor(String name) {
    return '$name ke liye apna feedback edit karo';
  }

  @override
  String get leaveFeedback => 'Feedback do';

  @override
  String get editFeedback => 'Feedback edit karo';

  @override
  String get editSellerFeedback => 'Dukaan ka feedback edit karo';

  @override
  String get leaveSellerFeedback => 'Dukaan ko feedback do';

  @override
  String get productNotApprovedBySeller =>
      'Dukaan ne yeh product approve nahi kiya';

  @override
  String get leaveItemFeedback => 'Item ka feedback do';

  @override
  String get cashOnDelivery => 'Cash on Delivery';

  @override
  String get paidOnline => 'Online payment ho gaya';

  @override
  String orderPlacedOn(String date) {
    return 'Order $date ko kiya gaya';
  }

  @override
  String get locationAccessDescription =>
      'Yeh app aapke aas-paas ki dukaanein dikhata hai. Sahi results ke liye please location on karo.';

  @override
  String get turnOnLocationServicesDescription =>
      'Aage badhne ke liye location on karo aur app ko location permission do.';

  @override
  String get loadingPaymentPage => 'Payment page load ho raha hai...';

  @override
  String youCanUploadUpToImagesOnly(int count) {
    return 'Aap max $count photos hi upload kar sakte ho.';
  }

  @override
  String onlyMoreImagesAddedMaxLimit(int remaining, int max) {
    return 'Sirf $remaining aur photos add hui. Max: $max.';
  }

  @override
  String get onlinePaymentMethods => 'Online payment ke tareeke';

  @override
  String get noCategoryFound => 'Koi category nahi mili';

  @override
  String get noStoreFound => 'Koi dukaan nahi mili';

  @override
  String get wereNotHereYet => 'Hum abhi yahan nahi hain';

  @override
  String get weCouldntFindAnyCategories => 'Humein koi category nahi mili.';

  @override
  String get weCouldntFindAnyStoreInYourSelectLocation =>
      'Aapki chuni hui location pe koi dukaan nahi mili.';

  @override
  String get phoneNumberCopied => 'Phone number copy ho gaya!';

  @override
  String get emailCopied => 'Email copy ho gaya!';

  @override
  String get pleaseWaitBeforeResending => 'Dobara bhejne se pehle thoda ruko.';

  @override
  String get toPay => 'Dena hai:';

  @override
  String get currentlyUnavailable => 'Abhi available nahi';

  @override
  String get noStoresOrProductsAreAvailableInThisAreaRightNow =>
      'Is area mein abhi koi dukaan ya product nahi hai.';

  @override
  String get checkConnectionAndTryAgain =>
      'Please apna internet check karo aur dobara try karo.';

  @override
  String get weWillBeBackSoon => 'Hum jaldi wapas aayenge. Thoda wait karo!';

  @override
  String get noOrdersYetDescription =>
      'Lagta hai aapne abhi tak koi order nahi kiya.';

  @override
  String get tryAdjustingSearchTerms => 'Kuch aur likh ke search karo.';

  @override
  String get noProductMatchingSearch =>
      'Aapki search se milta koi product nahi mila.';

  @override
  String get feedbackDeletedSuccessfully => 'Review hat gaya!';

  @override
  String get rateDeliveryHero => 'Delivery hero ko rating do';

  @override
  String get howWasTheDelivery => 'Delivery kaisi rahi?';

  @override
  String get egSuperFastDelivery => 'Jaise, super fast delivery!';

  @override
  String get youMightAlsoLike => 'Aapko yeh bhi pasand aa sakta hai';

  @override
  String get storeCurrentlyClosed => 'Dukaan abhi band hai';

  @override
  String minimumQuantityRequired(Object minQty) {
    return 'Kam se kam $minQty lena zaroori hai';
  }

  @override
  String maximumQuantityAllowed(Object maxQty) {
    return 'Max $maxQty items le sakte ho';
  }

  @override
  String onlyXItemsInStock(Object stock) {
    return 'Stock mein sirf $stock items hain';
  }

  @override
  String minimumCartAmountRequired(
      Object minAmount, Object miniCheckoutAmount) {
    return 'Kam se kam $miniCheckoutAmount ka order zaroori hai, $minAmount ka saman aur add karo.';
  }

  @override
  String get youHaveReachedMaximumLimitOfTheCart =>
      'Items ki limit poori ho gayi';

  @override
  String get onlyOneStoreAtATime =>
      'Aap ek baar mein ek hi dukaan se order kar sakte ho';

  @override
  String onlyFewLeft(Object stock) {
    return 'Sirf $stock bache hain!';
  }

  @override
  String get inStock => 'Stock mein hai';

  @override
  String get noTransactionYet => 'Abhi tak koi transaction nahi';

  @override
  String get noTransactionDescriptionMsg =>
      'Aapke wallet ka hisaab yahan dikhega';

  @override
  String get noTransactionDescriptionSecondaryMsg =>
      'jab aap pehla transaction karoge.';

  @override
  String cannotAddMoreThanXItems(Object remaining) {
    return 'Aap cart mein sirf $remaining aur items add kar sakte ho.';
  }

  @override
  String youCanAddOnlyXMoreItems(Object count) {
    return 'Aap sirf $count aur items add kar sakte ho.';
  }

  @override
  String cartIsAlreadyAtMaximumLimit(Object maxAllowed) {
    return 'Aapki cart items ki limit ($maxAllowed) tak bhar gayi hai.';
  }

  @override
  String get cannotAddFromDifferentStore =>
      'Aap ek hi dukaan ke items add kar sakte ho. Cart khaali karo ya isi dukaan se items chuno.';

  @override
  String get cartAlreadyContainsMultipleStores =>
      'Aapki cart mein pehle se kai dukaanon ke items hain. Pehle yeh order poora karo ya cart khaali karo.';

  @override
  String get inCart => 'cart mein';

  @override
  String get thisActionIsPermanent => 'Yeh hamesha ke liye hoga.';

  @override
  String get allYourDataWillBeLostForever =>
      'Aapka saara data hamesha ke liye mit jayega.';

  @override
  String get addYourFirstAddressToStart =>
      'Shuru karne ke liye apna pehla address add karo';

  @override
  String get noAddressFound => 'Koi address nahi mila';

  @override
  String get includingAllTax => '(sab tax milake)';

  @override
  String get dataPlaceholder => 'data';

  @override
  String get writeYourNoteHere => 'Apna note yahan likho...';

  @override
  String get clearingYourCart => 'Aapki cart khaali ho rahi hai...';

  @override
  String get imagesLabel => 'Photos';

  @override
  String get imagesSubtitle => 'JPG, PNG (max 5MB)';

  @override
  String get pdfDocumentLabel => 'PDF file';

  @override
  String get pdfDocumentSubtitle => 'PDF file (max 10MB)';

  @override
  String get wordDocumentLabel => 'Word file';

  @override
  String get wordDocumentSubtitle => 'DOCX file (max 10MB)';

  @override
  String cannotOpenFile(String url) {
    return 'File nahi khul payi: $url';
  }

  @override
  String errorOpeningAttachment(String error) {
    return 'Attachment nahi khul paya: $error';
  }

  @override
  String get paystackPaymentTitle => 'Paystack Payment';

  @override
  String get enableLocationTitle => 'Location on karo';

  @override
  String get failed => 'Nahi hua';

  @override
  String get youWillBeResponsible => 'Zimmedari aapki hogi';

  @override
  String get deleteWishlistConfirmation =>
      'Kya aap sach mein yeh wishlist hatana chahte ho?';

  @override
  String get noReviewsAvailable => 'Abhi koi review nahi hai';

  @override
  String get noRatingsYet => 'Abhi koi rating nahi';

  @override
  String get searchForStore =>
      'Dukaan ka naam ya type search karo (mobile, kirana...)';

  @override
  String get getStarted => 'Shuru karo';

  @override
  String get next => 'Aage';

  @override
  String get introPage1Title => 'Bharose se shopping karo';

  @override
  String get introPage1Description =>
      'Bharosemand dukaanon ke hazaaron products, safe payment aur jaldi delivery ke saath.';

  @override
  String get introPage2Title => 'Apne orders track karo';

  @override
  String get introPage2Description =>
      'Live tracking dekho aur apne order ki har update pao.';

  @override
  String get introPage3Title => 'Aasaan return';

  @override
  String get introPage3Description =>
      'Pasand nahi aaya? 30 din ki return policy mein aasaani se wapas karo.';

  @override
  String get pleaseEnterAtleast2Letters => 'Please kam se kam 2 letter daalo';

  @override
  String get atleast1ItemIsRequired => 'Kam se kam 1 item zaroori hai';

  @override
  String get enterYourPhoneNumberToReceiveOtp =>
      'Apna phone number daalo, hum verify karne ke liye OTP bhejenge.';

  @override
  String get sendOtp => 'OTP bhejo';

  @override
  String get phoneNumberTooShort => 'Phone number bahut chhota hai';

  @override
  String get deliveryZones => 'Delivery zones';

  @override
  String get searchDeliveryZone => 'Delivery zone search karo';

  @override
  String get zoneDetails => 'Zone details';

  @override
  String get viewDetailsAboutDeliveryZone => 'Delivery zone ki details dekho';

  @override
  String get zoneInformation => 'Zone ki jaankari';

  @override
  String get zoneId => 'Zone ID';

  @override
  String get zoneName => 'Zone ka naam';

  @override
  String get status => 'Status';

  @override
  String get deliveryFees => 'Delivery charges';

  @override
  String get deliveryFee => 'Delivery charge';

  @override
  String get freeDeliveryAbove => 'Isse upar free delivery';

  @override
  String get perKMCharge => 'Har km ka charge';

  @override
  String get perStoreFee => 'Har dukaan ka charge';

  @override
  String get deliveryTimes => 'Delivery time';

  @override
  String get regularTimePerKM => 'Har km ka normal time';

  @override
  String get bufferTime => 'Buffer time';

  @override
  String get coverageDetails => 'Coverage details';

  @override
  String get radius => 'Radius';

  @override
  String get centerCoordinates => 'Center coordinates';

  @override
  String get boundaryPoints => 'Boundary points';

  @override
  String get handlingFee => 'Handling charge';

  @override
  String get coverageRadius => 'Coverage radius';

  @override
  String get noteThisStoreIsNOtAvailableInYourLocation =>
      'Note: Yeh dukaan aapki location pe available nahi hai.';

  @override
  String get rush => 'Rush';

  @override
  String get clearFilters => 'Filters hatao';

  @override
  String get applyFilters => 'Filters lagao';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllAsRead => 'Sab read mark karo';

  @override
  String get yourWishlistIsEmpty => 'Aapki wishlist khaali hai';

  @override
  String get createYourFirstWishlistToOrganizeAndSaveItemsYouHave =>
      'Apni pehli wishlist banao aur pasand ki cheezein save karke rakho';

  @override
  String get viewOrderDetails => 'Order details dekho';

  @override
  String get phoneNumberAlreadyRegistered =>
      'Yeh phone number pehle se registered hai';

  @override
  String get pleaseSelectAValidCountryCode => 'Please sahi country code chuno';

  @override
  String get phoneNumberAvailable => 'Yeh phone number available hai';

  @override
  String get totalItems => 'Total items';

  @override
  String get noPromoCodesAvailable => 'Koi promo code nahi hai';

  @override
  String get thereAreNoActivePromoCodeOrCouponsAvailableRightNow =>
      'Abhi koi promo code ya coupon chalu nahi hai';

  @override
  String get phoneNumberTooLong => 'Phone number bahut lamba hai';

  @override
  String get updateAvailable => 'Naya update aaya hai';

  @override
  String get forceUpdateDialogMessage =>
      'App ka naya version aa gaya hai. App chalate rehne ke liye please update karo.';

  @override
  String get doItLater => 'Baad mein karo';

  @override
  String get updateNow => 'Abhi update karo';

  @override
  String get comingSoonTitle => 'Jaldi aa raha hai';

  @override
  String get comingSoonMessage =>
      'App ka naya version taiyaar ho raha hai. Jaldi hi store pe milega.\n\nWait karne ke liye shukriya!';

  @override
  String get referralCodeHintText => 'Referral code (optional)';

  @override
  String get referAndEarn => 'Refer karo aur kamao';

  @override
  String get failedToLoadReferralData => 'Referral details load nahi hui';

  @override
  String get yourReferralCode => 'Aapka referral code';

  @override
  String get codeCopied => 'Code copy ho gaya!';

  @override
  String get appLink => 'App link';

  @override
  String get linkCopied => 'Link copy ho gaya!';

  @override
  String get howItWorks => 'Yeh kaise kaam karta hai';

  @override
  String get shareYourCode => 'Apna code share karo';

  @override
  String get sendYourReferralCodeOrAppLinkToFriends =>
      'Apna referral code ya app link doston ko bhejo.';

  @override
  String get friendSignsUp => 'Dost judta hai';

  @override
  String get theyRegisterUsingYourReferralCode =>
      'Woh aapke referral code se register karte hain.';

  @override
  String get youEarn => 'Aap kamate ho';

  @override
  String get whenTheyCompleteTheirFirstOrderYouEarn =>
      'Jab woh pehla order poora karte hain, aapko milte hain';

  @override
  String get upTo => 'max';

  @override
  String get shareNow => 'Abhi share karo';

  @override
  String get referAndEarnTitle => 'Doston ko bulao aur reward pao';

  @override
  String get referAndEarnDescription =>
      'Apne referral code se doston ko bulao. Jab woh sign up karke pehla order karenge, aapko reward milega';

  @override
  String get share => 'Share karo';

  @override
  String get subCategories => 'Sub categories';

  @override
  String get addonGroupRequiredError => 'Please kam se kam ek option chuno';

  @override
  String get editAddOnsTitle => 'Add-ons edit karo';

  @override
  String get noAddOnsAvailable => 'Is item ke liye koi add-on nahi hai';

  @override
  String get addOnsLoadError => 'Add-ons load nahi hue';

  @override
  String get addonsTitle => 'Add-ons';

  @override
  String get addonHintSelectOneRequired => '1 chuno (zaroori)';

  @override
  String get addonHintSelectOne => 'Koi bhi 1 chuno';

  @override
  String get addonHintSelectAtLeastOneRequired =>
      'Kam se kam 1 chuno (zaroori)';

  @override
  String get addonHintSelectAny => 'Jo chahiye chuno';

  @override
  String get addonRequiredBadge => 'Zaroori';

  @override
  String get addonUnavailable => 'Available nahi';

  @override
  String get yourCustomisations => 'Aapki customisations';

  @override
  String get addNewCustomisation => 'Nayi customisation add karo';

  @override
  String get verify => 'Verify karo';

  @override
  String get verified => 'Verified';

  @override
  String get pleaseVerifyEmailAndMobileBeforePlacingOrder =>
      'Order karne se pehle please apna email aur mobile number verify karo.';

  @override
  String get pleaseVerifyMobileBeforePlacingOrder =>
      'Order karne se pehle please apna mobile number verify karo.';

  @override
  String get emailVerification => 'Email verification';

  @override
  String get mobileVerification => 'Mobile verification';

  @override
  String get sendVerificationEmail => 'Verification email bhejo';

  @override
  String get resendEmail => 'Email dobara bhejo';

  @override
  String get checkVerificationStatus => 'Verification check karo';

  @override
  String get verificationLinkSentMessage =>
      'Humne aapke email pe verification link bheja hai. Verify karne ke liye use browser mein kholo.';

  @override
  String get verificationEmailSentSuccessfully =>
      'Verification email bhej diya';

  @override
  String get emailIsNowVerified => 'Aapka email verify ho gaya';

  @override
  String get emailStillNotVerified =>
      'Email abhi verify nahi hua. Please apna inbox dekho aur link kholo.';

  @override
  String get addEmail => 'Email add karo';

  @override
  String get addMobile => 'Mobile number add karo';

  @override
  String get customisable => 'Customise kar sakte ho';

  @override
  String get onlyNumbersAllowed => 'Sirf numbers daalo';

  @override
  String get verifyYourPhone => 'Apna phone number verify karo';

  @override
  String get weSentVerificationCodeTo => 'Humne verification code bheja hai';

  @override
  String get didntReceiveCode => 'Code nahi mila?';

  @override
  String get resendOtp => 'OTP dobara bhejo';

  @override
  String resendInSeconds(int seconds) {
    return '$seconds sec mein dobara bhejo';
  }

  @override
  String get recommended => 'Recommended';

  @override
  String get sponsored => 'Sponsored';

  @override
  String get repeatOrder => 'Dobara order karo';

  @override
  String get orderNote => 'Order note';

  @override
  String get noteForDeliveryPartner => 'Delivery partner ke liye note';

  @override
  String get needHelpWithOrder => 'Is order mein help chahiye?';

  @override
  String get statusPlaced => 'PLACED';

  @override
  String get statusPartiallyAccepted => 'KUCH ITEMS ACCEPT';

  @override
  String get statusConfirmed => 'CONFIRMED';

  @override
  String get statusPreparing => 'TAIYAAR HO RAHA';

  @override
  String get statusShipped => 'SHIPPED';

  @override
  String get statusOutForDelivery => 'DELIVERY PE NIKLA';

  @override
  String get statusDelivered => 'DELIVERED';

  @override
  String get statusCancelled => 'CANCELLED';

  @override
  String get statusReturned => 'RETURNED';

  @override
  String get statusFailed => 'FAILED';

  @override
  String get statusReadyForPickup => 'PICKUP KE LIYE READY';

  @override
  String get statusAssigned => 'RIDER MIL GAYA';

  @override
  String get statusPacked => 'PACKED';

  @override
  String get statusPickedUp => 'PICKED UP';

  @override
  String get heroAwaitingConfirmation => 'Dukaan ke confirm karne ka wait';

  @override
  String get heroReadyForPickup => 'Aapka order pickup ke liye ready hai';

  @override
  String get heroAssigned => 'Delivery partner mil gaya';

  @override
  String get secondaryAssigned =>
      'Delivery partner aapka order lene ja raha hai';

  @override
  String get heroPartiallyAccepted => 'Order ke kuch items accept hue';

  @override
  String get heroStorePreparing => 'Dukaan aapka order taiyaar kar rahi hai';

  @override
  String heroArrivingBy(String time) {
    return '$time tak pahunchega';
  }

  @override
  String get heroOnTheWay => 'Raste mein hai';

  @override
  String get secondaryReadyForPickup => 'Apna order lene dukaan pe jao';

  @override
  String get heroPackedReady => 'Pack hokar ready';

  @override
  String get secondaryWaitingForRider => 'Delivery partner ke aane ka wait hai';

  @override
  String get heroPickedUp => 'Dukaan se pickup ho gaya';

  @override
  String get heroDeliveredOnTime => 'Time pe deliver ho gaya';

  @override
  String get heroDelivered => 'Deliver ho gaya';

  @override
  String get heroOrderCancelled => 'Order cancel ho gaya';

  @override
  String get heroReturnedAndRefunded => 'Return hua aur refund mil gaya';

  @override
  String get heroPaymentFailed => 'Payment nahi ho paya';

  @override
  String get heroRunningLate => 'Thodi der ho rahi hai';

  @override
  String secondaryPlacedAndEta(String placed, String eta) {
    return '$placed ko kiya · pahunchega $eta';
  }

  @override
  String get secondaryUsuallyAccepted =>
      'Aam taur pe 2 min mein accept ho jata hai';

  @override
  String secondaryPartialItems(int count) {
    return '$count items nahi mile';
  }

  @override
  String itemCountAccepted(int count) {
    return '$count accept';
  }

  @override
  String itemCountPreparing(int count) {
    return '$count taiyaar ho rahe';
  }

  @override
  String itemCountRejected(int count) {
    return '$count reject';
  }

  @override
  String itemCountPending(int count) {
    return '$count baaki';
  }

  @override
  String secondaryDistanceAway(String name, String distance, int minutes) {
    return '$name $distance door hai · ~$minutes min';
  }

  @override
  String secondaryDeliveredOn(String date, String time) {
    return '$date · $time';
  }

  @override
  String secondaryCancelledByYou(String date) {
    return 'Aapne cancel kiya · $date';
  }

  @override
  String secondaryCancelledByStore(String date) {
    return 'Dukaan ne cancel kiya · $date';
  }

  @override
  String secondaryItemsReturned(int count, String date) {
    return '$count items return hue · $date';
  }

  @override
  String secondaryExpectedBy(String time) {
    return '$time tak aane ki ummeed';
  }

  @override
  String get actionTrackDelivery => 'Delivery track karo';

  @override
  String get actionTrackOrder => 'Order track karo';

  @override
  String get actionCancelOrder => 'Order cancel karo';

  @override
  String get actionReorder => 'Dobara order karo';

  @override
  String get actionReturn => 'Return karo';

  @override
  String get actionRetryPayment => 'Dobara payment karo';

  @override
  String get refundProcessing => 'Process ho raha hai';

  @override
  String get refundCredited => 'Mil gaya';

  @override
  String refundProcessingNote(String amount) {
    return '$amount 1–3 din mein aapke wallet mein aa jayenge';
  }

  @override
  String refundCreditedNote(String amount, String date) {
    return '$date ko aapke wallet mein $amount aa gaye';
  }

  @override
  String get refundStatusLabel => 'Refund status';

  @override
  String get refundLabel => 'Refund';

  @override
  String itemsCount(int count) {
    return '$count items';
  }

  @override
  String viewMoreItems(int count) {
    return '$count aur items dekho';
  }

  @override
  String get subtotalLabel => 'Subtotal';

  @override
  String qtyShort(int count) {
    return 'Qty $count';
  }

  @override
  String get otpChip => 'OTP';

  @override
  String get ratingExperience => 'Apne experience ko rating do';

  @override
  String get totalPaid => 'Total paid';

  @override
  String get totalLabel => 'Total';

  @override
  String get deliveredTo => 'Yahan deliver hua';

  @override
  String get deliveryAddress => 'Delivery address';

  @override
  String get placedOn => 'Order ki date';

  @override
  String get invoiceLabel => 'Bill';

  @override
  String get downloadLabel => 'Download karo';

  @override
  String get addressTypeHome => 'GHAR';

  @override
  String get addressTypeWork => 'OFFICE';

  @override
  String get addressTypeOther => 'OTHER';

  @override
  String get errorLoadingOrder => 'Order details load nahi hui';

  @override
  String get retryLabel => 'Dobara try karo';

  @override
  String get waitingForStoreToAccept =>
      'Dukaan ke order accept karne ka wait hai';

  @override
  String get partialOrderAccepted =>
      'Kuch items nahi mile. Please apna order check karo';

  @override
  String get trackingOrder => 'Order tracking';

  @override
  String get orderDelivered => 'Order deliver ho gaya';

  @override
  String get successfullyDelivered => 'Deliver ho gaya';

  @override
  String get orderDeliveredSuccessfully => 'Aapka order deliver ho gaya hai';

  @override
  String get shortly => 'thodi der mein';

  @override
  String get minutesLabel => 'minute';

  @override
  String get destinationLabel => 'Destination';

  @override
  String get paidLabel => 'Paid';

  @override
  String hurryOnlyLeft(int count) {
    return 'Jaldi karo! Sirf $count bache hain';
  }

  @override
  String nReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get checkOutThisProduct => 'Yeh product dekho!';

  @override
  String get information => 'Jaankari';

  @override
  String get rewards => 'Rewards';

  @override
  String get orderTransaction => 'Order transactions';

  @override
  String get authMessage =>
      'Aage badhne ke liye please login karo. Isse aapki pasand save rehti hai aur shopping aasaan hoti hai.';

  @override
  String get referralCodeTitle => 'Invite code hai?';

  @override
  String get referralCodeSubtitle =>
      'Reward pane ke liye dost ka invite code daalo. Chaho to skip bhi kar sakte ho.';

  @override
  String get referralCodeHint => 'Referral code daalo';

  @override
  String get referralCodePrefilledHint =>
      'Aapke invite link se code daal diya gaya';

  @override
  String get applyReferralCode => 'Lagao';

  @override
  String get skipReferral => 'Skip karo';

  @override
  String get referralAppliedSuccess => 'Referral code lag gaya';

  @override
  String get referralFailedRetry =>
      'Referral nahi lag paya. Please dobara try karo.';

  @override
  String get marketCategories => 'Markets';

  @override
  String get marketCategoriesDescription => 'Apne paas ke markets dekho';

  @override
  String get shopByMarketCategory => 'Market ke hisaab se kharido';

  @override
  String get browseMarkets => 'Markets dekho';

  @override
  String get storesInThisMarket => 'Is market ki dukaanein';

  @override
  String get noMarketsInYourAreaYet => 'Aapke area mein abhi koi market nahi';

  @override
  String get noMarketsInYourAreaYetDescription =>
      'Hum abhi aapke area mein nahi hain — doosri jagah ke markets dekhne ke liye location badlo.';

  @override
  String get noMarketCategoriesFound => 'Humein koi market nahi mila.';

  @override
  String get noStoresInMarket => 'Is market mein abhi koi dukaan nahi hai.';

  @override
  String storeCountOne(int count) {
    return '$count dukaan';
  }

  @override
  String storeCountOther(int count) {
    return '$count dukaanein';
  }

  @override
  String get addressCopied => 'Address copy ho gaya';

  @override
  String get copyAddress => 'Address copy karo';

  @override
  String get pickupAddressNotAvailable => 'Pickup address nahi mila';

  @override
  String get pickupOtpLoading => 'Pickup code load ho raha hai...';

  @override
  String get pickupOtpFetchFailed => 'Pickup code load nahi hua';

  @override
  String get pickupCallStore => 'Dukaan ko call karo';

  @override
  String get pickupCallFailed => 'Call nahi lag payi';

  @override
  String get pickupMapsFailed => 'Map nahi khul paya';

  @override
  String get fulfillmentSelfPickup => 'Self Pickup';

  @override
  String get fulfillmentSelfPickupSubtitle => 'Dukaan se khud le jao';

  @override
  String get fulfillmentSelfPickupUnavailable =>
      'Abhi self pickup nahi ho sakta';

  @override
  String get fulfillmentDeliverySubtitle => 'Aapke address pe normal delivery';

  @override
  String get pickupOtpTitle => 'Pickup Code';

  @override
  String get pickupOtpCopy => 'Copy karo';

  @override
  String get pickupOtpCopied => 'Code copy ho gaya';

  @override
  String get pickupAddressCopied => 'Address copy ho gaya';

  @override
  String get pickupOpenMaps => 'Rasta dekho';

  @override
  String get store => 'Dukaan';

  @override
  String get pickup => 'Pickup';

  @override
  String get meraKhata => 'Mera Khata';

  @override
  String get khataTotalDue => 'Total udhaar';

  @override
  String get khataAdvanceTotal => 'Dukaanon ke paas advance';

  @override
  String get khataEmpty => 'Abhi kisi dukaan pe aapka khata nahi hai.';

  @override
  String get khataVerifyMobile =>
      'Apna khata dekhne ke liye mobile number verify karo.';

  @override
  String get khataYouOwe => 'Aapko dena hai';

  @override
  String get khataAdvance => 'Advance';

  @override
  String get khataSettled => 'Hisaab barabar';

  @override
  String get khataUdhaar => 'Udhaar';

  @override
  String get khataPayment => 'Payment';

  @override
  String get khataAdjustment => 'Adjustment';

  @override
  String get khataOpeningBalance => 'Shuru ka baaki';

  @override
  String get khataNoEntries => 'Abhi koi entry nahi.';

  @override
  String get khataLoadFailed =>
      'Khata load nahi hua. Dobara try karne ke liye neeche kheencho.';

  @override
  String khataBalanceAfter(String amount) {
    return 'Baaki $amount';
  }

  @override
  String get deliveryOtpTitle => 'Delivery code';

  @override
  String get deliveryOtpHint =>
      'Yeh code darwaaze pe delivery partner ko batao';

  @override
  String get searchShopsHint => 'Dukaan ka naam ya type search karo';

  @override
  String get billTitle => 'Bill';

  @override
  String get billLoadFailed => 'Yeh bill nahi khul paya';

  @override
  String get billOrderOnline => 'Is dukaan se online order karo';

  @override
  String get fulfilmentPickupOnlyNote => 'Yeh dukaan sirf self pickup deti hai';

  @override
  String get selfPickupOnlyTag => 'Sirf self pickup';

  @override
  String cartPickupOnlyMixed(String store) {
    return '$store sirf self pickup deti hai, aur self pickup mein saare items ek hi dukaan ke hone chahiye. Yeh order karne ke liye doosri dukaanon ke items hatao.';
  }

  @override
  String get startNewCartTitle => 'Nayi cart shuru karein?';

  @override
  String get pickupOnlyCartConflict =>
      'Sirf self pickup wali dukaan ka saman doosri dukaan ke saman ke saath ek cart mein nahi reh sakta. Yeh item add karne ke liye cart khaali karo.';

  @override
  String get clearCartAndAdd => 'Cart khaali karke add karo';

  @override
  String get promoCodesComeLater =>
      'Dukaanein offers daalengi to yahan dikhenge.';

  @override
  String get wishlistAddAllToCart => 'Sab cart mein daalo';

  @override
  String get wishlistShareList => 'List share karo';

  @override
  String get wishlistStopSharing => 'Share karna band karo';

  @override
  String get wishlistSharingStopped =>
      'Share karna band ho gaya. Purana link ab nahi khulega.';

  @override
  String wishlistShareText(String title) {
    return 'AasYou pe meri list \"$title\" dekho:';
  }

  @override
  String wishlistItemsCount(int count) {
    return '$count items';
  }

  @override
  String wishlistAddedCount(int count) {
    return '$count items cart mein daale gaye';
  }

  @override
  String wishlistAlreadyInCartCount(int count) {
    return '$count pehle se cart mein hain';
  }

  @override
  String get wishlistNothingAdded =>
      'Koi bhi item cart mein nahi daala ja saka.';

  @override
  String get wishlistCouldNotAdd => 'Yeh nahi daale ja sake';

  @override
  String get wishlistGoToCart => 'Cart dekho';

  @override
  String get wishlistReasonOutOfStock => 'Stock khatam';

  @override
  String get wishlistReasonStoreClosed => 'Dukaan abhi order nahi le rahi';

  @override
  String get wishlistReasonNotDeliverable =>
      'Dukaan aapki location pe delivery nahi karti';

  @override
  String get wishlistReasonCartConflict =>
      'Aapki cart ke baaki saman ke saath nahi ja sakta';

  @override
  String get wishlistReasonCartFull => 'Aapki cart bhar gayi hai';

  @override
  String get wishlistReasonChooseVariant =>
      'Option chunne ke liye product kholo';

  @override
  String get wishlistReasonUnavailable => 'Abhi available nahi';

  @override
  String get sharedWishlistTitle => 'Shared list';

  @override
  String get sharedWishlistNote =>
      'Yeh list aapke saath share ki gayi hai. Aap yeh items apni cart mein daal sakte ho.';

  @override
  String get sharedWishlistNotFound => 'Yeh shared list ab available nahi hai.';

  @override
  String get sharedWishlistLoginToAdd =>
      'Yeh items cart mein daalne ke liye login karo';

  @override
  String get parcelTrackTitle => 'Parcel tracking';

  @override
  String parcelSentBy(String store) {
    return '$store ne aapke liye parcel bheja hai';
  }

  @override
  String parcelForStore(String store) {
    return '$store ke liye parcel';
  }

  @override
  String get parcelStatusPending => 'Rider dhoondh rahe hain';

  @override
  String get parcelStatusAssigned => 'Rider pickup ke liye ja raha hai';

  @override
  String get parcelStatusPickedUp => 'Raste mein';

  @override
  String get parcelStatusDelivered => 'Deliver ho gaya';

  @override
  String get parcelStatusCancelled => 'Cancel ho gaya';

  @override
  String parcelRider(String name) {
    return 'Rider: $name';
  }

  @override
  String parcelEta(int minutes) {
    return 'Lagbhag $minutes min mein pahunchega';
  }

  @override
  String parcelCodDue(String amount) {
    return 'Delivery pe $amount dena hai';
  }

  @override
  String parcelCodPaid(String amount) {
    return '$amount ka payment ho gaya';
  }

  @override
  String get parcelLoadFailed =>
      'Parcel nahi mila ya abhi load nahi hua. Link check karke dobara try karo.';

  @override
  String get cmnAdjustPhoto => 'Photo adjust karo';

  @override
  String get cmnAdjustProfilePhoto => 'Profile photo adjust karo';

  @override
  String get cmnDone => 'Ho gaya';

  @override
  String get cmnCouldntOpenPhoto =>
      'Yeh photo nahi khul payi — doosri photo chuno';

  @override
  String get cmnCropHint =>
      'Hilane ke liye drag karo, zoom ke liye pinch karo ya slider chalao.';

  @override
  String get cmnUpdateRequired => 'Update zaroori hai';

  @override
  String get cmnUpdateRequiredMessage =>
      'App use karte rehne ke liye please app update karo.';

  @override
  String get cmnUpdateAvailableMessage =>
      'App ka naya version aa gaya hai. Kya aap update karna chahte ho?';

  @override
  String get cmnUnknown => 'Anjaan';

  @override
  String get cmnInvalidTab => 'Galat tab';

  @override
  String get cmnNoValuesAvailable => 'Koi option available nahi hai';

  @override
  String get cmnNoCategoriesAvailable => 'Koi category available nahi hai';

  @override
  String get cmnNoBrandsAvailable => 'Koi brand available nahi hai';

  @override
  String get cmnFailedToLoadCategories => 'Categories load nahi huin';

  @override
  String get cmnFailedToLoadBrands => 'Brands load nahi hue';

  @override
  String get cmnBrands => 'Brands';

  @override
  String cmnPercentOff(int percent) {
    return '$percent% off';
  }

  @override
  String get cmnSortBy => 'Sort karo';

  @override
  String get cmnSortTopRated => 'Sabse zyada rating wale';

  @override
  String get cmnSortBestSeller => 'Sabse zyada bikne wale';

  @override
  String get cmnSortFeatured => 'Featured';

  @override
  String get cmnJustNow => 'Abhi abhi';

  @override
  String get cmnYesterday => 'Kal';

  @override
  String cmnDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count din pehle',
      one: '1 din pehle',
    );
    return '$_temp0';
  }

  @override
  String cmnHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ghante pehle',
      one: '1 ghanta pehle',
    );
    return '$_temp0';
  }

  @override
  String cmnMinutesAgo(int count) {
    return '$count min pehle';
  }

  @override
  String get cmnMaintenanceTitle => 'Hum jaldi hi wapas aayenge!';

  @override
  String get cmnMaintenanceDescription =>
      'Behtar service dene ke liye humara system abhi maintenance mein hai. Hum thodi der mein wapas aa jayenge.';

  @override
  String get cmnOfflineDescription =>
      'Lagta hai aap offline ho. Apna network check karo aur dobara try karo.';

  @override
  String get cmnStillOffline =>
      'Abhi bhi offline ho. Apna connection check karo aur dobara try karo.';

  @override
  String get cmnChecking => 'Check ho raha hai…';

  @override
  String get cmnUnknownStore => 'Anjaan dukaan';

  @override
  String get cmnFollow => 'Follow karo';

  @override
  String get cmnUnfollow => 'Unfollow karo';

  @override
  String get cmnAdBadge => 'Ad';

  @override
  String get cmnNoAddress => 'Address nahi hai';

  @override
  String cmnCartItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ITEMS',
      one: '1 ITEM',
    );
    return '$_temp0';
  }

  @override
  String get cmnDefaultLocation => 'Default Location';

  @override
  String get cmnCouldNotClearCart => 'Cart khaali nahi ho payi';

  @override
  String get cmnFailedToAddItemToCart => 'Item cart mein add nahi hua';

  @override
  String get cmnMarkets => 'Markets';

  @override
  String get cmnDemoModeNotAllowed => 'Demo mode mein yeh kaam nahi ho sakta.';

  @override
  String get cmnDemoModeLocation =>
      'Demo mode on hai. Location apne aap default ho jayegi.';

  @override
  String get cmnMonthJan => 'Jan';

  @override
  String get cmnMonthFeb => 'Feb';

  @override
  String get cmnMonthMar => 'Mar';

  @override
  String get cmnMonthApr => 'Apr';

  @override
  String get cmnMonthMay => 'May';

  @override
  String get cmnMonthJun => 'Jun';

  @override
  String get cmnMonthJul => 'Jul';

  @override
  String get cmnMonthAug => 'Aug';

  @override
  String get cmnMonthSep => 'Sep';

  @override
  String get cmnMonthOct => 'Oct';

  @override
  String get cmnMonthNov => 'Nov';

  @override
  String get cmnMonthDec => 'Dec';

  @override
  String get cmnReturnRequested => 'Return request bhej di gayi hai';

  @override
  String get cmnReturnPickupScheduled =>
      'Pickup tay ho gaya! Delivery partner jaldi hi aapko call karega';

  @override
  String get cmnReturnPartnerOnTheWay =>
      'Delivery partner aapka return lene ke liye nikal chuka hai';

  @override
  String get cmnReturnPickedUp => 'Aapka return utha liya gaya hai';

  @override
  String get cmnReturnPickupFailed =>
      'Pickup nahi ho paya. Jaldi hi dobara tay kiya jayega';

  @override
  String get cmnReturnApprovedWaiting =>
      'Return approve ho gaya! Pickup tay hone ka intezaar hai';

  @override
  String get cmnReturnCollected =>
      'Return le liya gaya hai aur warehouse ja raha hai';

  @override
  String get cmnReturnReceivedWarehouse =>
      'Warehouse mein return mil gaya hai. Aapka refund process ho raha hai...';

  @override
  String cmnReturnRefunded(String amount) {
    return '₹$amount refund ho gaya!';
  }

  @override
  String get cmnReturnRejected => 'Dukaandaar ne return request mana kar di';

  @override
  String get cmnReturnCancelled => 'Return request cancel ho gayi hai.';

  @override
  String get cmnReturnReceivedBySeller => 'Dukaandaar ko mil gaya';

  @override
  String get cmnCompleted => 'Poora hua';

  @override
  String get cmnReturnInProgress => 'Return chal raha hai';

  @override
  String get cmnCouldNotLaunchDialer => 'Dialer nahi khul paya';

  @override
  String get cmnServerNotResponding =>
      'Kuch gadbad ho gayi, server jawab nahi de raha';

  @override
  String get cmnServerError => 'Server mein gadbad hai';

  @override
  String cmnServerErrorWithMessage(String message) {
    return 'Server mein gadbad: $message';
  }

  @override
  String get cmnDownloadedFileEmpty =>
      'Download ki gayi file khaali hai ya mili nahi';

  @override
  String get cmnServerReturnedHtml =>
      'Server ne PDF ki jagah HTML bheja. Login ya link check karo.';

  @override
  String get cmnNotifChannelName => 'Custom Sound Notifications';

  @override
  String get cmnNotifChannelDescription =>
      'Orders aur updates ke liye custom sound wale notifications';

  @override
  String get cmnNoTitle => 'Koi title nahi';

  @override
  String get cmnNoBody => 'Koi message nahi';

  @override
  String cmnSampleAddress(String lat, String lng) {
    return 'Sample Address, $lat, $lng';
  }

  @override
  String get cmnAddressUpdated => 'Address update ho gaya';

  @override
  String get cmnFailedToUpdateAddress => 'Address update nahi hua';

  @override
  String get cmnFailedToRemoveAddress => 'Address hata nahi paya';

  @override
  String get cmnFailedToAddAddress => 'Address add nahi hua';

  @override
  String get cmnFailedToGetAddressList => 'Address list load nahi hui';

  @override
  String get cmnFailedToRemoveItemFromCart => 'Item cart se hata nahi paya';

  @override
  String get cmnFailedToCheckDeliveryZone => 'Delivery zone check nahi hua';

  @override
  String get cmnNoNotifications => 'Koi notification nahi';

  @override
  String get cmnAllCaughtUp =>
      'Aapne sab dekh liya! Naye updates ke liye baad mein check karo.';

  @override
  String get cmnNotification => 'Notification';

  @override
  String get cmnFailedToFetchNotifications => 'Notifications load nahi hue';

  @override
  String get cmnFailedToMarkAsRead => 'Read mark nahi ho paya';

  @override
  String get cmnFailedToMarkAllAsRead => 'Sab read mark nahi hue';

  @override
  String cmnNotifItemReturn(String id, String status) {
    return 'Item #$id • Status: $status';
  }

  @override
  String cmnNotifSettlementSettled(String reference, String settledAt) {
    return 'Reference: $reference • Settle hua: $settledAt';
  }

  @override
  String cmnNotifWalletTransaction(String id, String type, String status) {
    return 'Transaction #$id • Type: $type • Status: $status';
  }

  @override
  String cmnNotifStatement(String id, String type) {
    return 'Statement #$id • Type: $type';
  }

  @override
  String cmnNotifWithdrawalRequest(String id, String status) {
    return 'Request #$id • Status: $status';
  }

  @override
  String get cmnWishlistAddFailed => 'Wishlist mein add nahi hua';

  @override
  String get cmnWishlistUpdateFailed => 'Update nahi hua';

  @override
  String get cmnWishlistDeleteFailed => 'Delete nahi hua';

  @override
  String get cmnWishlistRemoveFailed => 'Hata nahi paya';

  @override
  String get cmnProductRemovedFromWishlist =>
      'Product wishlist se hata diya gaya';

  @override
  String get cmnUnnamedWishlist => 'Bina naam ki wishlist';

  @override
  String get cmnUpdateWishlistName => 'Apni wishlist ka naam badlo';

  @override
  String get cmnWishlistDeleteWarning =>
      'Isse poora karne ki zimmedari aapki hogi.';

  @override
  String get cmnStatusActive => 'Chalu';

  @override
  String get cmnStatusInactive => 'Band';

  @override
  String get cmnZoneCenter => 'Zone ka center';

  @override
  String get cmnZoneCenterPoint => 'Delivery zone ka center point';

  @override
  String get cmnFailedToFetchZoneDetail => 'Zone ki detail load nahi hui';

  @override
  String cmnMinutesValue(String value) {
    return '$value min';
  }

  @override
  String get cmnNoReferralCode => 'KOI CODE NAHI';

  @override
  String cmnReferralShareMessage(String code, String appName, String link) {
    return 'Hey! $appName join karne ke liye mera referral code *$code* use karo.\n\nAbhi download karo: $link';
  }

  @override
  String get cmnOurApp => 'hamara app';

  @override
  String get cmnShareReferralTitle => 'Referral code share karo';

  @override
  String get cmnContentComingSoon => 'Content jaldi aayega';

  @override
  String get cmnUpdatingThisPage =>
      'Hum yeh page update kar rahe hain. Baad mein dekhna.';

  @override
  String get cmnSupportRequestSubject => 'Support Request';

  @override
  String get cmnNoName => 'Naam nahi hai';

  @override
  String get cmnNoEmail => 'Email nahi hai';

  @override
  String get cmnFailedToGetUserProfile => 'Profile load nahi hui';

  @override
  String get cmnFailedToSendVerificationEmail =>
      'Verification email nahi bheja ja saka';

  @override
  String get authLoginSuccessful => 'Login ho gaya';

  @override
  String get authLoginFailed => 'Login nahi hua';

  @override
  String get authRegisterSuccessful => 'Registration ho gaya';

  @override
  String get authRegisterFailed => 'Registration nahi hua';

  @override
  String get authMobileAlreadyRegistered =>
      'Yeh mobile number pehle se registered hai. Doosra number daalo ya login karo.';

  @override
  String get authVerificationFailed => 'Verification nahi hua';

  @override
  String get authVerificationFailedTryAgain =>
      'Verification nahi hua. Dobara try karo.';

  @override
  String get authOtpIncorrect => 'OTP galat hai. Dobara try karo.';

  @override
  String get authOtpExpired => 'OTP ka time khatam ho gaya. Naya OTP mangao.';

  @override
  String get authSessionInvalid =>
      'Yeh verification ab kaam nahi karega. Naya OTP mangao.';

  @override
  String get authNetworkError =>
      'Network problem hai. Apna internet check karo.';

  @override
  String get authTooManyRequestsMinutes =>
      'Bahut baar try ho gaya. Kuch minute baad dobara try karo.';

  @override
  String get authTooManyRequestsLater =>
      'Bahut baar try ho gaya. Baad mein try karo.';

  @override
  String get authPhoneFormatInvalid => 'Phone number sahi nahi hai.';

  @override
  String get authPhoneFormatIncorrect =>
      'Phone number sahi nahi hai. Country code ke saath sahi number daalo.';

  @override
  String get authUnableToSendOtp => 'Abhi OTP nahi bhej paye. Dobara try karo.';

  @override
  String get authPhoneAuthDisabled =>
      'Phone number se login abhi chalu nahi hai.';

  @override
  String get authSmsQuotaExceeded =>
      'Aaj ki SMS limit poori ho gayi. Kal try karo.';

  @override
  String get authSocialLoginFailed => 'Login nahi hua';

  @override
  String get authTruecallerFailedUseOtp =>
      'Truecaller se login nahi hua. OTP se login karo.';

  @override
  String get authOpeningTruecaller => 'Truecaller khul raha hai…';

  @override
  String get authContinueWithTruecaller => 'Truecaller se aage badho';

  @override
  String authContinueAsGuest(String guest) {
    return '$guest ban ke aage badho';
  }

  @override
  String get authGuest => 'Guest';

  @override
  String get authBecomeSeller => 'Apni dukaan jodo';

  @override
  String get authTagline => 'Market se direct, aapke ghar tak';

  @override
  String get authResetLinkSent =>
      'Password reset link aapke email pe bhej diya';

  @override
  String get authUserNotFoundEmail => 'Is email se koi account nahi mila.';

  @override
  String get authResetLinkFailed => 'Link nahi bhej paye';

  @override
  String get authForgotPasswordDescription =>
      'Tension mat lo! Apna email daalo, hum password reset ka tareeka bhej denge.';

  @override
  String get authSending => 'Bhej rahe hain...';

  @override
  String get authSendResetLink => 'Reset link bhejo';

  @override
  String get introAllInOneTitle => 'Sab kuch ek hi app mein';

  @override
  String get introAllInOneBody =>
      'Electronics, fashion, mandi, malls, bakery aur building material — sab local dukaanein ek jagah.';

  @override
  String get introFastTitle => 'Aapke area tak, super fast';

  @override
  String get introFastBody =>
      'Sirf paas ki dukaanein dikhengi — aapke address pe sabse jaldi delivery.';

  @override
  String get introLoginTitle => '10 second mein login';

  @override
  String get introLoginBody =>
      'Phone number daalo, OTP daalo, ho gaya. Account nahi? Apne aap ban jayega.';

  @override
  String get langPickerTitle => 'Apni bhasha chuno';

  @override
  String get langPickerSubtitle =>
      'Ise kabhi bhi Account > Bhasha mein jaake badal sakte ho.';

  @override
  String get langContinue => 'Aage badho';

  @override
  String get ordStatusPending => 'Pending';

  @override
  String get ordStatusAwaitingStoreResponse => 'Dukaan ke jawab ka intezaar';

  @override
  String get ordStatusAccepted => 'Accept ho gaya';

  @override
  String get ordStatusRejected => 'Reject ho gaya';

  @override
  String get ordStatusPreparing => 'Taiyaar ho raha hai';

  @override
  String get ordStatusCollected => 'Collect ho gaya';

  @override
  String get ordStatusReturned => 'Return ho gaya';

  @override
  String get ordStatusRefunded => 'Refund ho gaya';

  @override
  String get ordStatusCancelled => 'Cancel ho gaya';

  @override
  String get ordStatusPlaced => 'Order ho gaya';

  @override
  String get ordStatusPartiallyAccepted => 'Kuch items accept hue';

  @override
  String get ordStatusConfirmed => 'Confirm ho gaya';

  @override
  String get ordStatusPacked => 'Pack ho gaya';

  @override
  String get ordStatusReadyForPickup => 'Pickup ke liye ready';

  @override
  String get ordStatusPickedUp => 'Pickup ho gaya';

  @override
  String get ordStatusAssigned => 'Delivery partner mil gaya';

  @override
  String get ordStatusShipped => 'Bhej diya gaya';

  @override
  String get ordStatusOutForDelivery => 'Delivery ke liye nikal chuka hai';

  @override
  String get ordStatusRejectedBySeller => 'Dukaan ne reject kiya';

  @override
  String get ordStatusAcceptedBySeller => 'Dukaan ne accept kiya';

  @override
  String get ordDateLast30Minutes => 'Pichhle 30 minute';

  @override
  String get ordDateLast1Hour => 'Pichhla 1 ghanta';

  @override
  String get ordDateLast5Hours => 'Pichhle 5 ghante';

  @override
  String get ordDateLast1Day => 'Pichhla 1 din';

  @override
  String get ordDateLast7Days => 'Pichhle 7 din';

  @override
  String get ordDateLast30Days => 'Pichhle 30 din';

  @override
  String get ordDateLast365Days => 'Pichhle 365 din';

  @override
  String get ordBilling => 'Billing';

  @override
  String get ordBillingOnline => 'Online';

  @override
  String get ordBillingOffline => 'Offline';

  @override
  String get ordBillingKhata => 'Khata';

  @override
  String get ordClearAll => 'Sab hatao';

  @override
  String get ordDateRange => 'Date range';

  @override
  String get ordSortBy => 'Sort karo';

  @override
  String get ordPayKhataStore => 'Khata (Udhaar) · Dukaan';

  @override
  String get ordPayCashStore => 'Cash · Dukaan';

  @override
  String get ordPayUpiStore => 'UPI · Dukaan';

  @override
  String get ordPayStoreBilling => 'Dukaan ka bill';

  @override
  String get ordUnknownStore => 'Anjaan dukaan';

  @override
  String get ordUnknownProduct => 'Anjaan product';

  @override
  String ordProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Products',
      one: '1 Product',
    );
    return '$_temp0';
  }

  @override
  String ordRejectionReason(String reason) {
    return 'Wajah: $reason';
  }

  @override
  String ordAttachmentsCount(int count) {
    return 'Attachments ($count)';
  }

  @override
  String get ordFileTypeImage => 'Photo';

  @override
  String get ordFileTypeFile => 'File';

  @override
  String ordDeliveryToType(String type) {
    return '$type pe delivery';
  }

  @override
  String get ordDeliveredThankYou =>
      'Aapka order deliver ho gaya hai. Hamein chunne ke liye shukriya!';

  @override
  String get ordDeliveryPartnerWillBeAssigned =>
      'Aapka order pack hote hi hum delivery partner laga denge';

  @override
  String get ordTrackYourOrder => 'Apna order track karo';

  @override
  String get ordProductUnavailable =>
      'Yeh product ab available nahi hai ya hata diya gaya hai.';

  @override
  String ordImageRulesNote(int max, String formats, String size) {
    return '• Max $max photos • $formats • har photo $size tak';
  }

  @override
  String get ordReturnDeadlinePassed =>
      'Is item ki return ki aakhri tareekh nikal chuki hai.';

  @override
  String ordReturnDeadlineCrossed(String date) {
    return 'Return ki aakhri tareekh $date ko nikal gayi.';
  }

  @override
  String get ordCopyOrderId => 'Order ID copy karo';

  @override
  String get ordReviewImages => 'Review ki photos';

  @override
  String get ordDeliveryHero => 'Delivery Hero';

  @override
  String get ordSearchTransactionsHint =>
      'Order ID ya payment ID se dhoondo...';

  @override
  String get ordDateAndTime => 'Date aur time';

  @override
  String get ordPaymentId => 'Payment ID';

  @override
  String get ordCopy => 'Copy karo';

  @override
  String get ordPaymentPending => 'Payment baaki hai';

  @override
  String get ordPaymentReceived => 'Payment mil gaya';

  @override
  String get ordPaymentAttempted => 'Payment ki koshish hui';

  @override
  String ordOrderNumber(String id) {
    return 'Order #$id';
  }

  @override
  String ordTodayAt(String time) {
    return 'Aaj, $time';
  }

  @override
  String ordYesterdayAt(String time) {
    return 'Kal, $time';
  }

  @override
  String get ordUnknown => 'Anjaan';

  @override
  String get ordPayMethodCard => 'Card';

  @override
  String get ordPayStatusSuccess => 'Success';

  @override
  String get ordPayStatusCompleted => 'Poora hua';

  @override
  String get ordJustNow => 'Abhi abhi';

  @override
  String get ordYesterday => 'Kal';

  @override
  String ordMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min pehle',
      one: '1 min pehle',
    );
    return '$_temp0';
  }

  @override
  String ordHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ghante pehle',
      one: '1 ghanta pehle',
    );
    return '$_temp0';
  }

  @override
  String ordDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count din pehle',
      one: '1 din pehle',
    );
    return '$_temp0';
  }

  @override
  String ordWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hafte pehle',
      one: '1 hafta pehle',
    );
    return '$_temp0';
  }

  @override
  String get ordWalletTransaction => 'Wallet transaction';

  @override
  String get ordPaymentOptions => 'Payment ke tareeke';

  @override
  String get ordPaymentCompletedSuccessfully => 'Payment ho gaya';

  @override
  String get ordPaymentFailedTryAgain =>
      'Payment nahi ho paya. Dobara try karo.';

  @override
  String ordUnexpectedError(String error) {
    return 'Kuch gadbad ho gayi: $error';
  }

  @override
  String get ordPaymentMethodNotSupported =>
      'Yeh payment tareeka abhi chalu nahi hai';

  @override
  String ordPaymentFailedWithError(String error) {
    return 'Payment nahi ho paya: $error';
  }

  @override
  String get ordRazorpayIntegrationPending => 'Razorpay abhi chalu nahi hai';

  @override
  String ordRazorpayPaymentFailed(String error) {
    return 'Razorpay payment nahi ho paya: $error';
  }

  @override
  String get ordPaymentCancelledExternalWallet =>
      'Payment cancel ho gaya - bahari wallet chuna gaya';

  @override
  String get ordStripeNotConfigured => 'Stripe abhi set nahi hai';

  @override
  String get ordPaystackNotConfigured => 'Paystack abhi set nahi hai';

  @override
  String get ordInvalidPaymentResponse => 'Payment ka jawab sahi nahi hai';

  @override
  String get ordPaymentCancelled => 'Payment cancel ho gaya';

  @override
  String get ordFailedToCreateOrder => 'Order nahi ban paya';

  @override
  String get ordAccessCodeNotReceived => 'Server se access code nahi mila';

  @override
  String ordPaystackPaymentFailed(String error) {
    return 'Paystack payment nahi ho paya: $error';
  }

  @override
  String get ordFailedToAddFeedback => 'Feedback add nahi hua';

  @override
  String get ordFailedToUpdateFeedback => 'Feedback update nahi hua';

  @override
  String get ordFailedToDeleteFeedback => 'Feedback delete nahi hua';

  @override
  String get ordUnknownError => 'Kuch gadbad ho gayi';

  @override
  String get shopSyncingCart => 'Cart sync ho rahi hai...';

  @override
  String get shopItem => 'Item';

  @override
  String shopAttachmentRequiredFor(String products) {
    return 'Inke liye attachment zaroori hai:\n$products\nZaroori file add karo.';
  }

  @override
  String get shopSelectDeliveryAddress => 'Delivery address chuno';

  @override
  String get shopNoPhone => 'Phone number nahi hai';

  @override
  String get shopFailedToLoadAddresses => 'Address load nahi hue';

  @override
  String get shopNoAddressesFound => 'Koi address nahi mila';

  @override
  String get shopAddNewAddressToContinue =>
      'Aage badhne ke liye naya address add karo';

  @override
  String shopDiscountPercentOff(String amount) {
    return '$amount% OFF';
  }

  @override
  String shopDiscountCashback(String amount) {
    return '$amount CASHBACK';
  }

  @override
  String shopDiscountInstant(String amount) {
    return '$amount INSTANT';
  }

  @override
  String shopDiscountOff(String amount) {
    return '$amount OFF';
  }

  @override
  String get shopApplied => 'Lag gaya';

  @override
  String get shopFastestOption => 'Sabse fast option';

  @override
  String get shopCurrentlyClosed => 'Abhi band hai';

  @override
  String shopProductCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Products',
      one: '1 Product',
    );
    return '$_temp0';
  }

  @override
  String get shopAttachments => 'Attachments';

  @override
  String get shopAddMoreAttachments => 'Aur attachments add karo';

  @override
  String get shopViewAttachment => 'Attachment dekho';

  @override
  String get shopAddAttachment => 'Attachment add karo';

  @override
  String get shopChooseFileType => 'Upload karne ke liye file ka type chuno';

  @override
  String get shopCouldNotGetFilePath => 'File ka path nahi mil paya';

  @override
  String get shopUnknownStore => 'Anjaan dukaan';

  @override
  String get shopGstInvoiceBusiness => 'GST bill (business purchase ke liye)';

  @override
  String get shopGstinHint => 'GSTIN (jaise 22AAAAA0000A1Z5)';

  @override
  String get shopBusinessNameHint =>
      'Business / legal naam (GSTIN ke hisaab se)';

  @override
  String get shopInvalidGstin => '15 character ka sahi GSTIN daalo.';

  @override
  String get shopAddOrderNote => 'Order note add karo';

  @override
  String get shopOrderNoteHelp =>
      'Dukaan ke liye koi khaas baat (jaise delivery ka time, nazuk saman, etc.)';

  @override
  String get shopNotDeliverableHere =>
      'Is location par delivery nahi ho sakti.';

  @override
  String shopItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get shopUnknownProduct => 'Anjaan product';

  @override
  String get shopUseWalletBalance => 'Wallet balance use karo';

  @override
  String get shopAvailableBalance => 'Available balance';

  @override
  String get shopWalletAmountUsed => 'Wallet balance kitna use hua';

  @override
  String get shopRemainingWalletBalance => 'Wallet mein bacha balance';

  @override
  String get shopInsufficientWalletBalance => 'Wallet mein balance kam hai';

  @override
  String get shopPickupOnlyNotAdded =>
      'Kuch items add nahi hue: jo dukaan sirf self pickup deti hai, uska cart doosri dukaan ke saath nahi chal sakta.';

  @override
  String get shopFailedToGetCurrentLocation => 'Current location nahi mil payi';

  @override
  String get shopNoResultFound => 'Kuch nahi mila';

  @override
  String get shopLocationDataNotAvailable => 'Location ki jaankari nahi mili';

  @override
  String shopFailedToFetchLocationDetails(int code) {
    return 'Location ki jaankari load nahi hui (HTTP $code)';
  }

  @override
  String shopErrorFetchingDetails(String error) {
    return 'Jaankari load karne mein gadbad hui: $error';
  }

  @override
  String get shopQuickAccess => 'Quick access';

  @override
  String get shopOpen => 'Khula hai';

  @override
  String get shopOpenNow => 'Abhi khula hai';

  @override
  String get shopMarketsNearYou => 'Aapke paas ke markets';

  @override
  String get shopDiscoverMarketsNearLocation =>
      'Apni location ke paas ke markets dekho';

  @override
  String get shopFollowedShops => 'Follow ki hui dukaanein';

  @override
  String shopSearchTermHint(String term) {
    return '\"$term\" dhoondo';
  }

  @override
  String get shopFailedToSubmitFeedback => 'Feedback bheja nahi ja saka';

  @override
  String get shopFailedToUpdateFeedback => 'Feedback update nahi ho paya';

  @override
  String get shopFailedToDeleteFeedback => 'Feedback delete nahi ho paya';

  @override
  String get shopCustomer => 'Customer';

  @override
  String get shopProductsPlus120 => '120+ Products';

  @override
  String shopRatingWithReviews(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Reviews',
      one: '1 Review',
    );
    return '$rating ($_temp0)';
  }

  @override
  String shopRatingDotReviews(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Reviews',
      one: '1 Review',
    );
    return '$rating  •  $_temp0';
  }

  @override
  String shopShareStoreText(String storeName, String url) {
    return '$storeName ko AasYou par dekho — $url';
  }

  @override
  String get shopDirections => 'Rasta dekho';

  @override
  String get shopCall => 'Call karo';

  @override
  String get shopFilter => 'Filter';

  @override
  String get shopFollow => 'Follow karo';

  @override
  String get shopFollowing => 'Follow kar rahe ho';

  @override
  String get shopReviewsLoadFailed =>
      'Reviews load nahi hue, thodi der baad dekho.';

  @override
  String get shopNoAddress => 'Address nahi hai';

  @override
  String get shopShareProduct => 'Product share karo';

  @override
  String get shopKeyFeatures => 'Khaas baatein';

  @override
  String get shopSeller => 'Seller';

  @override
  String get shopFeature => 'Feature';

  @override
  String get shopVideo => 'VIDEO';

  @override
  String shopPercentOff(String percent) {
    return '$percent% off';
  }

  @override
  String shopUnitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Units',
      one: '1 Unit',
    );
    return '$_temp0';
  }

  @override
  String shopItemsText(String count) {
    return '$count items';
  }

  @override
  String get shopRecentlyViewed => 'Haal mein dekhe gaye';

  @override
  String get a11yIncreaseQuantity => 'Quantity badhayein';

  @override
  String get a11yDecreaseQuantity => 'Quantity kam karein';

  @override
  String get a11yShowPassword => 'Password dikhayein';

  @override
  String get a11yHidePassword => 'Password chhupayein';

  @override
  String get a11yVoiceSearch => 'Bolkar khojein';

  @override
  String get a11yCallDeliveryPartner => 'Delivery partner ko call karein';

  @override
  String get a11yClearText => 'Text mitayein';

  @override
  String get a11yVeg => 'Shakahari';

  @override
  String get a11yNonVeg => 'Maansahari';

  @override
  String a11yAddToWishlist(String wishlistName) {
    return '$wishlistName mein jodein';
  }

  @override
  String a11yRemoveFromWishlist(String wishlistName) {
    return '$wishlistName se hatayein';
  }

  @override
  String get dsViewAll => 'Sab dekhein';

  @override
  String get dsBack => 'Wapas';

  @override
  String get dsMoreOptions => 'Aur options';

  @override
  String get dsRemove => 'Hatayein';

  @override
  String get dsRequired => 'zaroori';

  @override
  String get dsSelectOption => 'Ek option chunein';

  @override
  String get dsUpload => 'Upload karein';

  @override
  String get dsUnread => 'bina padha';

  @override
  String dsAddToCart(String name) {
    return '$name cart mein jodein';
  }

  @override
  String dsInCart(int count) {
    return 'Cart mein $count';
  }

  @override
  String dsPercentOff(int percent) {
    return '$percent% off';
  }

  @override
  String dsPriceA11y(String price, String mrp) {
    return 'Keemat $price, MRP $mrp';
  }

  @override
  String dsItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get dsViewCart => 'Cart dekhein';

  @override
  String dsYouSave(String amount) {
    return 'Aapki bachat $amount';
  }

  @override
  String dsDistanceKm(String distance) {
    return '$distance km';
  }

  @override
  String get dsOpenNow => 'Khula hai';

  @override
  String dsRatingA11y(String rating) {
    return '5 mein se $rating rating';
  }

  @override
  String dsDeliveryIn(String minutes) {
    return '$minutes min mein delivery';
  }

  @override
  String get dsStepDone => 'Ho gaya';

  @override
  String get dsStepNow => 'Chal raha hai';

  @override
  String get dsStepPending => 'Baaki hai';

  @override
  String dsVariantOptions(int count) {
    return '$count options';
  }

  @override
  String get dsShopByCategory => 'Category se khareedein';

  @override
  String get dsStoresNearYou => 'Aapke paas ki dukanein';

  @override
  String get dsBillTotal => 'Bill ka total';

  @override
  String get dsItemsTotal => 'Items ka total';

  @override
  String get dsProceedToPay => 'Payment karein';

  @override
  String dsSoldBy(String store) {
    return '$store bech raha hai';
  }

  @override
  String get cartAddMoreItems => 'Aur items jodein';

  @override
  String get pdpAddToCart => 'Cart me daalein';

  @override
  String pdpRatingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ratings',
      one: '1 rating',
    );
    return '$_temp0';
  }

  @override
  String get pdpSoldByCaption => 'Bechne wale';

  @override
  String pdpPhotoOf(int current, int total) {
    return 'Photo $current / $total';
  }

  @override
  String get acctSignInHint =>
      'Apne orders, wallet aur bahut kuch dekhne ke liye login karein';

  @override
  String get acctGroupShopping => 'Shopping aur payments';

  @override
  String get acctGroupPreferences => 'Preferences';

  @override
  String get acctGroupHelp => 'Help aur policies';

  @override
  String get acctWalletSub => 'Balance aur paise jodein';

  @override
  String get acctReferSub => 'Doston ko bulayein aur reward payein';

  @override
  String get acctOrderTxnSub => 'Aapke orders ke payments';

  @override
  String get acctSupportSub => 'Hamein call ya email karein';

  @override
  String get acctRefreshBalance => 'Balance refresh karein';

  @override
  String get acctWalletBalanceHint =>
      'Orders ke payment mein balance use karein';

  @override
  String get acctQuickAmounts => 'Jaldi amount chunein';

  @override
  String acctCouponSaveFlat(String amount) {
    return '$amount bachayein';
  }

  @override
  String acctCouponPercentOff(String percent) {
    return '$percent% off';
  }

  @override
  String acctCouponPercentUpTo(String percent, String amount) {
    return '$percent% off, max $amount tak';
  }

  @override
  String acctCouponMinOrder(String amount) {
    return 'Minimum order $amount';
  }

  @override
  String acctCouponValidTill(String date) {
    return '$date tak valid';
  }

  @override
  String get acctCopyCode => 'Code copy karein';

  @override
  String get acctReferFriendsJoined => 'Jude dost';

  @override
  String get acctReferTotalEarned => 'Aapki kamai';

  @override
  String get acctReferYourCode => 'Aapka referral code';

  @override
  String get acctPaymentSelectHint => 'Payment ka tareeka chunein';

  @override
  String get acctPaymentAddMoneyFor => 'Wallet mein jod rahe hain';

  @override
  String get b6LoginSellerHint => 'Dukaan hai? AasYou par bechein';

  @override
  String get b6LoginTerms =>
      'Aage badhne par aap hamari Terms & Conditions aur Privacy Policy maante hain.';

  @override
  String get b6IntroShopsTitle => 'Apne paas ki dukaanon se kharidein';

  @override
  String get b6IntroShopsBody =>
      'Kirana, fresh saaman aur bahut kuch, bharosemand local dukaanon se, ek hi app mein.';

  @override
  String get b6IntroFastTitle => 'Fast delivery ya pickup';

  @override
  String get b6IntroFastBody =>
      'Minutes mein order ghar par paayein, ya dukaan se khud le lein.';

  @override
  String get b6IntroOffersTitle => 'Offers aur wallet, sab saath mein';

  @override
  String get b6IntroOffersBody =>
      'Coupon aur wallet ke paise use karein, doston ko bulayein aur har order par bachayein.';

  @override
  String get b6IntroTrackTitle => 'Apna order live track karein';

  @override
  String get b6IntroTrackBody =>
      'Packing se delivery tak har step dekhein, aur raaste mein apna rider bhi.';

  @override
  String get b6IntroDeliverTo => 'Yahan deliver karein';

  @override
  String get b6IntroNearby => 'Paas mein';

  @override
  String get b6IntroOpen => 'Khula';

  @override
  String get b6IntroDelivery => 'Delivery';

  @override
  String get b6IntroPickup => 'Pickup';

  @override
  String get b6IntroRiderOnWay => 'Rider raaste mein hai';

  @override
  String get b6IntroCouponTitle => '₹50 ki flat chhoot';

  @override
  String get b6IntroCouponBody => 'Aapke pehle order par';

  @override
  String get b6IntroApply => 'Lagayein';

  @override
  String get b6IntroWallet => 'AasYou wallet';

  @override
  String get b6IntroSaved => 'Aaj aapne ₹68 bachaye';

  @override
  String get b6IntroStepPlaced => 'Order ho gaya';

  @override
  String get b6IntroStepPacked => 'Pack ho gaya';

  @override
  String get b6IntroStepOut => 'Delivery ke liye nikla';

  @override
  String get b6IntroStepDelivered => 'Delivered';

  @override
  String get ordRdStepPlaced => 'Order place hua';

  @override
  String get ordRdStepConfirmed => 'Confirm hua';

  @override
  String get ordRdStepPacked => 'Pack ho gaya';

  @override
  String get ordRdStepOutForDelivery => 'Delivery ke liye nikla';

  @override
  String get ordRdStepDelivered => 'Pahunch gaya';

  @override
  String get ordRdStepReadyForPickup => 'Lene ke liye ready';

  @override
  String get ordRdStepPickedUp => 'Le liya gaya';

  @override
  String ordRdOrderNo(String id) {
    return 'Order #$id';
  }

  @override
  String get ordRdTotalLabel => 'Total';

  @override
  String ordRdAndMore(String first, int count) {
    return '$first + $count aur';
  }

  @override
  String get ordRdContinueShopping => 'Shopping jaari rakhein';

  @override
  String get ordRdRefreshTracking => 'Location refresh karein';

  @override
  String get addrSelected => 'Selected';

  @override
  String get addrFullScreenMap => 'Full screen map kholo';

  @override
  String get homePopularMarkets => 'Popular markets';

  @override
  String get homeFeaturedStores => 'Khaas dukaanein';

  @override
  String get ordCancelNotAllowedNote =>
      'Is order ke items ab cancel nahi ho sakte';

  @override
  String cartOrderingFromShop(String shop) {
    return '$shop se order kar rahe hain';
  }

  @override
  String cartOrderingFromShops(int count) {
    return 'Aap $count dukaanon se order kar rahe hain';
  }

  @override
  String get cartUpdatedCheckBeforeOrder =>
      'Aapka cart abhi update hua hai. Ek baar dekh lo, phir aage badhne ke liye dobara tap karo.';

  @override
  String cartItemsNotAddedYet(String items) {
    return '$items abhi cart mein nahi jud paaya. Internet check karo, ya iske bina aage badhne ke liye dobara tap karo.';
  }

  @override
  String get homeSearchPlaceholder => 'Market, dukaan, product search karo…';

  @override
  String get homeMarketCategoriesSubtitle => 'Apne paas ke market dekho';

  @override
  String get storeAllProducts => 'Saare products';

  @override
  String get storeWhatsApp => 'WhatsApp';

  @override
  String storeClosesAt(String time) {
    return '$time baje band hoga';
  }

  @override
  String get storeVerifiedShop => 'Verified dukaan';

  @override
  String get storeCategoryTabsLabel => 'Product categories';

  @override
  String storeOpensAt(String time) {
    return '$time baje khulega';
  }

  @override
  String storeOpensTomorrowAt(String time) {
    return 'Kal $time baje khulega';
  }

  @override
  String storeOpensDayAt(String day, String time) {
    return '$day ko $time baje khulega';
  }

  @override
  String get storeDayMon => 'Monday';

  @override
  String get storeDayTue => 'Tuesday';

  @override
  String get storeDayWed => 'Wednesday';

  @override
  String get storeDayThu => 'Thursday';

  @override
  String get storeDayFri => 'Friday';

  @override
  String get storeDaySat => 'Saturday';

  @override
  String get storeDaySun => 'Sunday';

  @override
  String get chooseYourLocation => 'Apni location chuno';

  @override
  String get chooseYourLocationDescription =>
      'Apne paas ke market, dukaanein aur products dekhne ke liye delivery location chuno.';

  @override
  String get homeFollowedShopsSubtitle => 'Aapki saved aur followed dukaanein';

  @override
  String get homeNearbyShops => 'Aas-paas ki dukaanein';

  @override
  String get homeNearbyShopsSubtitle => 'Aapki location ke paas ki dukaanein';

  @override
  String get homeVoiceSearch => 'Bolkar search karo';

  @override
  String get navScanAndGo => 'Scan & Go';

  @override
  String get scanGoSubtitle =>
      'QR scan karo, dukaan dekho, shopping karo aur time bachao';

  @override
  String get scanGoCaption =>
      'Dukaan ka QR code scan karo aur turant dukaan, products aur offers dekho';

  @override
  String get scanGoOr => 'YA';

  @override
  String get scanGoEnterCode => 'Shop Code daalo';

  @override
  String get scanGoEnterCodeSub => 'Code se dukaan kholo';

  @override
  String get scanGoNearby => 'Paas ki dukaanein dhoondo';

  @override
  String get scanGoNearbySub => 'Aas-paas ki dukaanein dekho';

  @override
  String get scanGoHistory => 'Scan History';

  @override
  String get scanGoHistorySub => 'Haal ke scans dekho';

  @override
  String get scanGoPromoTitle => 'Scan • Shop • Save';

  @override
  String get scanGoPromoSub => 'Local shopping ka tez aur smart tareeka';

  @override
  String get scanGoTorch => 'Torch';

  @override
  String get scanGoGallery => 'Photo se scan karo';

  @override
  String get scanGoCameraDenied =>
      'Shop QR scan karne ke liye camera ki permission do';

  @override
  String get scanGoAllowCamera => 'Camera allow karo';

  @override
  String get scanGoCameraUnavailable =>
      'Camera available nahi hai. Shop code daal do.';

  @override
  String get scanGoUnknownCode => 'Ye AasYou dukaan ka QR code nahi hai.';

  @override
  String get scanGoIdOnlyCode =>
      'Is code mein sirf dukaan ka number hai. Dukaan ka QR scan karo ya uska shop code daalo.';

  @override
  String get scanGoShopNotFound =>
      'Dukaan nahi mili. Code check karke dobara try karo.';

  @override
  String get scanGoNoCodeInPhoto => 'Is photo mein koi QR code nahi mila.';

  @override
  String get scanGoCodeHint => 'Shop code, jaise AY1023';

  @override
  String get voiceSearchHint => 'Dukaan, market ya saaman ka naam boliye';

  @override
  String get voiceSearchPermissionDenied =>
      'Awaaz se search karne ke liye mic ki permission do.';

  @override
  String get voiceSearchUnavailable =>
      'Is phone par voice search available nahi hai.';

  @override
  String get voiceSearchNoMatch => 'Samajh nahi aaya. Phir se boliye.';

  @override
  String get voiceSearchTryAgain => 'Phir se boliye';

  @override
  String get scanGoOpenShop => 'Dukaan kholo';

  @override
  String get scanGoFinding => 'Dukaan dhoondh rahe hain…';

  @override
  String get scanGoHistoryEmpty => 'Abhi koi scan nahi';

  @override
  String get scanGoHistoryEmptySub =>
      'Jo dukaanein aap scan karoge ya code se khologe, wo yahan dikhengi.';

  @override
  String get scanGoClearHistory => 'History clear karo';

  @override
  String scanGoScannedOn(String date) {
    return '$date ko scan kiya';
  }
}
