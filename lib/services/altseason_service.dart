class AltSeasonService {

  static int calculate(double btcDominance) {

    if (btcDominance < 45) {
      return 90;
    }

    if (btcDominance < 50) {
      return 75;
    }

    if (btcDominance < 55) {
      return 55;
    }

    if (btcDominance < 60) {
      return 35;
    }

    return 15;
  }
}