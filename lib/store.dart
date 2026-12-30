import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Namuna karta (hech qanday haqiqiy to'lov ma'lumoti saqlanmaydi —
/// faqat ko'rinish uchun oxirgi 4 raqam va nom).
class DemoCard {
  String id;
  String holder;
  String last4;
  String expiry;
  int colorIndex;
  DemoCard({required this.id, required this.holder, required this.last4, required this.expiry, this.colorIndex = 0});

  Map<String, dynamic> toJson() => {'id': id, 'holder': holder, 'last4': last4, 'expiry': expiry, 'c': colorIndex};
  factory DemoCard.fromJson(Map<String, dynamic> j) =>
      DemoCard(id: j['id'], holder: j['holder'], last4: j['last4'], expiry: j['expiry'], colorIndex: j['c'] ?? 0);
}

class TxItem {
  String title;
  double amount; // + kirim, - chiqim (ETH)
  DateTime date;
  TxItem(this.title, this.amount, this.date);
  Map<String, dynamic> toJson() => {'t': title, 'a': amount, 'd': date.toIso8601String()};
  factory TxItem.fromJson(Map<String, dynamic> j) => TxItem(j['t'], (j['a'] as num).toDouble(), DateTime.parse(j['d']));
}

/// Ilovaning barcha holati — faqat telefon xotirasida (SharedPreferences) saqlanadi.
/// Hech narsa internetga yuborilmaydi.
class Store extends ChangeNotifier {
  static final Store I = Store._();
  Store._();

  late SharedPreferences _p;

  String name = '';
  String surname = '';
  String phone = '';
  double balance = 0.0; // ETH
  int taps = 0;
  int streak = 0;
  DateTime? dailyLast;
  DateTime? spinLast;
  DateTime? withdrawLast;
  double target = 0.0; // 0 = o'chiq
  List<DemoCard> cards = [];
  List<TxItem> txs = [];

  bool get registered => name.isNotEmpty;
  String get fullName => '$name $surname'.trim();

  int get level => taps ~/ 50 + 1;
  double get levelProgress => (taps % 50) / 50.0;
  int get tapsToNextLevel => 50 - (taps % 50);

  bool get canClaimDaily => dailyLast == null || DateTime.now().difference(dailyLast!).inHours >= 24;
  bool get canSpin => spinLast == null || DateTime.now().difference(spinLast!).inHours >= 24;

  bool get canWithdraw => withdrawLast == null || DateTime.now().difference(withdrawLast!).inHours >= 24;
  Duration get withdrawWait =>
      withdrawLast == null ? Duration.zero : const Duration(hours: 24) - DateTime.now().difference(withdrawLast!);

  bool get targetReached => target > 0 && balance >= target;
  double get targetProgress => target <= 0 ? 0 : (balance / target).clamp(0.0, 1.0);

  List<TxItem> get withdrawals => txs.where((t) => t.amount < 0).toList();

  Future<void> init() async {
    _p = await SharedPreferences.getInstance();
    name = _p.getString('name') ?? '';
    surname = _p.getString('surname') ?? '';
    phone = _p.getString('phone') ?? '';
    balance = _p.getDouble('balance') ?? 0.0;
    taps = _p.getInt('taps') ?? 0;
    streak = _p.getInt('streak') ?? 0;
    target = _p.getDouble('target') ?? 0.0;
    dailyLast = _parse(_p.getString('dailyLast'));
    spinLast = _parse(_p.getString('spinLast'));
    withdrawLast = _parse(_p.getString('withdrawLast'));
    cards = (jsonDecode(_p.getString('cards') ?? '[]') as List).map((e) => DemoCard.fromJson(e)).toList();
    txs = (jsonDecode(_p.getString('txs') ?? '[]') as List).map((e) => TxItem.fromJson(e)).toList();
  }

  DateTime? _parse(String? v) => v == null ? null : DateTime.tryParse(v);

  Future<void> _save() async {
    await _p.setString('name', name);
    await _p.setString('surname', surname);
    await _p.setString('phone', phone);
    await _p.setDouble('balance', balance);
    await _p.setInt('taps', taps);
    await _p.setInt('streak', streak);
    await _p.setDouble('target', target);
    if (dailyLast != null) await _p.setString('dailyLast', dailyLast!.toIso8601String());
    if (spinLast != null) await _p.setString('spinLast', spinLast!.toIso8601String());
    if (withdrawLast != null) await _p.setString('withdrawLast', withdrawLast!.toIso8601String());
    await _p.setString('cards', jsonEncode(cards.map((e) => e.toJson()).toList()));
    await _p.setString('txs', jsonEncode(txs.take(50).map((e) => e.toJson()).toList()));
  }

  Future<void> register(String n, String s, String ph) async {
    name = n.trim();
    surname = s.trim();
    phone = ph.trim();
    await _save();
    notifyListeners();
  }

  Future<void> tap() async {
    taps++;
    balance += 0.0001;
    await _save();
    notifyListeners();
  }

  Future<double> claimDaily() async {
    if (!canClaimDaily) return 0;
    if (dailyLast != null && DateTime.now().difference(dailyLast!).inHours <= 48) {
      streak += 1;
    } else {
      streak = 1;
    }
    final reward = 0.005 + (streak - 1) * 0.001;
    balance += reward;
    dailyLast = DateTime.now();
    txs.insert(0, TxItem('Kunlik bonus · streak $streak', reward, DateTime.now()));
    await _save();
    notifyListeners();
    return reward;
  }

  Future<double> spin() async {
    if (!canSpin) return 0;
    const rewards = [0.0005, 0.001, 0.002, 0.003, 0.005, 0.01];
    final r = rewards[Random().nextInt(rewards.length)];
    balance += r;
    spinLast = DateTime.now();
    txs.insert(0, TxItem('Omad charxi bonusi', r, DateTime.now()));
    await _save();
    notifyListeners();
    return r;
  }

  Future<void> setTarget(double t) async {
    target = t < 0 ? 0 : t;
    await _save();
    notifyListeners();
  }

  Future<void> addCard(DemoCard c) async {
    cards.add(c);
    await _save();
    notifyListeners();
  }

  Future<void> removeCard(String id) async {
    cards.removeWhere((e) => e.id == id);
    await _save();
    notifyListeners();
  }

  Future<bool> withdraw(double amount, DemoCard card) async {
    if (amount <= 0 || amount > balance) return false;
    balance -= amount;
    withdrawLast = DateTime.now();
    txs.insert(0, TxItem('Yechildi · ****${card.last4}', -amount, DateTime.now()));
    await _save();
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    await _p.clear();
    name = surname = phone = '';
    balance = 0;
    taps = 0;
    streak = 0;
    target = 0;
    dailyLast = null;
    spinLast = null;
    withdrawLast = null;
    cards = [];
    txs = [];
    notifyListeners();
  }
}
