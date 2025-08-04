import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

void main() => runApp(BahraniDecryptor());

class BahraniDecryptor extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'البحراني كود',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: QRDecryptPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class QRDecryptPage extends StatefulWidget {
  @override
  _QRDecryptPageState createState() => _QRDecryptPageState();
}

class _QRDecryptPageState extends State<QRDecryptPage> {
  String decrypted = '';

  final secretKey = encrypt.Key.fromUtf8('MySuperSecretKey1234567890123456');
  final iv = encrypt.IV.fromLength(16);

  void handleBarcode(String data) {
    try {
      final encrypter = encrypt.Encrypter(encrypt.AES(secretKey, mode: encrypt.AESMode.ecb));
      final plain = encrypter.decrypt64(data, iv: iv);
      setState(() => decrypted = plain);
    } catch (e) {
      setState(() => decrypted = '❌ الكود غير معروف أو غير مدعوم');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('البحراني قارئ QR')),
      body: Column(
        children: [
          Expanded(flex: 4,
            child: MobileScanner(
              onDetect: (capture) {
                if (capture.barcodes.isNotEmpty) {
                  final raw = capture.barcodes.first.rawValue ?? '';
                  handleBarcode(raw);
                }
              },
            ),
          ),
          Expanded(flex: 2,
            child: Center(
              child: Text(
                decrypted.isEmpty ? 'وجّه الكاميرا إلى QR' : decrypted,
                style: TextStyle(fontSize: 22),
                textAlign: TextAlign.center,
              ),
            ),
          )
        ],
      ),
    );
  }
}