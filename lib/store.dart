import 'dart:convert';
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
/// Hech narsa internetga yuborilmaydi. Bu namuna ilova.
class Store extends ChangeNotifier {
  static final Store I = Store._();
  Store._();

  late SharedPreferences _p;

  String name = '';
  String surname = '';
  String phone = '';
  double balance = 0.0; // ETH (namuna)
  int taps = 0;
  List<DemoCard> cards = [];
  List<TxItem> txs = [];

  bool get registered => name.isNotEmpty;
  String get fullName => '$name $surname'.trim();

  Future<void> init() async {
    _p = await SharedPreferences.getInstance();
    name = _p.getString('name') ?? '';
    surname = _p.getString('surname') ?? '';
    phone = _p.getString('phone') ?? '';
    balance = _p.getDouble('balance') ?? 0.0;
    taps = _p.getInt('taps') ?? 0;
    cards = (jsonDecode(_p.getString('cards') ?? '[]') as List).map((e) => DemoCard.fromJson(e)).toList();
    txs = (jsonDecode(_p.getString('txs') ?? '[]') as List).map((e) => TxItem.fromJson(e)).toList();
  }

  Future<void> _save() async {
    await _p.setString('name', name);
    await _p.setString('surname', surname);
    await _p.setString('phone', phone);
    await _p.setDouble('balance', balance);
    await _p.setInt('taps', taps);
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

  // Tangani bosib namuna ETH yig'ish
  Future<void> tap() async {
    taps++;
    balance += 0.0001;
    if (taps % 25 == 0) {
      txs.insert(0, TxItem('Bosib yig‘ildi (25 marta)', 0.0025, DateTime.now()));
    }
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

  // Namuna pul yechish
  Future<bool> withdraw(double amount, DemoCard card) async {
    if (amount <= 0 || amount > balance) return false;
    balance -= amount;
    txs.insert(0, TxItem('Pul yechildi · ****${card.last4}', -amount, DateTime.now()));
    await _save();
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    await _p.clear();
    name = surname = phone = '';
    balance = 0;
    taps = 0;
    cards = [];
    txs = [];
    notifyListeners();
  }
}
