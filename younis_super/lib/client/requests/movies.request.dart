import 'dart:developer';

import 'package:fuodz/client/models/api_response.dart';
import 'package:fuodz/services/http.service.dart';

class MoviesRequest extends HttpService {
  //
  Future<ApiResponse> getTickets() async {
    final apiResult = await get(
      '/tickets',
    );
    log("Ticket R2 $apiResult");

     
    final apiResponse = ApiResponse.fromResponse(apiResult);
    print("Ticket History${apiResponse.body}");
    log("Ticket R2 history $apiResponse");
    return apiResponse;

  }

    Future<ApiResponse> getMyTickets(userId) async {
    final apiResult = await get(
      '/tickets/history/$userId'
    );
    print("Ticket History${apiResult.data}");


    
    final apiResponse = ApiResponse.fromResponse(apiResult);
    log("Ticket R2 $apiResponse");
    return apiResponse;
  }

  Future<ApiResponse> getMovies() async {
    final apiResult = await get('/movies');

    final apiResponse = ApiResponse.fromResponse(apiResult);
    return apiResponse;
  }

  Future<ApiResponse> getPopularMovies() async {
    final apiResult = await get('/movies');

    final apiResponse = ApiResponse.fromResponse(apiResult);
    return apiResponse;
  }

  Future<ApiResponse> getChairs() async {
    final apiResult = await get('/chairs');

    final apiResponse = ApiResponse.fromResponse(apiResult);
    print("Select Api data ${apiResponse.data}");
    print("Select Api data ${apiResult.data}");
    return apiResponse;
  }
}
