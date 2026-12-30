import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const PaymentApp());
}

class PaymentApp extends StatelessWidget {
  const PaymentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Payment Test',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const PaymentPage(),
    );
  }
}

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final _urlController = TextEditingController(
    text: 'http://192.168.1.105:3000/api/payments',
  );
  final _keyController = TextEditingController(text: 'my-secret-key');
  final _productController = TextEditingController();
  final _amountController = TextEditingController();

  bool _isLoading = false;
  bool _forceFailure = false;
  String _result = 'آماده ارسال درخواست';
  Color _resultColor = Colors.blueGrey;

  @override
  void dispose() {
    _urlController.dispose();
    _keyController.dispose();
    _productController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  String _newTransactionId() {
    final random = Random();
    return '${DateTime.now().millisecondsSinceEpoch}-${random.nextInt(1000000)}';
  }

  Future<void> _sendPayment() async {
    final apiUrl = _urlController.text.trim();
    final product = _productController.text.trim();
    final amount = int.tryParse(_amountController.text.trim());

    if (apiUrl.isEmpty || product.isEmpty || amount == null || amount <= 0) {
      setState(() {
        _result = 'آدرس API، نام محصول و مبلغ معتبر را وارد کن.';
        _resultColor = Colors.orange;
      });
      return;
    }

    Uri uri;
    try {
      uri = Uri.parse(apiUrl);
      if (!uri.hasScheme || !uri.hasAuthority) {
        throw const FormatException();
      }
    } catch (_) {
      setState(() {
        _result = 'آدرس API معتبر نیست.';
        _resultColor = Colors.orange;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _result = 'در حال ارسال درخواست...';
      _resultColor = Colors.blueGrey;
    });

    try {
      final payload = <String, dynamic>{
        'transactionId': _newTransactionId(),
        'product': product,
        'amount': amount,
      };

      if (_forceFailure) {
        payload['testStatus'] = 'failed';
      }

      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${_keyController.text.trim()}',
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 15));

      final responseBody = jsonDecode(response.body);
      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          responseBody['status'] == 'success') {
        setState(() {
          _result = 'پرداخت آزمایشی موفق بود.\nشناسه: ${responseBody['transactionId']}';
          _resultColor = Colors.green;
        });
      } else {
        setState(() {
          _result = 'پاسخ سرور: ${responseBody['message'] ?? responseBody['status'] ?? response.statusCode}';
          _resultColor = Colors.red;
        });
      }
    } catch (error) {
      setState(() {
        _result = 'اتصال ناموفق بود:\n$error';
        _resultColor = Colors.red;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _checkServer() async {
    final base = _urlController.text.trim();
    try {
      final uri = Uri.parse(base);
      final healthUri = uri.replace(
        path: '/health',
        query: '',
        fragment: '',
      );
      setState(() {
        _isLoading = true;
        _result = 'در حال بررسی سرور...';
        _resultColor = Colors.blueGrey;
      });
      final response = await http.get(healthUri).timeout(
            const Duration(seconds: 10),
          );
      setState(() {
        _result = 'پاسخ سرور: ${response.statusCode}\n${response.body}';
        _resultColor = response.statusCode == 200 ? Colors.green : Colors.red;
      });
    } catch (error) {
      setState(() {
        _result = 'سرور در دسترس نیست:\n$error';
        _resultColor = Colors.red;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('درگاه پرداخت آزمایشی')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'اتصال به سرور',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _urlController,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'آدرس API',
              hintText: 'http://192.168.1.x:3000/api/payments',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _keyController,
            decoration: const InputDecoration(
              labelText: 'API Key',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _isLoading ? null : _checkServer,
            icon: const Icon(Icons.wifi_tethering),
            label: const Text('بررسی اتصال سرور'),
          ),
          const Divider(height: 32),
          const Text(
            'اطلاعات پرداخت',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _productController,
            decoration: const InputDecoration(
              labelText: 'نام محصول',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'مبلغ (عدد صحیح)',
              border: OutlineInputBorder(),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('شبیه‌سازی پرداخت ناموفق'),
            value: _forceFailure,
            onChanged: (value) => setState(() => _forceFailure = value),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _isLoading ? null : _sendPayment,
            icon: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.payment),
            label: Text(_isLoading ? 'در حال ارسال...' : 'ارسال پرداخت آزمایشی'),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _resultColor.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _resultColor.withOpacity(0.4)),
            ),
            child: SelectableText(
              _result,
              textDirection: TextDirection.rtl,
              style: TextStyle(color: _resultColor, fontSize: 15),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'این برنامه فقط برای تست API محلی است و پرداخت بانکی واقعی انجام نمی‌دهد.',
            textDirection: TextDirection.rtl,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
