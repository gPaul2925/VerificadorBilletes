import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final cameras = await availableCameras();
  runApp(MyApp(camera: cameras.first));
}

class MyApp extends StatelessWidget {
  final CameraDescription camera;
  const MyApp({super.key, required this.camera});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightGreenAccent),
      ),
      home: CameraScreen(camera: camera),
    );
  }
}

class CameraScreen extends StatefulWidget {
  final CameraDescription camera;
  const CameraScreen({super.key, required this.camera});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraController _controller;
  final TextRecognizer _textRecognizer = TextRecognizer();
  DatosBillete? _billete;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = CameraController(widget.camera, ResolutionPreset.high);
    _controller.initialize().then((_) => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _recognizeText() async {
    setState(() {
      isLoading = true;
    });
    if (!_controller.value.isInitialized) return;
    final image = await _controller.takePicture();
    final inputImage = InputImage.fromFilePath(image.path);

    final RecognizedText recognizedText = await _textRecognizer.processImage(
      inputImage,
    );
    setState(() {
      _billete = _extraerDatosBilletes(recognizedText);
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller.value.previewSize?.height ?? 0,
                height: _controller.value.previewSize?.width ?? 0,
                child: CameraPreview(_controller),
              ),
            ),
          ),
          if (isLoading)
            Positioned.fill(
              child: Container(
                color: Colors.black45,
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Center(
              child: ElevatedButton(
                onPressed: _recognizeText,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.greenAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Escanear'),
              ),
            ),
          ),
          if (_billete != null)
            Positioned(
              bottom: 100,
              left: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _billete!.valido ? Colors.green : Colors.red,
                    width: 2,
                  ),
                ),
                child: Text(
                  _billete.toString(),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
        ],
      ),
    );
  }

  DatosBillete _extraerDatosBilletes(RecognizedText text) {
    DatosBillete resultado = DatosBillete(valor: '', serie: '', valido: false);
    const valoresBillete = ['20', '50', '10', '100', '200'];
    String? valorDetectado;
    String? serieDetectada;

    for (final block in text.blocks) {
      if (block.text.length <= 3 && valoresBillete.contains(block.text)) {
        valorDetectado = block.text;
        continue;
      }

      if (block.text.length == 11 &&
          RegExp(r'^\d{9}\s[AB]$').hasMatch(block.text)) {
        serieDetectada = block.text;
      }

      if (valorDetectado != null && serieDetectada != null) {
        final valido = verificarValidezBillete(int.parse(serieDetectada.split(' ')[0]), int.parse(valorDetectado));
        return resultado = DatosBillete(
          valor: valorDetectado,
          serie: serieDetectada,
          valido: valido,
        );
      }
    }
    return resultado;
  }

  bool verificarValidezBillete(int serie,int valor) {
    const List<Range> ranges = [
  // Bs 50
  Range(start: 67250001, end: 67700000, denom: 50),
  Range(start: 69050001, end: 69500000, denom: 50),
  Range(start: 69500001, end: 69950000, denom: 50),
  Range(start: 69950001, end: 70400000, denom: 50),
  Range(start: 70400001, end: 70850000, denom: 50),
  Range(start: 70850001, end: 71300000, denom: 50),
  Range(start: 76310012, end: 85139995, denom: 50),
  Range(start: 86400001, end: 86850000, denom: 50),
  Range(start: 90900001, end: 91350000, denom: 50),
  Range(start: 91800001, end: 92250000, denom: 50),

  // Bs 20
  Range(start: 87280145, end: 91646549, denom: 20),
  Range(start: 96650001, end: 97100000, denom: 20),
  Range(start: 99800001, end: 100250000, denom: 20),
  Range(start: 100250001, end: 100700000, denom: 20),
  Range(start: 109250001, end: 109700000, denom: 20),
  Range(start: 110600001, end: 111050000, denom: 20),
  Range(start: 111050001, end: 111500000, denom: 20),
  Range(start: 111950001, end: 112400000, denom: 20),
  Range(start: 112400001, end: 112850000, denom: 20),
  Range(start: 112850001, end: 113300000, denom: 20),
  Range(start: 114200001, end: 114650000, denom: 20),
  Range(start: 114650001, end: 115100000, denom: 20),
  Range(start: 115100001, end: 115550000, denom: 20),
  Range(start: 118700001, end: 119150000, denom: 20),
  Range(start: 119150001, end: 119600000, denom: 20),
  Range(start: 120500001, end: 120950000, denom: 20),

  // Bs 10
  Range(start: 77100001, end: 77550000, denom: 10),
  Range(start: 78000001, end: 78450000, denom: 10),
  Range(start: 78900001, end: 96350000, denom: 10),
  Range(start: 96350001, end: 96800000, denom: 10),
  Range(start: 96800001, end: 97250000, denom: 10),
  Range(start: 98150001, end: 98600000, denom: 10),
  Range(start: 104900001, end: 105350000, denom: 10),
  Range(start: 105350001, end: 105800000, denom: 10),
  Range(start: 106700001, end: 107150000, denom: 10),
  Range(start: 107600001, end: 108050000, denom: 10),
  Range(start: 108050001, end: 108500000, denom: 10),
  Range(start: 109400001, end: 109850000, denom: 10),
];
    for (final r in ranges) {
      if (r.denom != valor) continue;
      if (serie >= r.start && serie <= r.end) {
        return false; 
      }
    }
    return true; 
  }
}

class DatosBillete {
  final String valor;
  final String serie;
  final bool valido;

  DatosBillete({
    required this.valor,
    required this.serie,
    required this.valido,
  });

  @override
  String toString() {
    if (valor.isEmpty && serie.isEmpty) return 'No se detectaron billetes';
    final estado = valido ? 'válido' : 'NO válido';
    return 'Valor: $valor\nSerie: $serie\nEstado: $estado';
  }
}

class Range {
  final int start;
  final int end;
  final int denom;

  const Range({required this.start, required this.end, required this.denom});
}
