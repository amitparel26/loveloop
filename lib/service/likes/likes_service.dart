import 'dart:developer';

import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/constants/subscription_constants.dart';
import 'package:love_loop/my_models/like_model.dart';
import 'package:love_loop/my_models/match_model.dart';
import 'package:love_loop/repository/mock/mock_backend.dart';
import 'package:love_loop/repository/urls/api_urls.dart';
import 'package:love_loop/utils/custom_http_utils.dart';

/// "Likes You" + the pay-per-match unlock flow
class LikesApiService {
  static final LikesApiService _likesApiService = LikesApiService();

  static LikesApiService get likesServiceInstance => _likesApiService;

  /// The server must strip profile details from locked likes. The app only
  /// blurs them, so never trust the client for this.
  Future<List<LikeModel>> getLikesYou(
      {required SubscriptionPlanType plan}) async {
    if (FlavorsConfig.isMock) return MockBackend.instance.likesYou(plan);
    final response = await CustomHttpUtils.customHttpUtilsInstance
        .get(apiUrl: likesYouApiUrl);
    final result = CustomHttpUtils.returnResponse(response);
    return (result['data'] as List).map((e) => LikeModel.fromJson(e)).toList();
  }

  /// Pay-per-match: called after the ₹50 payment succeeded.
  /// The server verifies [transactionId] before unlocking and creating the
  /// match.
  Future<MatchModel?> unlockLike(
      {required String likeId, required String transactionId}) async {
    if (FlavorsConfig.isMock) {
      return MockBackend.instance
          .unlockLike(likeId: likeId, transactionId: transactionId);
    }
    try {
      final response = await CustomHttpUtils.customHttpUtilsInstance.post(
          apiUrl: '$unlockLikeApiUrl/$likeId',
          requestModel: {'transaction_id': transactionId});
      final result = CustomHttpUtils.returnResponse(response);
      return MatchModel.fromJson(result['data']);
    } catch (e) {
      log(e.toString());
      return null;
    }
  }

  /// Premium: match with someone who liked you (no payment)
  Future<MatchModel?> likeBack({required String likeId}) async {
    if (FlavorsConfig.isMock) {
      return MockBackend.instance.likeBack(likeId: likeId);
    }
    try {
      final response = await CustomHttpUtils.customHttpUtilsInstance
          .post(apiUrl: '$likesYouApiUrl/$likeId/like-back');
      final result = CustomHttpUtils.returnResponse(response);
      return MatchModel.fromJson(result['data']);
    } catch (e) {
      log(e.toString());
      return null;
    }
  }

  Future<bool> passLike({required String likeId}) async {
    if (FlavorsConfig.isMock) {
      await MockBackend.instance.passLike(likeId: likeId);
      return true;
    }
    try {
      final response = await CustomHttpUtils.customHttpUtilsInstance
          .delete(apiUrl: '$likesYouApiUrl/$likeId');
      CustomHttpUtils.returnResponse(response);
      return true;
    } catch (e) {
      log(e.toString());
      return false;
    }
  }
}
