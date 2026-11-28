import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class DniScannerWidget extends StatefulWidget {
  const DniScannerWidget({super.key});

  @override
  State<DniScannerWidget> createState() => _DniScannerWidgetState();
}

class _DniScannerWidgetState extends State<DniScannerWidget> {
  bool _isProcessing = false;

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final String? rawValue = barcodes.first.rawValue;
    if (rawValue == null || !rawValue.contains('@')) return;

    setState(() => _isProcessing = true);

    //el DNI argentino separa los datos con '@'
    //formato típico: Trámite@Apellidos@Nombres@Sexo@DNI@Ejemplar@FechaNacimiento@...
    List<String> parts = rawValue.split('@');

    if (parts.length >= 8) {
      // Ajuste de fecha de DD/MM/YYYY a YYYY-MM-DD para Spring Boot
      String rawDate = parts[6];
      String formattedDate = rawDate;
      if (rawDate.contains('/')) {
        List<String> dateParts = rawDate.split('/');
        if (dateParts.length == 3) {
          formattedDate = '${dateParts[2]}-${dateParts[1]}-${dateParts[0]}';
        }
      }

      // Mapeo de género (sexo en DNI argentino: 'M' o 'F')
      String? gender;
      if (parts.length > 3) {
        final rawSex = parts[3].trim().toUpperCase();
        if (rawSex == 'M') {
          gender = 'Masculino';
        } else if (rawSex == 'F') {
          gender = 'Femenino';
        } else if (rawSex.isNotEmpty) {
          gender = 'Otro';
        }
      }

      final Map<String, String> scannedData = {
        'lastName': parts[1],
        'firstName': parts[2],
        'dni': parts[4],
        'birthdate': formattedDate,
      };

      if (gender != null) {
        scannedData['gender'] = gender;
      }

      // Cerramos el escáner y devolvemos los datos a la pantalla que lo llamó
      Navigator.pop(context, scannedData);
    } else {
      // Si lee algo que tiene '@' pero no es un DNI válido
      setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear DNI', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          MobileScanner(
            onDetect: _onDetect,
          ),
          // Capa visual para guiar al usuario
          Container(
            decoration: ShapeDecoration(
              shape: QrScannerOverlayShape(
                borderColor: Colors.blue,
                borderRadius: 10,
                borderLength: 30,
                borderWidth: 10,
                cutOutSize: 300,
              ),
            ),
          ),
          const Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Text(
              'Ubique el código de barras del DNI\ndentro del recuadro.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 16, backgroundColor: Colors.black54),
            ),
          )
        ],
      ),
    );
  }
}

// Un pequeño helper para dibujar el recuadro del escáner
class QrScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderWidth;
  final Color overlayColor;
  final double borderRadius;
  final double borderLength;
  final double cutOutSize;

  QrScannerOverlayShape({
    this.borderColor = Colors.red,
    this.borderWidth = 3.0,
    this.overlayColor = const Color.fromRGBO(0, 0, 0, 80),
    this.borderRadius = 0,
    this.borderLength = 40,
    this.cutOutSize = 250,
  });

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.all(10.0);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(getOuterPath(rect), Offset.zero);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    Path getLeftTopPath(Rect rect) {
      return Path()
        ..moveTo(rect.left, rect.bottom)
        ..lineTo(rect.left, rect.top)
        ..lineTo(rect.right, rect.top);
    }
    return getLeftTopPath(rect)
      ..lineTo(rect.right, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.top);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final width = rect.width;
    final borderWidthSize = width / 2;
    final height = rect.height;
    final borderOffset = borderWidth / 2;
    final _borderLength = borderLength > cutOutSize / 2 + borderOffset ? cutOutSize / 2 + borderOffset : borderLength;
    final _cutOutSize = cutOutSize < width ? cutOutSize : width - borderOffset;

    final backgroundPaint = Paint()
      ..color = overlayColor
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    final boxPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.dstOut;

    final cutOutRect = Rect.fromLTWH(
      rect.left + width / 2 - _cutOutSize / 2 + borderOffset,
      rect.top + height / 2 - _cutOutSize / 2 + borderOffset,
      _cutOutSize - borderOffset * 2,
      _cutOutSize - borderOffset * 2,
    );

    canvas
      ..saveLayer(rect, backgroundPaint)
      ..drawRect(rect, backgroundPaint)
      ..drawRRect(
        RRect.fromRectAndRadius(cutOutRect, Radius.circular(borderRadius)),
        boxPaint,
      )
      ..restore();

    canvas.drawRRect(
      RRect.fromRectAndRadius(cutOutRect, Radius.circular(borderRadius)),
      borderPaint,
    );
  }

  @override
  ShapeBorder scale(double t) => this;
}