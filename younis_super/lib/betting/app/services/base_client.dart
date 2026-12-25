import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../components/custom_snackbar.dart';
import 'api_exceptions.dart';

enum RequestType {
  get,
  post,
  put,
  delete,
}

class BaseClient {
  static final Dio _dio = Dio()
    ..interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ));

  /// dio getter (used for testing)
  static get dio => _dio;

  /// perform safe api request
  static safeApiCall(
    String url,
    RequestType requestType, {
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    required Function(Response response) onSuccess,
    Function(ApiException)? onError,
    Function(int value, int progress)? onReceiveProgress,
    Function(int total, int progress)?
        onSendProgress, // while sending (uploading) progress
    Function? onLoading,
    dynamic data,
  }) async {
    try {
    // 1) indicate loading state
    await onLoading?.call();
    // 2) try to perform http request
    late Response response;
    if (requestType == RequestType.get) {
      response = await _dio.get(
        url,
        onReceiveProgress: onReceiveProgress,
        queryParameters: queryParameters,
        options: Options(
          headers: headers,
        ),
      );
    } else if (requestType == RequestType.post) {
      response = await _dio.post(
        url,
        data: data,
        onReceiveProgress: onReceiveProgress,
        onSendProgress: onSendProgress,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
    } else if (requestType == RequestType.put) {
      response = await _dio.put(
        url,
        data: data,
        onReceiveProgress: onReceiveProgress,
        onSendProgress: onSendProgress,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
    } else {
      response = await _dio.delete(
        url,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
    }
    // 3) return response (api done successfully)
    await onSuccess(response);
    } on DioError catch (e) {
      // A refused request (e.g. a bet over the limit) must not crash the screen while it is loading.
      onError?.call(ApiException(url: url, message: e.message, response: e.response, statusCode: e.response?.statusCode));
    }
    // } on DioError catch (error, stack) {
    //   print(stack);
    //   // dio error (api reach the server but not performed successfully
    //   _handleDioError(error: error, url: url, onError: onError);
    // } on SocketException {
    //   // No internet connection
    //   _handleSocketException(url: url, onError: onError);
    // } on TimeoutException {
    //   // Api call went out of time
    //   _handleTimeoutException(url: url, onError: onError);
    // } catch (error) {
    //   // unexpected error for example (parsing json error)
    //   _handleUnexpectedException(url: url, onError: onError, error: error);
    // }
  }

  /// download file
  static download(
      {required String url, // file url
      required String savePath, // where to save file
      Function(ApiException)? onError,
      Function(int value, int progress)? onReceiveProgress,
      required Function onSuccess}) async {
    try {
      await _dio.download(
        url,
        savePath,
        options: Options(
            receiveTimeout: Duration(seconds: 9999).inSeconds,
            sendTimeout: Duration(seconds: 9999).inSeconds),
        onReceiveProgress: onReceiveProgress,
      );
      onSuccess();
    } catch (error) {
      var exception = ApiException(url: url, message: error.toString());
      onError?.call(exception) ?? _handleError(error.toString());
    }
  }





  static handleApiError(ApiException apiException) {
    String msg = apiException.toString();
    log("msg1 $msg");
    CustomSnackBar.showCustomErrorToast(message: msg);
  }

  /// handle errors without response (500, out of time, no internet,..etc)
  static _handleError(String msg) {
    log("msg $msg");
    CustomSnackBar.showCustomErrorToast(message: msg);
  }
}
