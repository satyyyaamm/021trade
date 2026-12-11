import 'dart:convert';

import 'package:o21trade/features/portfolio/domain/portfolio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PortfolioStore {
  static const storageKey = 'o21trade.portfolio';

  Future<Portfolio> load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(storageKey);
      if (raw == null || raw.isEmpty) return Portfolio.fresh();
      return Portfolio.fromJson(jsonDecode(raw));
    } on Object {
      return Portfolio.fresh();
    }
  }

  Future<bool> save(Portfolio portfolio) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      return preferences.setString(storageKey, jsonEncode(portfolio.toJson()));
    } on Object {
      return false;
    }
  }
}
