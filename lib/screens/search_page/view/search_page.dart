import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:animations/animations.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:aasyou/l10n/app_localizations.dart';
import 'package:heroicons_flutter/heroicons_flutter.dart';
import 'package:aasyou/router/app_routes.dart';
import 'package:aasyou/screens/product_listing_page/model/product_listing_type.dart';
import 'package:aasyou/utils/widgets/hero_tags.dart';
import 'package:aasyou/utils/widgets/custom_scaffold/custom_scaffold.dart';
import 'package:aasyou/utils/widgets/custom_toast.dart';
import 'package:aasyou/utils/widgets/price_utils.dart';
import 'package:aasyou/widgets/ds/ds.dart';
import 'package:lottie/lottie.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../model/recent_product_model/recent_product_model.dart';
import '../../../model/user_location/user_location_model.dart';
import '../../../services/location/header_location.dart';
import '../../../services/location/service_area.dart';
import '../../../services/recent_product/recent_product_service.dart';
import '../../../utils/widgets/header_location_gate.dart';
import '../../ad_campaign/bloc/ad_click_bloc/ad_click_bloc.dart';
import '../../product_detail_page/model/product_detail_model.dart';
import '../../product_detail_page/view/product_detail_page.dart';
import '../../product_listing_page/bloc/product_listing/product_listing_bloc.dart';

class SearchPage extends StatefulWidget {
  final bool startVoice;
  const SearchPage({super.key, this.startVoice = false});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late SpeechToText _speechToText;
  bool _speechAvailable = false;
  bool _microphoneGranted = false;
  bool dialogShown = false;
  String _lastWords = '';
  Timer? _listeningStatusTimer;
  ValueNotifier<bool> isListening = ValueNotifier<bool>(false);
  String totalProducts = '0';
  Timer? _debounceTimer;

  /// Whether any shop delivers to the header location (#196): false = "We're not here yet" instead of
  /// "No products found"; null = not known yet (search as usual).
  bool? _served;

  // Simplified options for speech
  final options = SpeechListenOptions(
    onDevice: false,
    listenMode: ListenMode.confirmation,
    cancelOnError: true,
    partialResults: true,
    autoPunctuation: true,
    enableHapticFeedback: true,
  );

  @override
  void initState() {
    super.initState();

    _speechToText = SpeechToText();
    isListening = ValueNotifier<bool>(false);
    _focusNode.addListener(_handleFocusChange);
    _focusNode.requestFocus();
    _initializeSpeechToText().then((_) {
      if (widget.startVoice && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _startListening();
          }
        });
      }
    });

    // Only reset if we have search results loaded, not if we have category/other listings
    final currentState = context.read<ProductListingBloc>().state;
    if (currentState is ProductListingLoaded) {
      // Check if current loaded state is from a search
      final currentType = context.read<ProductListingBloc>().type;
      if (currentType == ProductListingType.search) {
        context.read<ProductListingBloc>().add(ResetSearchKeywords());
      }
    } else if (currentState is ProductListingInitial) {
      // Already in initial state, no need to reset
    }
    _checkServiceArea(HeaderLocation.current());
  }

  /// Asks (once per place, see [ServiceArea]) whether the header location is served at all.
  void _checkServiceArea(UserLocation? location) {
    _served = ServiceArea.cachedFor(location);
    if (location == null || _served != null) return;
    final key = HeaderLocation.keyOf(location);
    ServiceArea.check(location).then((served) {
      if (!mounted || HeaderLocation.keyOf(HeaderLocation.current()) != key) return;
      setState(() => _served = served);
    });
  }

  /// The header location changed while searching: check the new place and search it again.
  void _onLocationChanged(UserLocation? location) {
    setState(() => _checkServiceArea(location));
    final query = _searchController.text.trim();
    if (location != null && query.isNotEmpty) _onQueryChanged(query);
  }

  Future<void> _initializeSpeechToText() async {
    // iOS: Only request microphone manually.

    bool hasMicPermission = false;

    if (Platform.isAndroid) {
      final micStatus = await Permission.microphone.request();
      final speechStatus = await Permission.speech.request();
      hasMicPermission = micStatus == PermissionStatus.granted &&
          speechStatus == PermissionStatus.granted;
    } else if (Platform.isIOS) {
      final micStatus = await Permission.microphone.request();
      hasMicPermission = micStatus == PermissionStatus.granted;
    }

    _microphoneGranted = hasMicPermission;

    if (!_microphoneGranted) {
      return;
    }

    try {
      final available = await _speechToText.initialize(
        onStatus: _onSpeechStatus,
        onError: _onSpeechError,
      );
      // SpeechToText is one shared instance that keeps the listeners of its first initialize (the home voice
      // search may have been first): take them over.
      _speechToText.statusListener = _onSpeechStatus;
      _speechToText.errorListener = _onSpeechError;
      if (mounted) {
        setState(() {
          _speechAvailable = available;
        });
      }
    } catch (e) {
      debugPrint('Speech init error: $e');
    }
  }

  void _onSpeechStatus(String status) {
    log('Speech status: $status');
    if ((status == 'notListening' || status == 'done') && mounted) {
      isListening.value = false;

      // iOS might not send finalResult=true via _onSpeechResult, so we handle completion here
      if (_lastWords.isNotEmpty && dialogShown) {
        log('Auto-closing search dialog based on speech status: $status');
        _stopListening();
        if (Navigator.canPop(context)) Navigator.pop(context);
        
        _onQueryChanged(_lastWords);

        setState(() {
          dialogShown = false;
        });
      }
    }
  }

  void _onSpeechError(SpeechRecognitionError error) {
    if (mounted) {
      setState(() {
        isListening.value = false;
      });
    }
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus) {}
  }

  void _startListening() async {
    if (_speechToText.isListening || dialogShown) return;

    if (!_microphoneGranted || !_speechAvailable) {
      await _initializeSpeechToText();
    }
    if (!_microphoneGranted || !_speechAvailable) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(AppLocalizations.of(context)!.microphoneUnavailable)),
        );
      }
      return;
    }

    setState(() {
      dialogShown = true;
      isListening.value = true;
    });

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => SearchPopUp(
          isListening: isListening,
          onRetry: () {
            if (_speechToText.isListening) _speechToText.stop();
            isListening.value = true;
            _startSpeechRecognition();
          },
          onClose: () {
            _stopListening();
            Navigator.of(context).pop();
          },
        ),
      ).then((_) => _onDialogDismissed());
    }
    // Start actual recognition
    _startSpeechRecognition();
  }

  void _startSpeechRecognition() async {
    setState(() {
      _lastWords = '';
      _searchController.clear();
    });

    try {
      await _speechToText.listen(
        onResult: _onSpeechResult,
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3), // Reduced to 3 seconds for snappier submit
        localeId: 'en_US',
        listenOptions: options,
      );

      // Monitor listening status
      _startListeningStatusCheck();
    } catch (e) {
      debugPrint('Speech listen error: $e');
      isListening.value = false;
    }
  }

  void _startListeningStatusCheck() {
    _listeningStatusTimer?.cancel();
    _listeningStatusTimer =
        Timer.periodic(const Duration(milliseconds: 300), (timer) {
      if (!_speechToText.isListening && mounted) {
        if (isListening.value) {
          isListening.value = false;
        }
        
        // Fallback for closing dialog if speech finished but dialog is still open
        if (_lastWords.isNotEmpty && dialogShown) {
          log('Auto-closing via timer check');
          _stopListening();
          if (Navigator.canPop(context)) Navigator.pop(context);
          _onQueryChanged(_lastWords);
          setState(() {
            dialogShown = false;
          });
        }
      }
      
      if (!dialogShown || !_speechToText.isListening) {
        timer.cancel();
      }
    });
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() {
      _lastWords = result.recognizedWords;
      _searchController.text = _lastWords;
    });

    if (result.finalResult && _lastWords.isNotEmpty && dialogShown) {
      log('Final Result');
      _stopListening();
      // Auto-close dialog on final result
      if (Navigator.canPop(context)) Navigator.pop(context);

      // Trigger search
      _onQueryChanged(_lastWords);

      setState(() {
        dialogShown = false;
        isListening.value = false;
      });
    }
  }

  void _stopListening() async {
    if (_speechToText.isListening) {
      await _speechToText.stop();
    }
    _listeningStatusTimer?.cancel();
    isListening.value = false;
  }

  void _onDialogDismissed() {
    _stopListening();
    dialogShown = false;
  }

  @override
  void dispose() {
    _stopListening();
    _listeningStatusTimer?.cancel();
    _debounceTimer?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    isListening.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
  }

  void _onQueryChanged(String value) {
    _debounceTimer?.cancel();
    log('Query Changed');

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      // Optionally also clear keywords in bloc via a Clear event
      return;
    }
    // Products are searched in the header location only (#196); none chosen = the page asks for one.
    if (!HeaderLocation.isSet) return;

    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;

      context.read<ProductListingBloc>().add(
            FetchListingProducts(
              type: ProductListingType.search,
              identifier: trimmed,
            ),
          );
    });
  }

  void _onSuggestionTap(String suggestion) {
    _searchController.text = suggestion;
    _focusNode.requestFocus();
    _onQueryChanged(suggestion);
    GoRouter.of(context).push(AppRoutes.productListing, extra: {
      'isTheirMoreCategory': false,
      'title': suggestion,
      'logo': '',
      'totalProduct': totalProducts,
      'type': ProductListingType.search,
      'identifier': suggestion,
    });
    // Optionally perform search here if needed, but per instruction, don't show search data
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    return CustomScaffold(
      showViewCart: false,
      backgroundColor: ds.bg,
      body: Column(
        children: [
          // Search bar: back, the pill field (with a clear button) and the voice button.
          Container(
            color: ds.surface,
            padding: EdgeInsetsDirectional.only(
              top: MediaQuery.of(context).padding.top + DsSpace.sm,
              bottom: DsSpace.md,
              start: DsSpace.xs,
              end: DsSpace.sm,
            ),
            // Tablets: the bar, suggestions and recents sit in a centred DsSize.maxFormWidth column.
            child: DsContent(
              maxWidth: DsLayout.capFor(context, tablet: DsSize.maxFormWidth),
              child: Row(
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () {
                    _clearSearch();
                    GoRouter.of(context).pop();
                  },
                  icon: Icon(
                    Directionality.of(context) == TextDirection.ltr
                        ? TablerIcons.chevron_left
                        : TablerIcons.arrow_right,
                    color: ds.textStrong,
                  ),
                ),
                Expanded(
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _searchController,
                    builder: (context, value, _) => DsSearchField(
                      controller: _searchController,
                      focusNode: _focusNode,
                      hint: l10n.searchProducts,
                      onChanged: _onQueryChanged,
                      fillColor: ds.bg,
                      trailing: value.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                              onPressed: _clearSearch,
                              icon: Icon(Icons.close_rounded, size: 20, color: ds.textMuted),
                            ),
                      onSubmitted: (value) {
                        if (!HeaderLocation.isSet) {
                          openHeaderLocationSheet(context);
                          return;
                        }
                        if (value.length < 2) {
                          ToastManager.show(
                              context: context,
                              message: AppLocalizations.of(context)!
                                  .pleaseEnterAtleast2Letters);
                        } else {
                          GoRouter.of(context)
                              .push(AppRoutes.productListing, extra: {
                            'isTheirMoreCategory': false,
                            'title': value,
                            'logo': '',
                            'totalProduct': totalProducts,
                            'type': ProductListingType.search,
                            'identifier': value,
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: DsSpace.xs),
                // 48dp tap target around the 40dp soft circle.
                IconButton(
                  tooltip: AppLocalizations.of(context)?.a11yVoiceSearch,
                  onPressed: () {
                    if (!_speechToText.isListening) {
                      HapticFeedback.mediumImpact();
                      _startListening();
                    } else {
                      _stopListening();
                    }
                  },
                  icon: Container(
                    height: 40,
                    width: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: ds.brandSoft, shape: BoxShape.circle),
                    child: Icon(HeroiconsOutline.microphone, size: 22, color: ds.onBrandSoft),
                  ),
                ),
              ],
            ),
            ),
          ),
          Divider(height: 1, thickness: 1, color: ds.divider),
          // Suggestions List (adapted from reference, no search data shown)
          Expanded(
            // #196: results for the header location only - "choose your location" while none is chosen,
            // "We're not here yet" when nothing serves it.
            child: HeaderLocationGate(
              onLocationChanged: _onLocationChanged,
              builder: (context, _) => _served == false
                  ? const NotServedHerePage()
                  : DsContent(
                      maxWidth: DsLayout.capFor(context, tablet: DsSize.maxFormWidth),
                      child: BlocBuilder<ProductListingBloc, ProductListingState>(
                      builder: (context, state) {
                        final query = _searchController.text.trim();

                        return FutureBuilder<Box<RecentProduct>>(
                          future: Hive.openBox<RecentProduct>(
                              RecentlyViewedService.boxName),
                          builder: (context, recentSnapshot) {
                            Widget recentWidget;

                            if (!recentSnapshot.hasData ||
                                recentSnapshot.data!.isEmpty) {
                              recentWidget = const SizedBox.shrink();
                            } else {
                              final box = recentSnapshot.data!;
                              final recentItems = box.values
                                  .toList()
                                  .reversed
                                  .groupListsBy((item) => item.id)
                                  .values
                                  .map((group) => group.first)
                                  .toList();

                              recentWidget = _recentlyViewedCard(recentItems);
                            }

                            // ────────────────────────────────────────────────

                            if (query.isEmpty) {
                              // Empty query → show recents OR classic empty state
                              if (recentWidget is SizedBox) {
                                // No recents → show centered prompt
                                return DsEmptyState(
                                  icon: TablerIcons.search,
                                  title: l10n.searchForProducts,
                                  message: l10n.typeProductNameBrandOrCategory,
                                );
                              } else {
                                // Has recents → show only recents
                                return SingleChildScrollView(
                                  child: recentWidget,
                                );
                              }
                            }

                            // ────────────────────────────────────────────────

                            List<Widget> children = [];

                            if (recentWidget is! SizedBox) {
                              children.add(recentWidget);
                            }

                            // Add search-related content
                            if (state is ProductListingLoading) {
                              children.add(
                                Expanded(
                                  child: Center(
                                    child: DsLoader(label: l10n.searching),
                                  ),
                                ),
                              );
                            } else if (state is ProductListingLoaded) {
                              final keywords = state.keywords ?? [];
                              final products = state.productList;
                              totalProducts = state.totalProducts.toString();

                              if (keywords.isEmpty && products.isEmpty) {
                                children.add(Expanded(child: _buildNoResultsWidget()));
                              } else {
                                children.add(
                                  Expanded(
                                    child: ListView(
                                      padding: const EdgeInsets.only(
                                          top: DsSpace.sm, bottom: DsSpace.xxl),
                                      children: [
                                        if (keywords.isNotEmpty)
                                          _resultsCard([
                                            for (final k in keywords)
                                              _keywordRow(k as String),
                                          ]),
                                        if (products.isNotEmpty)
                                          _resultsCard([
                                            for (final p in products) _productRow(p),
                                          ]),
                                      ],
                                    ),
                                  ),
                                );
                              }
                            } else if (state is ProductListingFailed) {
                              children.add(Expanded(child: _buildNoResultsWidget()));
                            } else {
                              children.add(const Expanded(child: SizedBox.shrink()));
                            }

                            return Column(
                              children: children,
                            );
                          },
                        );
                      },
                    ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// White card holding a group of result rows, separated by hairlines.
  Widget _resultsCard(List<Widget> rows) {
    final ds = context.ds;
    return Container(
      margin: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.sm, DsSpace.lg, DsSpace.xs),
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: DsRadius.cardAll,
        boxShadow: DsShadow.card(ds),
      ),
      child: ClipRRect(
        borderRadius: DsRadius.cardAll,
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, indent: DsSpace.lg, color: ds.divider),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }

  /// "Recently viewed": a header with the clear button and a row of product pictures.
  Widget _recentlyViewedCard(List<RecentProduct> recentItems) {
    final ds = context.ds;
    return Container(
      margin: const EdgeInsets.fromLTRB(DsSpace.lg, DsSpace.md, DsSpace.lg, DsSpace.xs),
      padding: const EdgeInsets.only(bottom: DsSpace.md),
      decoration: BoxDecoration(
        color: ds.surface,
        borderRadius: DsRadius.cardAll,
        boxShadow: DsShadow.card(ds),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: DsSpace.lg, end: DsSpace.xs),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      AppLocalizations.of(context)?.shopRecentlyViewed ?? 'Recently Viewed',
                      style: DsText.cardTitle(ds),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context)?.ordClearAll,
                  onPressed: () async {
                    await RecentlyViewedService.clear();
                    setState(() {});
                  },
                  icon: Icon(TablerIcons.trash, size: 20, color: ds.textMuted),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 132,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: DsSpace.md),
              scrollDirection: Axis.horizontal,
              itemCount: recentItems.length,
              itemBuilder: (context, index) {
                final item = recentItems[index];
                log('Recently Viewed Items ${item.id}');
                return InkWell(
                  borderRadius: DsRadius.tileAll,
                  onTap: () {
                    GoRouter.of(context).push(
                      AppRoutes.productDetailPage,
                      extra: {
                        'productSlug': item.productSlug,
                        'title': item.name,
                        'mainImage': item.imageUrl,
                      },
                    );
                  },
                  child: Container(
                    width: 92,
                    margin: const EdgeInsets.symmetric(horizontal: DsSpace.xs),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DsNetImage(
                          path: item.imageUrl,
                          fallbackText: item.name,
                          width: 92,
                          height: 80,
                          padding: const EdgeInsets.all(DsSpace.sm),
                          memCacheWidth: 260,
                        ),
                        const SizedBox(height: DsSpace.xs + 2),
                        Text(
                          item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.25,
                            fontWeight: FontWeight.w500,
                            color: ds.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Keyword suggestion: tap searches it, the arrow copies it into the field.
  Widget _keywordRow(String suggestion) {
    final ds = context.ds;
    return InkWell(
      onTap: () => _onSuggestionTap(suggestion),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: DsSize.tapTarget),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: DsSpace.lg),
          child: Row(
            children: [
              Icon(TablerIcons.search, size: 20, color: ds.textMuted),
              const SizedBox(width: DsSpace.md),
              Expanded(
                child: Text(
                  suggestion,
                  style: TextStyle(fontSize: 15, color: ds.textStrong),
                ),
              ),
              IconButton(
                tooltip: suggestion,
                onPressed: () {
                  _searchController.text = suggestion;
                  _searchController.selection = TextSelection.fromPosition(
                    TextPosition(offset: suggestion.length),
                  );
                  _focusNode.requestFocus();
                  _onQueryChanged(suggestion);
                },
                icon: Icon(
                  Directionality.of(context) == TextDirection.ltr
                      ? HeroiconsOutline.arrowUpLeft
                      : HeroiconsOutline.arrowUpRight,
                  size: 20,
                  color: ds.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Product suggestion: picture, name and price; opens the product with the shared-element transition.
  Widget _productRow(ProductData product) {
    final variant = product.variants.isEmpty ? null : product.variants.first;
    final double regular = variant?.price.toDouble() ?? 0;
    final double special = variant?.specialPrice.toDouble() ?? 0;
    final bool hasDiscount = special > 0 && special < regular;
    return OpenContainer(
      clipBehavior: Clip.antiAlias,
      transitionDuration: const Duration(milliseconds: 500),
      transitionType: ContainerTransitionType.fade,
      closedElevation: 0,
      openElevation: 0,
      closedShape: const RoundedRectangleBorder(),
      openShape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      closedColor: Colors.transparent,
      openColor: Colors.transparent,
      tappable: false,
      useRootNavigator: true,
      closedBuilder: (context, openContainer) {
        final Widget picture = DsNetImage(
          path: product.mainImage,
          fallbackText: product.title,
          padding: const EdgeInsets.all(DsSpace.xs),
          memCacheWidth: 200,
        );
        return DsProductTile(
          inCard: false,
          imageSize: 60,
          image: product.mainImage.isNotEmpty
              ? Hero(tag: productHeroTag(product.slug), child: picture)
              : picture,
          title: product.title,
          unit: variant?.title,
          rating: product.ratings > 0 && product.ratingCount > 0 ? product.ratings.toDouble() : null,
          ratingCount: '${product.ratingCount}',
          price: DsPriceBlock(
            price: PriceUtils.formatPrice(hasDiscount ? special : regular),
            mrp: hasDiscount ? PriceUtils.formatPrice(regular) : null,
            percentOff: hasDiscount ? PriceUtils.calculateDiscountPercentage(regular, special) : 0,
          ),
          onTap: () {
            if (product.isSponsored && product.campaignId > 0) {
              context.read<AdClickBloc>().add(RecordClick(
                    campaignId: product.campaignId,
                    visitorKey: product.visitorKey,
                  ));
            }
            openContainer();
          },
        );
      },
      openBuilder: (context, closeContainer) {
        return ProductDetailPage(
          productSlug: product.slug,
          initialData: ProductInitialData(
            title: product.title,
            mainImage: product.mainImage,
          ),
          closeContainer: closeContainer,
        );
      },
    );
  }

  Widget _buildNoResultsWidget({String? error}) {
    final l10n = AppLocalizations.of(context)!;
    return DsEmptyState(
      icon: TablerIcons.mood_empty,
      title: error ?? l10n.noProductsFound,
      message: l10n.trySearchingWithDifferentKeywords,
    );
  }
}

// SearchPopUp (adapted from reference)
class SearchPopUp extends StatelessWidget {
  final ValueNotifier<bool> isListening;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  const SearchPopUp({
    super.key,
    required this.isListening,
    required this.onRetry,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ds = context.ds;
    return ValueListenableBuilder<bool>(
      valueListenable: isListening,
      builder: (_, listening, __) {
        return DsDialog(
          title: l10n.speakNow,
          centered: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset(
                'assets/animations/speech_to_text_animation.json',
                height: 120,
                width: 120,
                animate: listening,
                repeat: listening,
              ),
              const SizedBox(height: DsSpace.md),
              Text(
                listening ? l10n.listening : l10n.noSpeechDetected,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: listening ? ds.success : ds.error,
                ),
              ),
            ],
          ),
          actions: [
            if (!listening)
              DsButton(label: l10n.retry, variant: DsButtonVariant.outline, onPressed: onRetry),
            DsButton(label: l10n.close, onPressed: onClose),
          ],
        );
      },
    );
  }
}
