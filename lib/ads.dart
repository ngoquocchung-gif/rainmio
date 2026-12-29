import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

const _banner = String.fromEnvironment('ADMOB_BANNER_ID');
const _rewarded = String.fromEnvironment('ADMOB_REWARDED_ID');

enum RewardResult { earned, skipped, unavailable }

/// Real ad units come from the build (GitHub variables). Debug builds use
/// Google's test units; a release build without IDs simply shows no ads.
class Ads {
  static const bannerId = kDebugMode ? 'ca-app-pub-3940256099942544/9214589741' : _banner;
  static const rewardedId = kDebugMode ? 'ca-app-pub-3940256099942544/5224354917' : _rewarded;
  static bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static bool get hasBanner => _android && bannerId.isNotEmpty;
  static bool get hasRewarded => _android && rewardedId.isNotEmpty;

  final ready = ValueNotifier(false);
  final privacyOptions = ValueNotifier(false);
  RewardedAd? _ad;
  bool _loading = false;

  Future<void> init() async {
    if (!hasBanner && !hasRewarded) return;
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    final info = ConsentInformation.instance;
    info.requestConsentInfoUpdate(ConsentRequestParameters(), () async {
      await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
      finish();
    }, (_) => finish());
    await done.future;
    try {
      privacyOptions.value =
          await info.getPrivacyOptionsRequirementStatus() == PrivacyOptionsRequirementStatus.required;
      if (!await info.canRequestAds()) return;
      await MobileAds.instance.initialize();
      ready.value = true;
      unawaited(_preload());
    } catch (e) {
      debugPrint('Ads unavailable: $e');
    }
  }

  void showPrivacyOptions() => ConsentForm.showPrivacyOptionsForm((_) {});

  Future<void> _preload() async {
    if (!hasRewarded || !ready.value || _ad != null || _loading) return;
    _loading = true;
    final done = Completer<void>();
    await RewardedAd.load(
      adUnitId: rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          done.complete();
        },
        onAdFailedToLoad: (_) => done.complete(),
      ),
    );
    await done.future;
    _loading = false;
  }

  Future<RewardResult> showRewarded() async {
    if (_ad == null) {
      try {
        await _preload().timeout(const Duration(seconds: 8));
      } on TimeoutException {
        // Slow network: treated as "no video available" below.
      }
    }
    final ad = _ad;
    if (ad == null) return RewardResult.unavailable;
    _ad = null;
    final done = Completer<RewardResult>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        unawaited(_preload());
        done.complete(earned ? RewardResult.earned : RewardResult.skipped);
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        unawaited(_preload());
        done.complete(RewardResult.unavailable);
      },
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    return done.future;
  }
}

/// Small 320x50 banner with its own reserved strip, away from the controls.
class BannerStrip extends StatefulWidget {
  final Ads ads;
  const BannerStrip(this.ads, {super.key});
  @override
  State<BannerStrip> createState() => _BannerStripState();
}

class _BannerStripState extends State<BannerStrip> with WidgetsBindingObserver {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.ads.ready.addListener(_load);
    _load();
  }

  void _load() {
    if (_ad != null || !Ads.hasBanner || !widget.ads.ready.value) return;
    _ad = BannerAd(
      adUnitId: Ads.bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) setState(() { _ad = null; _loaded = false; });
        },
      ),
    )..load();
  }

  // A failed banner is only retried when the user comes back, never with the screen off.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.ads.ready.removeListener(_load);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!Ads.hasBanner) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 14),
      height: 50,
      alignment: Alignment.center,
      child: _loaded ? SizedBox(width: 320, height: 50, child: AdWidget(ad: _ad!)) : null,
    );
  }
}
