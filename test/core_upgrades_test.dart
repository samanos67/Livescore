import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livescore/core/utils/prediction_calculator.dart';
import 'package:livescore/data/models/fixture_model.dart';
import 'package:livescore/domain/entities/fixture.dart';
import 'package:livescore/domain/entities/league.dart';
import 'package:livescore/domain/entities/lineup.dart';
import 'package:livescore/domain/entities/team.dart';
import 'package:livescore/presentation/screens/match_detail/tabs/lineups_tab.dart';
import 'package:livescore/presentation/widgets/tactical_pitch_widget.dart';

void main() {
  group('Timezone & FixtureModel parsing', () {
    test('Converts UTC ISO date to local timezone cleanly', () {
      final json = {
        'fixture': {
          'id': 9901,
          'date': '2026-12-08T19:45:00Z',
          'timestamp': 1796759100,
          'status': {'short': 'NS', 'long': 'Not Started'},
        },
        'league': {'id': 39, 'name': 'Premier League', 'country': 'England', 'logo': ''},
        'teams': {
          'home': {'id': 57, 'name': 'Arsenal', 'logo': ''},
          'away': {'id': 61, 'name': 'Chelsea', 'logo': ''},
        },
        'goals': {'home': null, 'away': null},
      };

      final model = FixtureModel.fromJson(json);
      final expectedLocal = DateTime.parse('2026-12-08T19:45:00Z').toLocal();
      expect(model.date.isUtc, isFalse);
      expect(model.date, equals(expectedLocal));
    });

    test('Handles missing Z suffix on ISO timestamp as UTC then converts local', () {
      final json = {
        'fixture': {
          'id': 9902,
          'date': '2026-12-08T20:00:00',
          'status': {'short': 'NS', 'long': 'Not Started'},
        },
        'league': {'id': 140, 'name': 'La Liga', 'country': 'Spain', 'logo': ''},
        'teams': {
          'home': {'id': 86, 'name': 'Real Madrid', 'logo': ''},
          'away': {'id': 81, 'name': 'Barcelona', 'logo': ''},
        },
      };

      final model = FixtureModel.fromJson(json);
      final expectedLocal = DateTime.utc(2026, 12, 8, 20, 0, 0).toLocal();
      expect(model.date.isUtc, isFalse);
      expect(model.date, equals(expectedLocal));
    });
  });

  group('Dixon-Coles & Live PredictionCalculator', () {
    test('Pre-match probabilities sum to 100 and expose market metrics', () {
      final p = PredictionCalculator.calculate(
        fixtureId: 1001,
        homeTeam: 'Arsenal',
        awayTeam: 'Chelsea',
        league: 'Premier League',
      );
      expect(p.homeWinProb + p.drawProb + p.awayWinProb, equals(100));
      expect(p.bttsProb, inInclusiveRange(12, 92));
      expect(p.over15Prob, inInclusiveRange(25, 95));
      expect(p.over25Prob, inInclusiveRange(15, 90));
      expect(p.keyFactors.length, greaterThanOrEqualTo(3));
    });

    test('Live in-play prediction reflects 2-0 lead dynamically', () {
      final p = PredictionCalculator.calculate(
        fixtureId: 1002,
        homeTeam: 'Real Madrid',
        awayTeam: 'Madrid CFF',
        league: 'La Liga',
        isLive: true,
        currentHomeScore: 2,
        currentAwayScore: 0,
        elapsed: 60,
      );
      expect(p.model, equals('live-in-play-ai-engine'));
      expect(p.predictedHomeScore, greaterThanOrEqualTo(2));
      expect(p.homeWinProb, greaterThanOrEqualTo(85));
    });
  });

  group('LineupsTab & TacticalPitchWidget resilience', () {
    testWidgets('TacticalPitchWidget handles single-row ESPN grid cleanly', (tester) async {
      final players = List.generate(
        11,
        (i) => Player(
          id: i + 1,
          name: 'Player ${i + 1}',
          number: i + 1,
          pos: i == 0 ? 'GK' : (i <= 4 ? 'D' : (i <= 7 ? 'M' : 'F')),
          grid: '1:${i + 1}', // broken single-row grid
        ),
      );
      final lineup = Lineup(
        team: const Team(id: 86, name: 'Real Madrid', logoUrl: ''),
        formation: '4-3-3',
        startXI: players,
        substitutes: const [],
        coach: const Coach(id: 1, name: 'Coach'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: TacticalPitchWidget(lineup: lineup, isHome: true),
            ),
          ),
        ),
      );
      expect(find.byType(TacticalPitchWidget), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('LineupsTab renders fallback gracefully without grey ErrorWidget', (tester) async {
      final fixture = Fixture(
        id: 77777,
        referee: 'Ref',
        timezone: 'UTC',
        date: DateTime.now(),
        timestamp: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        statusLong: 'In Play',
        statusShort: '2H',
        elapsed: 55,
        league: const League(id: 1, name: 'Test League', country: 'Spain', logoUrl: ''),
        homeTeam: const Team(id: 86, name: 'Real Madrid', logoUrl: ''),
        awayTeam: const Team(id: 87, name: 'Madrid CFF', logoUrl: ''),
        goalsHome: 2,
        goalsAway: 0,
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SizedBox(
                height: 800,
                width: 360,
                child: LineupsTab(fixture: fixture),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(LineupsTab), findsOneWidget);
      expect(find.byType(ErrorWidget), findsNothing);
    });
  });
}
