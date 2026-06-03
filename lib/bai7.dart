import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:telephony/telephony.dart';
import 'package:sms/sms.dart';
import 'dart:collection';
import 'package:intl/intl.dart';

class Bai7 extends StatefulWidget {
  const Bai7({super.key});

  @override
  State<Bai7> createState() => _Bai7State();
}

class _Bai7State extends State<Bai7> {
  List<SmsMessage> messages = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    requestPermissions();
  }

  void requestPermissions() async {
    var status = await Permission.sms.request();
    if (status.isGranted) {
      loadMessages();
    } else {
      setState(() {
        loading = false;
      });
    }
  }

  void loadMessages() async {
    SmsQuery query = SmsQuery();
    List<SmsMessage> msgs = await query.getAllSms;
    setState(() {
      messages = msgs;
      loading = false;
    });
  }

  // Lọc tin nhắn quảng cáo
  List<SmsMessage> get adsMessages =>
      messages.where((m) => m.body.startsWith('[QC]')).toList();

  // Lọc tin nhắn OTP
  List<SmsMessage> get otpMessages =>
      messages.where((m) => m.body.startsWith('[OTP]')).toList();

  // Lấy OTP 6 ký tự
  String extractOtp(String body) {
    RegExp reg = RegExp(r'\[OTP\].*?(\d{6})');
    var match = reg.firstMatch(body);
    if (match != null) return match.group(1)!;
    return '';
  }

  // Thống kê theo ngày
  Map<String, int> get statsByDate {
    SplayTreeMap<String, int> map = SplayTreeMap();
    for (var msg in messages) {
      String date = DateFormat('yyyy-MM-dd').format(msg.date!);
      map[date] = (map[date] ?? 0) + 1;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('SMS Analyzer')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tổng số tin nhắn: ${messages.length}'),
              const SizedBox(height: 10),

              const Text('Tin nhắn quảng cáo [QC]:'),
              ...adsMessages.map((m) => ListTile(
                    title: Text(m.address ?? ''),
                    subtitle: Text(m.body ?? ''),
                  )),

              const SizedBox(height: 10),
              const Text('Tin nhắn OTP [OTP]:'),
              ...otpMessages.map((m) => ListTile(
                    title: Text(m.address ?? ''),
                    subtitle: Text(m.body ?? ''),
                    trailing: Text(extractOtp(m.body ?? '')),
                  )),

              const SizedBox(height: 10),
              const Text('Thống kê theo ngày:'),
              ...statsByDate.entries.map((e) => Text('${e.key}: ${e.value}')),
            ],
          ),
        ),
      ),
    );
  }
}