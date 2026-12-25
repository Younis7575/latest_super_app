import 'package:fuodz/tickets/models/Movies.dart';
import 'package:get/get.dart';
import '../../../betting/app/services/api_call_status.dart';


class TicketDetailController extends GetxController {
  ApiCallStatus apiCallStatus = ApiCallStatus.success;
  var movies = <Movies>[].obs; 
  
  void setMovies(List<Movies> movieList) {
    movies.value = movieList;
  }
  


}