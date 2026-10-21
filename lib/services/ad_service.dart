import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'storage_service.dart';

enum RewardOutcome { earned, closed, unavailable }

/// Optional cosmetic reward only. No interstitials or health-data targeting.
class AdService {
  AdService._();
  static final instance = AdService._();
  bool _busy = false;
  bool _initialized = false;
  bool privacyRequired = false;
  bool get available =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS) &&
      (kDebugMode || const bool.fromEnvironment('ADS_ENABLED')) &&
      _unitId.isNotEmpty;

  String get _unitId {
    final android = defaultTargetPlatform == TargetPlatform.android;
    if (kDebugMode) {
      return android
          ? 'ca-app-pub-3940256099942544/5224354917'
          : 'ca-app-pub-3940256099942544/1712485313';
    }
    return android
        ? const String.fromEnvironment('ADMOB_REWARDED_ANDROID')
        : const String.fromEnvironment('ADMOB_REWARDED_IOS');
  }

  Future<bool> _consent() async {
    final done = Completer<bool>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((error) async {
        privacyRequired = await ConsentInformation.instance
                .getPrivacyOptionsRequirementStatus() ==
            PrivacyOptionsRequirementStatus.required;
        if (!done.isCompleted) {
          done.complete(error == null &&
              await ConsentInformation.instance.canRequestAds());
        }
      }),
      (_) {
        if (!done.isCompleted) done.complete(false);
      },
    );
    return done.future;
  }

  Future<void> refreshPrivacyRequirement() async {
    if (!available) return;
    try {
      privacyRequired = await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (_) {}
  }

  Future<void> privacyOptions() async {
    if (!available || !privacyRequired) return;
    final done = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((_) {
      if (!done.isCompleted) done.complete();
    });
    await done.future;
  }

  Future<RewardOutcome> unlockGarden(
      {required bool Function() isActive}) async {
    if (_busy || !available || StorageService.instance.gardenUnlocked) {
      return RewardOutcome.unavailable;
    }
    _busy = true;
    RewardedAd? loaded;
    try {
      if (!await _consent()) return RewardOutcome.unavailable;
      if (!_initialized) {
        await MobileAds.instance.initialize();
        _initialized = true;
      }
      final ready = Completer<RewardedAd?>();
      await RewardedAd.load(
        adUnitId: _unitId,
        request: const AdRequest(nonPersonalizedAds: true),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            if (ready.isCompleted) {
              ad.dispose();
            } else {
              ready.complete(ad);
            }
          },
          onAdFailedToLoad: (_) {
            if (!ready.isCompleted) ready.complete(null);
          },
        ),
      );
      final timeout = Timer(const Duration(seconds: 20), () {
        if (!ready.isCompleted) ready.complete(null);
      });
      loaded = await ready.future;
      timeout.cancel();
      if (loaded == null || !isActive()) return RewardOutcome.unavailable;
      final dismissed = Completer<void>();
      Future<void>? reward;
      loaded.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (_) {
          if (!dismissed.isCompleted) dismissed.complete();
        },
        onAdFailedToShowFullScreenContent: (_, __) {
          if (!dismissed.isCompleted) dismissed.complete();
        },
      );
      await loaded.show(onUserEarnedReward: (_, __) {
        reward ??= StorageService.instance.unlockGarden();
      });
      await dismissed.future;
      if (reward != null) await reward;
      return reward != null ? RewardOutcome.earned : RewardOutcome.closed;
    } catch (_) {
      return RewardOutcome.unavailable;
    } finally {
      loaded?.dispose();
      _busy = false;
    }
  }
}
