import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/match_prediction.dart';
import '../../domain/repositories/prediction_repository.dart';
import '../datasources/remote/prediction_api_service.dart';
import '../../core/utils/prediction_calculator.dart';

class _CacheEntry<T> {
  final T data;
  final DateTime expiry;
  _CacheEntry(this.data, Duration ttl) : expiry = DateTime.now().add(ttl);
  bool get isExpired => DateTime.now().isAfter(expiry);
}

class PredictionRepositoryImpl implements PredictionRepository {
  final PredictionApiService remoteDataSource;

  static final Map<int, _CacheEntry<MatchPrediction>> _fixtureCache = {};
  static _CacheEntry<List<MatchPrediction>>? _todayCache;

  static const Duration _predictionTtl = Duration(minutes: 30);

  PredictionRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, MatchPrediction>> getPredictionForFixture(
    int fixtureId, {
    String? homeTeam,
    String? awayTeam,
    String? league,
    bool refresh = false,
  }) async {
    if (!refresh) {
      final cached = _fixtureCache[fixtureId];
      if (cached != null && !cached.isExpired) {
        return Right(cached.data);
      }
    }

    try {
      final prediction = await remoteDataSource.getPredictionForFixture(
        fixtureId,
        homeTeam: homeTeam,
        awayTeam: awayTeam,
        league: league,
        refresh: refresh,
      );
      _fixtureCache[fixtureId] = _CacheEntry(prediction, _predictionTtl);
      return Right(prediction);
    } catch (e) {
      // Deterministic client-side fallback calculation
      try {
        final fallback = PredictionCalculator.calculate(
          fixtureId: fixtureId,
          homeTeam: homeTeam ?? 'Home Team',
          awayTeam: awayTeam ?? 'Away Team',
          league: league,
        );
        _fixtureCache[fixtureId] = _CacheEntry(fallback, _predictionTtl);
        return Right(fallback);
      } catch (_) {
        return const Left(ServerFailure('Could not generate AI prediction for this fixture.'));
      }
    }
  }

  @override
  Future<Either<Failure, List<MatchPrediction>>> getTodayPredictions({bool refresh = false}) async {
    if (!refresh) {
      final cached = _todayCache;
      if (cached != null && !cached.isExpired) {
        return Right(cached.data);
      }
    }

    try {
      final list = await remoteDataSource.getTodayPredictions(refresh: refresh);
      if (list.isNotEmpty) {
        _todayCache = _CacheEntry(list, _predictionTtl);
        return Right(list);
      }
    } catch (_) {}

    // Fallback to featured predictions if backend is unavailable or empty
    final fallbackList = PredictionCalculator.getFeaturedPredictions();
    if (fallbackList.isNotEmpty) {
      _todayCache = _CacheEntry(fallbackList, _predictionTtl);
      return Right(fallbackList);
    }
    return const Left(ServerFailure('Could not fetch predictions for today.'));
  }
}
