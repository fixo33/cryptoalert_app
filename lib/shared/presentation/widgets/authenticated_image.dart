import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/shared/domain/repositories/token_repository.dart';
import 'package:tradevigil/environments/environment.dart';

class AuthenticatedImage extends StatefulWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Widget? errorWidget;
  final Widget? loadingWidget;
  final BorderRadius? borderRadius;

  const AuthenticatedImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.errorWidget,
    this.loadingWidget,
    this.borderRadius,
  });

  @override
  State<AuthenticatedImage> createState() => _AuthenticatedImageState();
}

class _AuthenticatedImageState extends State<AuthenticatedImage> {
  Future<Uint8List>? _imageFuture;
  final TokenRepository _tokenRepository = sl<TokenRepository>();

  @override
  void initState() {
    super.initState();
    _imageFuture = _loadImage();
  }

  @override
  void didUpdateWidget(AuthenticatedImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.imageUrl != oldWidget.imageUrl) {
      _imageFuture = _loadImage();
    }
  }

  String _processImageUrl(String originalUrl) {
    // Si la URL ya es completa (contiene http:// o https://), verificar si usa localhost
    if (originalUrl.startsWith('http://') ||
        originalUrl.startsWith('https://')) {
      // Reemplazar localhost o 127.0.0.1 con la baseUrl del environment
      if (originalUrl.contains('localhost') ||
          originalUrl.contains('127.0.0.1')) {
        final uri = Uri.parse(originalUrl);
        final pathWithQuery =
            uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
        return '${Environment.baseUrl}$pathWithQuery';
      }
      return originalUrl;
    }

    // Si es una ruta relativa, agregarle la baseUrl
    final cleanUrl =
        originalUrl.startsWith('/') ? originalUrl : '/$originalUrl';
    return '${Environment.baseUrl}$cleanUrl';
  }

  Future<Uint8List> _loadImage() async {
    try {
      final token = await _tokenRepository.fetchToken();
      final headers = <String, String>{};

      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final processedUrl = _processImageUrl(widget.imageUrl);
      final response = await http.get(
        Uri.parse(processedUrl),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        throw HttpException('Failed to load image: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading authenticated image: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _imageFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildContainer(
            child: widget.loadingWidget ??
                const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return _buildContainer(
            child: widget.errorWidget ??
                const Icon(
                  Icons.image,
                  size: 30,
                ),
          );
        }

        final imageWidget = Image.memory(
          snapshot.data!,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
        );

        return _buildContainer(child: imageWidget);
      },
    );
  }

  Widget _buildContainer({required Widget child}) {
    if (widget.borderRadius != null) {
      return ClipRRect(
        borderRadius: widget.borderRadius!,
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: child,
        ),
      );
    }

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: child,
    );
  }
}
