import 'dart:developer';
import 'package:fuodz/betting/app/services/api_call_status.dart';
import 'package:fuodz/client/requests/movies.request.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/tickets/models/Chairs.dart';
import 'package:fuodz/tickets/models/Movies.dart';
import 'package:fuodz/tickets/models/Ticket.dart';
import 'package:get/get.dart';
import '../../../client/models/api_response.dart';

class TicketDashboardController extends GetxController {
  MoviesRequest moviesRequest = MoviesRequest();
  ApiCallStatus apiCallStatus = ApiCallStatus.success;

  List<Movies>? movies = [];
  List<Movies>? popularMovies = [];
  List<Chair>? Chairs = [];
  @override
  void onInit() {
    getMovies();
    getMyTicket();
    getPopularMovies();
    super.onInit();
  }

  List<Ticket>? ticket = [];
  Future<List<Ticket>?> getMyTicket() async {
    update();
    apiCallStatus = ApiCallStatus.loading;
    log("Ticket call $apiCallStatus");
    var user = await AuthServices.getCurrentUser();
    log("Ticket user $user");
    ApiResponse resp = await moviesRequest.getMyTickets(user.id);
log("Ticket resp $resp");
    log("My Ticket Data ${resp.data.toString()}");
    ticket = resp.data.map((jsonObject) => Ticket.fromJson(jsonObject)).toList();
    apiCallStatus = ApiCallStatus.success;
    update();

    return ticket;
  }

  Future<List<Movies>?> getTickets() async {
    apiCallStatus = ApiCallStatus.loading;
    log("Ticket getcall $apiCallStatus");
    update();
    ApiResponse resp = await moviesRequest.getTickets();
    log("Ticket getrespo $resp");

    movies =
        resp.data.map((jsonObject) => Movies.fromJson(jsonObject)).toList();
        log("Ticket movuew $movies");
    apiCallStatus = ApiCallStatus.success;
    update();
    return movies;
  }

  Future<List<Movies>?> getMovies() async {
    apiCallStatus = ApiCallStatus.loading;
    ApiResponse resp = await moviesRequest.getMovies();
    print("Movies Data:${resp.body}");
    print("Movies Data:${Response}");

    movies =
        resp.data.map((jsonObject) => Movies.fromJson(jsonObject)).toList();
    print("Movies:${movies}");
    apiCallStatus = ApiCallStatus.success;
    return movies;
  }

  Future<List<Movies>?> getPopularMovies() async {
    apiCallStatus = ApiCallStatus.loading;
    update();
    ApiResponse resp = await moviesRequest.getPopularMovies();
    print("Popular Data:${resp.body}");
    print("Popular Data:${Response}");

    popularMovies =
        resp.data.map((jsonObject) => Movies.fromJson(jsonObject)).toList();
    apiCallStatus = ApiCallStatus.success;
    update();
    return movies;
  }
}
