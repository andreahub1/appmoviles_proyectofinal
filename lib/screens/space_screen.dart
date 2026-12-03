
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

class SpaceScreen extends StatefulWidget {
  const SpaceScreen({super.key});

  @override
  State<SpaceScreen> createState() => _SpaceScreenState();
}

class _SpaceScreenState extends State<SpaceScreen> {
  late WebViewController _controller;

  bool _loading = true;
  bool _pageLoaded = false;
  bool _sendingTextures = false;
  String? _error;

  static const List<String> _textureFiles = [
    '2k_sun.jpg',
    '2k_mercury.jpg',
    '2k_venus_surface.jpg',
    '2k_earth_daymap.jpg',
    '2k_earth_clouds.jpg',
    '2k_moon.jpg',
    '2k_mars.jpg',
    '2k_jupiter.jpg',
    '2k_saturn.jpg',
    '2k_saturn_ring_alpha.png',
    '2k_uranus.jpg',
    '2k_neptune.jpg',
    '2k_stars_milky_way.jpg',
  ];

  @override
  void initState() {
    super.initState();

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
    );

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    _initializeWebView();
  }

  Future<void> _initializeWebView() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
      _pageLoaded = false;
      _sendingTextures = false;
    });

    try {
      _controller = WebViewController();

      await _controller.setJavaScriptMode(
        JavaScriptMode.unrestricted,
      );

      await _controller.setBackgroundColor(
        const Color(0xFF02030B),
      );

      await _controller.setOnConsoleMessage(
        (JavaScriptConsoleMessage message) {
          debugPrint(
            'COSMOVIEW JS [${message.level.name}]: '
            '${message.message}',
          );
        },
      );

      await _controller.setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            debugPrint('COSMOVIEW: Iniciando carga: $url');
          },
          onPageFinished: (url) async {
            debugPrint('COSMOVIEW: Página cargada: $url');

            if (!_pageLoaded) {
              _pageLoaded = true;
              await _sendTexturesToWebView();
            }
          },
          onWebResourceError: (error) {
            debugPrint(
              'COSMOVIEW ERROR WEBVIEW: ${error.description}',
            );

            debugPrint(
              'COSMOVIEW URL ERROR: ${error.url}',
            );

            if (mounted && error.isForMainFrame == true) {
              setState(() {
                _error = error.description;
                _loading = false;
              });
            }
          },
        ),
      );

      debugPrint('COSMOVIEW: Cargando escenario espacial...');

      await _controller.loadFlutterAsset(
        'assets/space/index.html',
      );
    } catch (error) {
      debugPrint('COSMOVIEW ERROR INICIALIZACION: $error');

      if (mounted) {
        setState(() {
          _error = error.toString();
          _loading = false;
        });
      }
    }
  }

  Future<void> _sendTexturesToWebView() async {
    if (_sendingTextures || !mounted) return;

    _sendingTextures = true;

    try {
      debugPrint('COSMOVIEW: Enviando texturas desde Flutter...');

      for (final file in _textureFiles) {
        final assetPath = 'assets/space/textures/$file';

        try {
          final byteData = await rootBundle.load(assetPath);

          final bytes = byteData.buffer.asUint8List(
            byteData.offsetInBytes,
            byteData.lengthInBytes,
          );

          final base64Image = base64Encode(bytes);

          final mimeType = file.endsWith('.png')
              ? 'image/png'
              : 'image/jpeg';

          final dataUrl = 'data:$mimeType;base64,$base64Image';

          await _controller.runJavaScript(
            'window.cosmoReceiveTexture('
            '${jsonEncode(file)},'
            '${jsonEncode(dataUrl)}'
            ');',
          );

          debugPrint(
            'COSMOVIEW: Textura enviada: $file '
            '(${bytes.length} bytes)',
          );
        } catch (error) {
          debugPrint(
            'COSMOVIEW ERROR ENVIANDO $file: $error',
          );

          await _controller.runJavaScript(
            'window.cosmoTextureError('
            '${jsonEncode(file)},'
            '${jsonEncode(error.toString())}'
            ');',
          );
        }
      }

      await _controller.runJavaScript(
        'window.cosmoTexturesFinished();',
      );

      debugPrint('COSMOVIEW: Envío de texturas finalizado.');

      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    } catch (error) {
      debugPrint('COSMOVIEW ERROR TEXTURAS: $error');

      if (mounted) {
        setState(() {
          _error = 'No se pudieron enviar las texturas: $error';
          _loading = false;
        });
      }
    } finally {
      _sendingTextures = false;
    }
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF02030B),
      body: Stack(
        children: [
          if (_error == null)
            Positioned.fill(
              child: WebViewWidget(
                controller: _controller,
              ),
            ),

          if (_loading && _error == null)
            const ColoredBox(
              color: Color(0xFF02030B),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      color: Color(0xFF9D8CFF),
                    ),
                    SizedBox(height: 18),
                    Text(
                      'Preparando el universo...',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          if (_error != null)
            Positioned.fill(
              child: ColoredBox(
                color: const Color(0xFF02030B),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.redAccent,
                          size: 45,
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          'No se pudo cargar el espacio',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white60,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _initializeWebView,
                          child: const Text('Intentar de nuevo'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
