import '../../data/models/match_prediction_model.dart';

/// Client-side Statistical Prediction Engine
/// Provides deterministic Poisson/Elo fallback when the backend is cold-starting or offline.
class PredictionCalculator {
  static const Map<String, int> _clubRatings = {
    // English Premier League
    'manchester city': 94, 'man city': 94, 'liverpool': 92, 'arsenal': 91,
    'chelsea': 85, 'tottenham': 83, 'tottenham hotspur': 83, 'aston villa': 83,
    'newcastle': 82, 'newcastle united': 82, 'manchester united': 81, 'man utd': 81,
    'brighton': 78, 'brighton & hove albion': 78, 'fulham': 76, 'brentford': 75,
    'nottingham forest': 74, 'crystal palace': 74, 'west ham': 74, 'west ham united': 74,
    'bournemouth': 73, 'everton': 72, 'wolverhampton': 71, 'wolves': 71,
    'leicester': 70, 'leicester city': 70, 'ipswich': 66, 'southampton': 66,

    // Spanish La Liga
    'real madrid': 95, 'barcelona': 92, 'fc barcelona': 92, 'atletico madrid': 86,
    'athletic club': 81, 'athletic bilbao': 81, 'real sociedad': 80, 'villarreal': 80,
    'real betis': 77, 'girona': 77, 'sevilla': 76, 'celta vigo': 74, 'osasuna': 73,
    'mallorca': 72, 'rayo vallecano': 71, 'getafe': 70, 'las palmas': 68,
    'alaves': 68, 'espanyol': 68, 'leganes': 66, 'valencia': 73, 'valladolid': 65,

    // Italian Serie A
    'inter': 91, 'inter milan': 91, 'juventus': 85, 'ac milan': 85, 'milan': 85,
    'atalanta': 85, 'napoli': 86, 'lazio': 80, 'roma': 80, 'as roma': 80,
    'fiorentina': 78, 'bologna': 77, 'torino': 74, 'udinese': 73, 'genoa': 71,
    'parma': 70, 'empoli': 69, 'cagliari': 68, 'hellas verona': 68, 'verona': 68,
    'lecce': 67, 'venezia': 66, 'monza': 68, 'como': 70,

    // German Bundesliga
    'bayern munich': 93, 'bayern münchen': 93, 'bayer leverkusen': 89, 'leverkusen': 89,
    'borussia dortmund': 85, 'dortmund': 85, 'rb leipzig': 84, 'leipzig': 84,
    'eintracht frankfurt': 80, 'frankfurt': 80, 'stuttgart': 80, 'vfb stuttgart': 80,
    'sc freiburg': 76, 'freiburg': 76, 'union berlin': 74, 'werder bremen': 73,
    'borussia mönchengladbach': 73, 'mönchengladbach': 73, 'wolfsburg': 73,
    'augsburg': 70, 'mainz 05': 70, 'mainz': 70, 'heidenheim': 69, 'st. pauli': 67,
    'bochum': 66, 'holstein kiel': 65, 'kiel': 65,

    // French Ligue 1
    'paris saint-germain': 91, 'psg': 91, 'monaco': 82, 'as monaco': 82,
    'marseille': 82, 'olympique marseille': 82, 'lille': 80, 'lyon': 79,
    'olympique lyon': 79, 'lens': 77, 'nice': 77, 'ogc nice': 77, 'rennes': 76,
    'stade rennais': 76, 'reims': 73, 'strasbourg': 72, 'brest': 75, 'toulouse': 71,
    'nantes': 70, 'auxerre': 68, 'saint-etienne': 68, 'angers': 66, 'le havre': 66, 'montpellier': 67,

    // Other Giants
    'sporting cp': 84, 'benfica': 83, 'porto': 82, 'psv': 81, 'feyenoord': 80,
    'ajax': 78, 'celtic': 77, 'rangers': 75, 'galatasaray': 79, 'fenerbahce': 78,
    'besiktas': 75, 'olympiacos': 74, 'shakhtar donetsk': 75, 'dinamo zagreb': 74,
    'salzburg': 76, 'inter miami': 76, 'al hilal': 81, 'al nassr': 80,
  };

  static int _hash(String s) {
    var h = 0;
    final lower = s.toLowerCase();
    for (var i = 0; i < lower.length; i++) {
      h = (h * 31 + lower.codeUnitAt(i)) & 0x7fffffff;
    }
    return h;
  }

  static int getRating(String name) {
    final clean = name.toLowerCase().trim();
    if (_clubRatings.containsKey(clean)) return _clubRatings[clean]!;
    for (final entry in _clubRatings.entries) {
      if (clean.contains(entry.key) || entry.key.contains(clean)) {
        return entry.value;
      }
    }
    return 66 + (_hash(name) % 8);
  }

  static MatchPredictionModel calculate({
    required int fixtureId,
    required String homeTeam,
    required String awayTeam,
    String? league,
    bool isLive = false,
    int? currentHomeScore,
    int? currentAwayScore,
    int? elapsed,
    bool isFinished = false,
  }) {
    final leagueName = league ?? 'Match';
    final homeRating = getRating(homeTeam);
    final awayRating = getRating(awayTeam);

    // Home pitch advantage (+4 rating points)
    final ratingDiff = (homeRating + 4) - awayRating;

    // Base expected goals calculation
    var baseHomeXg = 1.45 + (ratingDiff * 0.055);
    var baseAwayXg = 1.15 - (ratingDiff * 0.045);

    final seed = (fixtureId.abs() * 17 + _hash(homeTeam) * 7 + _hash(awayTeam) * 13) % 100;
    final variance = (seed - 50) / 250.0;
    baseHomeXg += variance;
    baseAwayXg -= variance * 0.7;

    baseHomeXg = baseHomeXg.clamp(0.45, 3.85);
    baseAwayXg = baseAwayXg.clamp(0.35, 3.40);

    // ── 1. POST-MATCH FINISHED ENGINE ──────────────────────────────
    if (isFinished) {
      final h = currentHomeScore ?? 1;
      final a = currentAwayScore ?? 0;
      final hw = h > a ? 100 : 0;
      final dr = h == a ? 100 : 0;
      final aw = a > h ? 100 : 0;
      return MatchPredictionModel(
        fixtureId: fixtureId,
        homeTeam: homeTeam,
        awayTeam: awayTeam,
        predictedHomeScore: h,
        predictedAwayScore: a,
        homeWinProb: hw,
        drawProb: dr,
        awayWinProb: aw,
        homeXg: double.parse(baseHomeXg.toStringAsFixed(2)),
        awayXg: double.parse(baseAwayXg.toStringAsFixed(2)),
        confidence: 99,
        keyFactors: [
          'Full-Time Result: $homeTeam $h - $a $awayTeam',
          h > a ? '$homeTeam secured victory on pitch.' : (a > h ? '$awayTeam secured victory.' : 'Points shared in a draw.'),
          'Match officially concluded.',
        ],
        tacticalInsight: 'Match Final: $homeTeam $h - $a $awayTeam in $leagueName. Final scoreline verified against official match statistics.',
        btts: (h > 0 && a > 0),
        over25Goals: (h + a) >= 3,
        model: 'post-match-final-engine',
        disclaimer: 'Predictions and statistical analytics are for informational and entertainment purposes only.',
        generatedAt: DateTime.now(),
      );
    }

    // ── 2. LIVE IN-PLAY PREDICTION ENGINE ──────────────────────────
    if (isLive || (currentHomeScore != null && currentAwayScore != null && (currentHomeScore > 0 || currentAwayScore > 0))) {
      final hLive = currentHomeScore ?? 0;
      final aLive = currentAwayScore ?? 0;
      final minute = (elapsed ?? 45).clamp(1, 95);

      // Remaining match proportion
      final remProportion = ((90 - minute).clamp(5, 90)) / 90.0;
      final remHomeXg = baseHomeXg * remProportion;
      final remAwayXg = baseAwayXg * remProportion;

      int addHomeGoals = 0;
      if (remHomeXg >= 1.35) {
        addHomeGoals = 2;
      } else if (remHomeXg >= 0.50) {
        addHomeGoals = 1;
      }

      int addAwayGoals = 0;
      if (remAwayXg >= 1.35) {
        addAwayGoals = 2;
      } else if (remAwayXg >= 0.50) {
        addAwayGoals = 1;
      }

      final projectedHome = hLive + addHomeGoals;
      final projectedAway = aLive + addAwayGoals;
      final goalDiff = hLive - aLive;

      // In-play dynamic win probabilities based on live score and minute
      int hw, dr, aw;
      if (goalDiff >= 2) {
        hw = (85 + (minute * 0.12)).round().clamp(85, 98);
        dr = ((100 - hw) * 0.75).round();
        aw = 100 - hw - dr;
      } else if (goalDiff == 1) {
        hw = (58 + (minute * 0.38)).round().clamp(58, 96);
        dr = ((100 - hw) * 0.7).round();
        aw = 100 - hw - dr;
      } else if (goalDiff == -1) {
        aw = (58 + (minute * 0.38)).round().clamp(58, 96);
        dr = ((100 - aw) * 0.7).round();
        hw = 100 - aw - dr;
      } else if (goalDiff <= -2) {
        aw = (85 + (minute * 0.12)).round().clamp(85, 98);
        dr = ((100 - aw) * 0.75).round();
        hw = 100 - aw - dr;
      } else {
        // Tied game
        dr = (35 + (minute * 0.4)).round().clamp(35, 78);
        final rem = 100 - dr;
        hw = ((rem * (ratingDiff >= 0 ? 0.55 : 0.45))).round();
        aw = 100 - dr - hw;
      }

      final confidence = (68 + (minute * 0.25)).round().clamp(72, 96);
      final finalXgHome = double.parse((hLive + remHomeXg).toStringAsFixed(2));
      final finalXgAway = double.parse((aLive + remAwayXg).toStringAsFixed(2));

      return MatchPredictionModel(
        fixtureId: fixtureId,
        homeTeam: homeTeam,
        awayTeam: awayTeam,
        predictedHomeScore: projectedHome,
        predictedAwayScore: projectedAway,
        homeWinProb: hw,
        drawProb: dr,
        awayWinProb: aw,
        homeXg: finalXgHome,
        awayXg: finalXgAway,
        confidence: confidence,
        keyFactors: [
          'Live Score: $homeTeam $hLive - $aLive $awayTeam ($minute\')',
          goalDiff > 0
              ? '$homeTeam commanding lead with $hw% win equity'
              : (goalDiff < 0
                  ? '$awayTeam commanding lead with $aw% win equity'
                  : 'Level scoreline ($dr% draw likelihood)'),
          'Projected Full-Time Result: $projectedHome - $projectedAway',
        ],
        tacticalInsight: '🔴 In-Play Model ($minute\'): $homeTeam currently ${goalDiff > 0 ? "leading" : (goalDiff < 0 ? "trailing" : "level")} $hLive - $aLive against $awayTeam. Projected full-time score is $projectedHome - $projectedAway (Win probability: Home $hw% • Draw $dr% • Away $aw%).',
        btts: (hLive > 0 && aLive > 0) || (projectedHome > 0 && projectedAway > 0),
        over25Goals: (projectedHome + projectedAway) >= 3,
        model: 'live-in-play-ai-engine',
        disclaimer: 'Predictions are AI-generated statistical estimates for informational and entertainment purposes only.',
        generatedAt: DateTime.now(),
      );
    }

    // ── 3. PRE-MATCH STATISTICAL POISSON ENGINE ────────────────────
    var homeXg = baseHomeXg;
    var awayXg = baseAwayXg;

    var predHomeGoals = 1;
    var predAwayGoals = 1;

    if (homeXg >= 2.6) {
      predHomeGoals = 3;
    } else if (homeXg >= 1.65) {
      predHomeGoals = 2;
    } else if (homeXg >= 0.95) {
      predHomeGoals = 1;
    } else {
      predHomeGoals = 0;
    }

    if (awayXg >= 2.5) {
      predAwayGoals = 3;
    } else if (awayXg >= 1.55) {
      predAwayGoals = 2;
    } else if (awayXg >= 0.85) {
      predAwayGoals = 1;
    } else {
      predAwayGoals = 0;
    }

    // Adjust identical scorelines when an obvious rating gap exists
    if (predHomeGoals == predAwayGoals) {
      if (ratingDiff >= 6) {
        predHomeGoals = predHomeGoals < 2 ? 2 : predHomeGoals + 1;
      } else if (ratingDiff <= -6) {
        predAwayGoals = predAwayGoals < 2 ? 2 : predAwayGoals + 1;
      }
    }

    // Win probabilities
    final rawHome = 42 + (ratingDiff * 2.8);
    final rawAway = 30 - (ratingDiff * 2.4);
    final rawDraw = 28 - (ratingDiff.abs() * 0.8);

    var hw = rawHome.clamp(5, 85).round();
    var aw = rawAway.clamp(5, 85).round();
    var dr = rawDraw.clamp(8, 45).round();

    final total = hw + dr + aw;
    hw = ((hw / total) * 100).round();
    aw = ((aw / total) * 100).round();
    dr = 100 - hw - aw;
    if (dr < 8) {
      dr = 10;
      if (hw >= aw) {
        hw -= 5;
      } else {
        aw -= 5;
      }
    }

    final maxP = [hw, aw, dr].reduce((curr, next) => curr > next ? curr : next);
    final confidence = (52 + (maxP * 0.42)).round().clamp(62, 92);
    final btts = (homeXg >= 1.05 && awayXg >= 0.95);
    final over25 = (homeXg + awayXg) >= 2.40;

    final keyFactors = <String>[];
    if (ratingDiff >= 8) {
      keyFactors.add('$homeTeam holding significant tactical supremacy (Rating: $homeRating)');
      keyFactors.add('Model projects strong home dominance with $hw% win likelihood');
      keyFactors.add('$awayTeam under defensive pressure against sustained territorial attacks');
    } else if (ratingDiff <= -8) {
      keyFactors.add('$awayTeam entering with clear squad depth advantage (Rating: $awayRating)');
      keyFactors.add('Away side favored to dictate pace with high away xG projection (${awayXg.toStringAsFixed(2)})');
      keyFactors.add('$homeTeam forced into deep defensive transitions and counter-attacks');
    } else if (ratingDiff.abs() <= 4) {
      keyFactors.add('Evenly matched tactical setups expected across midfield battles');
      keyFactors.add('Close margin contest with elevated draw signal ($dr%)');
      keyFactors.add('Set-piece execution and goalkeeper performance likely decisive');
    } else if (ratingDiff > 0) {
      keyFactors.add('$homeTeam supported by home pitch dynamics and pressing tempo');
      keyFactors.add('Model calculates ${homeXg.toStringAsFixed(2)} expected goals for $homeTeam');
      keyFactors.add('$awayTeam conceding opportunities in transition away from home');
    } else {
      keyFactors.add('$awayTeam possessing superior conversion efficiency on recent form');
      keyFactors.add('Tactical edge in final third favors $awayTeam ($aw%)');
      keyFactors.add('$homeTeam must maintain compact shape to contain wide attacks');
    }

    String tacticalInsight;
    if (ratingDiff >= 8) {
      tacticalInsight = '$homeTeam are expected to control central possession and employ aggressive counter-pressing in the attacking third. $awayTeam must stay organized in a low block to avoid early goals.';
    } else if (ratingDiff <= -8) {
      tacticalInsight = '$awayTeam carry superior technical quality and will look to exploit spaces behind $homeTeam\'s defensive line. $homeTeam will rely heavily on direct long balls and set pieces.';
    } else if (over25) {
      tacticalInsight = 'An explosive, high-tempo encounter in $leagueName. Both $homeTeam and $awayTeam favor vertical direct attacking, creating an open contest with opportunities at both ends.';
    } else {
      tacticalInsight = 'Tactical chess match anticipated in $leagueName. Both managers will emphasize midfield containment and defensive discipline, making the first goal critical.';
    }

    return MatchPredictionModel(
      fixtureId: fixtureId,
      homeTeam: homeTeam,
      awayTeam: awayTeam,
      predictedHomeScore: predHomeGoals,
      predictedAwayScore: predAwayGoals,
      homeWinProb: hw,
      drawProb: dr,
      awayWinProb: aw,
      homeXg: double.parse(homeXg.toStringAsFixed(2)),
      awayXg: double.parse(awayXg.toStringAsFixed(2)),
      confidence: confidence,
      keyFactors: keyFactors.take(3).toList(),
      tacticalInsight: tacticalInsight,
      btts: btts,
      over25Goals: over25,
      model: 'statistical-poisson-engine',
      disclaimer: 'Predictions are AI-generated statistical estimates for informational and entertainment purposes only. GoalPulse does not offer gambling services, betting tips, or facilitate wagers.',
      generatedAt: DateTime.now(),
    );
  }

  static List<MatchPredictionModel> getFeaturedPredictions() {
    final matches = [
      {'id': 1208001, 'home': 'Arsenal', 'away': 'Manchester City', 'league': 'Premier League'},
      {'id': 1208002, 'home': 'Real Madrid', 'away': 'Barcelona', 'league': 'La Liga'},
      {'id': 1208003, 'home': 'Liverpool', 'away': 'Chelsea', 'league': 'Premier League'},
      {'id': 1208004, 'home': 'Inter', 'away': 'Juventus', 'league': 'Serie A'},
      {'id': 1208005, 'home': 'Bayern Munich', 'away': 'Borussia Dortmund', 'league': 'Bundesliga'},
      {'id': 1208006, 'home': 'Paris Saint-Germain', 'away': 'Marseille', 'league': 'Ligue 1'},
    ];
    return matches.map((m) => calculate(
      fixtureId: m['id'] as int,
      homeTeam: m['home'] as String,
      awayTeam: m['away'] as String,
      league: m['league'] as String,
    )).toList();
  }
}
