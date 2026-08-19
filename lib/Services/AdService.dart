// import 'dart:io';
// import 'package:applovin_max/applovin_max.dart';
// import 'package:flutter/material.dart';

// const String _sdkKey =
//     "RZ_nTmpTJnPnnQiJVPXK02dnK6v8nHRCmo0RbdB9id4xUfkAVgTWagUxoXm9J33Mcqsrzqradc81BopWdpALH8";

// class AdService {
//   final String _bannerAdUnitId =
//       Platform.isAndroid ? "bd18b2008c159f2c" : "200664daf523b69a";

//   Future<void> initializePlugin() async {
//     debugPrint("Initializing SDK...");

//     Map? configuration = await AppLovinMAX.initialize(_sdkKey);

//     if (configuration != null) {
//       debugPrint("SDK Initialized: $configuration");
//     }
//   }

//   Widget displayAds() {
//     return MaxAdView(
//       isAutoRefreshEnabled: false, // TODO: check if it is worth doing
//       adUnitId: _bannerAdUnitId,
//       adFormat: AdFormat.banner,
//       listener: AdViewAdListener(
//         onAdLoadedCallback: (ad) {
//           debugPrint('Banner ad loaded from ${ad.networkName}');
//         },
//         onAdLoadFailedCallback: (adUnitId, error) {
//           debugPrint(
//               'Banner ad failed to load with error code ${error.code} and message: ${error.message}');
//         },
//         onAdClickedCallback: (ad) {
//           debugPrint('Banner ad clicked');
//         },
//         onAdExpandedCallback: (ad) {
//           debugPrint('Banner ad expanded');
//         },
//         onAdCollapsedCallback: (ad) {
//           debugPrint('Banner ad collapsed');
//         },
//         onAdRevenuePaidCallback: (ad) {
//           debugPrint('Banner ad revenue paid: ${ad.revenue}');
//         },
//       ),
//     );
//   }
// }
