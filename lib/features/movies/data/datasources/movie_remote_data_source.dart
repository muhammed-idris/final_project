import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/request_canceller.dart';
import '../models/movie_model.dart';
import '../models/now_playing_response_model.dart';

/// Remote data source responsible for calling TMDB REST endpoints via Dio.
abstract interface class MovieRemoteDataSource {
  Future<List<MovieModel>> getNowPlayingMovies({
    int page = 1,
    RequestCanceller? canceller,
  });
}

class MovieRemoteDataSourceImpl implements MovieRemoteDataSource {
  MovieRemoteDataSourceImpl({
    required this._dioClient,
    this._apiKey = ApiConstants.tmdbApiKey,
  });

  final DioClient _dioClient;
  final String _apiKey;

  @override
  Future<List<MovieModel>> getNowPlayingMovies({
    int page = 1,
    RequestCanceller? canceller,
  }) async {
    if (_apiKey.trim().isEmpty) {
      throw const MissingApiKeyException();
    }

    final dioCancelToken = CancelToken();
    canceller?.onCancel((reason) {
      if (!dioCancelToken.isCancelled) {
        dioCancelToken.cancel(reason);
      }
    });

    final response = await _dioClient.get(
      ApiConstants.nowPlayingEndpoint,
      queryParameters: {
        'api_key': _apiKey,
        'page': page,
      },
      cancelToken: dioCancelToken,
    );

    final rawData = response.data;
    if (rawData is! Map) {
      throw const ParsingException(
        'Expected a JSON object from TMDB now playing endpoint.',
      );
    }

    try {
      final jsonMap = rawData is Map<String, dynamic>
          ? rawData
          : Map<String, dynamic>.from(rawData);
      final parsed = NowPlayingResponseModel.fromJson(jsonMap);
      return parsed.results;
    } on AppException {
      rethrow;
    } catch (_) {
      throw const ParsingException();
    }
  }
}
