import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://your-app.koyeb.app/api/v1',
);

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late final Dio _dio;

  void init() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('access_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        return handler.next(error);
      },
    ));
  }

  // ── Auth ────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final res = await _dio.post('/auth/register', data: {
      'email': email,
      'password': password,
      'full_name': fullName,
    });
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getMe() async {
    final res = await _dio.get('/auth/me');
    return res.data as Map<String, dynamic>;
  }

  // ── Compression ─────────────────────────────────────────────────

  Future<Map<String, dynamic>> compressImage({
    required String filePath,
    required String fileName,
    required List<int> fileBytes,
    int quality = 80,
    String outputFormat = 'auto',
    int? maxWidth,
    int? maxHeight,
    void Function(int, int)? onSendProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        fileBytes,
        filename: fileName,
      ),
    });

    final params = <String, dynamic>{
      'quality': quality,
      'output_format': outputFormat,
      if (maxWidth != null) 'max_width': maxWidth,
      if (maxHeight != null) 'max_height': maxHeight,
    };

    final res = await _dio.post(
      '/compress',
      data: formData,
      queryParameters: params,
      onSendProgress: onSendProgress,
    );
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getHistory({
    int page = 1,
    int limit = 20,
  }) async {
    final res = await _dio.get('/compress/history', queryParameters: {
      'page': page,
      'limit': limit,
    });
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getStats() async {
    final res = await _dio.get('/compress/stats');
    return res.data as Map<String, dynamic>;
  }

  Future<void> deleteRecord(String recordId) async {
    await _dio.delete('/compress/history/$recordId');
  }
}
