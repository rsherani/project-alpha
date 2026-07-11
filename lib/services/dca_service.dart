class DcaService {
  static const double btcAllocation = 0.50;
  static const double ethAllocation = 0.30;
  static const double bnbAllocation = 0.10;
  static const double cakeAllocation = 0.10;

  static Map<String, double> calculate({
    required double investment,
    required double btcPrice,
    required double ethPrice,
    required double bnbPrice,
    required double cakePrice,
  }) {
    final btcAmount = investment * btcAllocation;
    final ethAmount = investment * ethAllocation;
    final bnbAmount = investment * bnbAllocation;
    final cakeAmount = investment * cakeAllocation;

    return {
      "BTC_USDT": btcAmount,
      "ETH_USDT": ethAmount,
      "BNB_USDT": bnbAmount,
      "CAKE_USDT": cakeAmount,

      "BTC_QTY": btcPrice == 0 ? 0 : btcAmount / btcPrice,
      "ETH_QTY": ethPrice == 0 ? 0 : ethAmount / ethPrice,
      "BNB_QTY": bnbPrice == 0 ? 0 : bnbAmount / bnbPrice,
      "CAKE_QTY": cakePrice == 0 ? 0 : cakeAmount / cakePrice,
    };
  }
}