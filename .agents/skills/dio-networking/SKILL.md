---
name: dio-networking
description: >
  Implement robust REST API networking in Flutter using Dio. Covers interceptors, token
  refresh, error handling, timeouts, and logging. Use when connecting to external APIs
  or custom backends.
---

# Networking with Dio

## Purpose

The standard `http` package is too low-level for complex apps. `Dio` provides built-in support
for interceptors, global configuration, form data, and request cancellation. This skill ensures
network layers are robust, handle token expiration gracefully, and provide clear error messages
rather than silent failures.

## When to Activate

- Creating a new remote data source
- Integrating a REST API (GET, POST, PUT, DELETE)
- Implementing JWT authentication and automatic token refresh
- Setting up global API error handling

## When NOT to Activate

- If the app exclusively uses Firebase/Firestore (use the Firebase SDKs instead)
- GraphQL backends (use `graphql_flutter` or `ferry`)

---

## 1. Setup & Global Configuration

Provide a single, configured `Dio` instance via Riverpod/GetIt. Do not create `new Dio()` in every data source.

```yaml
dependencies:
  dio: ^5.4.0
dev_dependencies:
  pretty_dio_logger: ^1.3.1 # Highly recommended for debugging
```

```dart
// core/network/dio_provider.dart
@riverpod
Dio dioClient(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.myapp.com/v1',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  // Add Loggers (only in debug mode)
  if (kDebugMode) {
    dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }

  // Add Auth Interceptor
  dio.interceptors.add(AuthInterceptor(ref));

  return dio;
}
```

---

## 2. The Auth Interceptor (Token Injection)

Automatically inject the Bearer token into every request.

```dart
// core/network/interceptors/auth_interceptor.dart
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this.ref);
  final Ref ref;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // Skip token for specific routes (e.g., login, register)
    if (options.extra['requiresAuth'] == false) {
      return handler.next(options);
    }

    // Get token from local storage / auth provider
    final token = await ref.read(authRepositoryProvider).getAccessToken();
    
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    
    return handler.next(options);
  }
}
```

---

## 3. Automatic Token Refresh

If a request fails with 401 Unauthorized, automatically fetch a new token and retry the original request.

```dart
// Inside AuthInterceptor...

@override
void onError(DioException err, ErrorInterceptorHandler handler) async {
  // If 401 Unauthorized
  if (err.response?.statusCode == 401) {
    try {
      // 1. Fetch new token (ensure this is a different Dio instance or disables the interceptor to prevent loops)
      final newToken = await ref.read(authRepositoryProvider).refreshToken();
      
      if (newToken != null) {
        // 2. Update the header of the failed request
        err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
        
        // 3. Create a new Dio instance to retry the request
        final retryDio = Dio();
        final response = await retryDio.fetch(err.requestOptions);
        
        // 4. Resolve the original request with the new successful response
        return handler.resolve(response);
      }
    } catch (refreshError) {
      // Refresh failed (e.g. refresh token expired) -> Force logout
      ref.read(authRepositoryProvider).logout();
    }
  }
  
  // Pass the error down if it wasn't a 401 or refresh failed
  return handler.next(err);
}
```

---

## 4. Error Handling & Mapping

Never expose `DioException` to the UI or Domain layer. Catch it in the Data layer and map it to a domain `Failure`.

```dart
// core/errors/network_exception_handler.dart
Failure handleDioError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const NetworkFailure('Connection timed out. Please try again.');
      
    case DioExceptionType.badResponse:
      final statusCode = e.response?.statusCode;
      final data = e.response?.data;
      
      // Extract custom API error messages if they exist
      final message = data is Map ? data['message'] : 'Server error';
      
      if (statusCode == 404) return ServerFailure(404, 'Resource not found');
      if (statusCode == 500) return ServerFailure(500, 'Internal server error');
      return ServerFailure(statusCode ?? 0, message);
      
    case DioExceptionType.connectionError:
      return const NetworkFailure('No internet connection.');
      
    default:
      return const ServerFailure(0, 'An unexpected error occurred.');
  }
}

// Usage in Remote Data Source:
Future<UserModel> fetchUser(String id) async {
  try {
    final response = await _dio.get('/users/$id');
    return UserModel.fromJson(response.data);
  } on DioException catch (e) {
    // Map the error before throwing it to the repository
    throw handleDioError(e); 
  }
}
```

---

## 5. Canceling Requests

Cancel ongoing requests if the user leaves the screen before they finish.

```dart
class UserRemoteDataSource {
  // Create a token
  final CancelToken _cancelToken = CancelToken();

  Future<void> fetchData() async {
    try {
      await _dio.get('/data', cancelToken: _cancelToken);
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        print('Request canceled!');
      }
    }
  }

  void dispose() {
    // Cancel the request when the repository/provider is disposed
    _cancelToken.cancel('User navigated away');
  }
}
```

---

## Anti-Patterns

❌ **Creating `Dio()` locally in functions** — Prevents global configuration, interceptors, and connection pooling.
❌ **Ignoring Timeouts** — The default timeout is infinite. If the server hangs, the app freezes forever. Always set `connectTimeout` and `receiveTimeout`.
❌ **Printing responses with `print()`** — Causes massive console spam and can freeze the IDE. Use `PrettyDioLogger`.
❌ **Leaking `DioException` to the UI** — UI should only know about Domain `Failure`s, not Dio's internal error types.

---

## Implementation Checklist

- [ ] Global `Dio` instance is provided via dependency injection.
- [ ] `connectTimeout` and `receiveTimeout` are explicitly set.
- [ ] `PrettyDioLogger` is added to interceptors (only in Debug mode).
- [ ] Authentication token is injected automatically via an `Interceptor`.
- [ ] 401 Unauthorized responses trigger an automatic token refresh.
- [ ] All `DioException`s are caught in the data layer and mapped to domain `Failure`s.

---

## References

- [Dio Package](https://pub.dev/packages/dio)
- [Pretty Dio Logger](https://pub.dev/packages/pretty_dio_logger)
