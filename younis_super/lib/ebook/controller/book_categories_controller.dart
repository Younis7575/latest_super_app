import 'package:fuodz/constants/api.dart';
import 'package:fuodz/ebook/models/book_categories_model.dart'; 
import 'package:fuodz/tickets/models/ticket_category_model.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class BookCategoryController extends GetxController {
  var bookCategory = CategoryModel().obs;
  var books = EBookModel().obs;
  var allBooks = EBookModel().obs;

  var isLoading = false.obs;
  var isError = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchBookCategory();
    fetchBooks();
  }

  void fetchBookCategory() async {
    try {
      // var appId = await SharedPrefs().getAppId();

      var response =
          await http.get(Uri.parse(Api.baseUrl + '/getcategories/24'));
          print("Book responce ${response.body}");

      if (response.statusCode == 200) {
        var jsonResponse = jsonDecode(response.body);
        bookCategory.value = CategoryModel.fromJson(jsonResponse);

        update();
      } else {
        throw Exception('Failed to load data');
      }
    } catch (e, stackTrace) {
      print('Error: $e StackTrace: $stackTrace');
    }
  }

  void fetchBooksByCategory(categoryId) async {
    // try {
    isLoading.value = true;
    var response = await http
        .get(Uri.parse('${Api.baseUrl}/ebooks/categories/get/$categoryId'));

    // if (response.statusCode == 200) {
    var jsonResponse = jsonDecode(response.body);
    books.value = EBookModel.fromJson(jsonResponse);
    isLoading.value = false;
    update();
    // } else {
    //   throw Exception('Failed to load books');
    // }
    // } catch (e, stackTrace) {
    //   print('Error: $e StackTrace: $stackTrace');
    // }
  }

  void fetchBooks() async {
    //try {
    var response = await http.get(Uri.parse('${Api.baseUrl}/ebooks/get'));

    // if (response.statusCode == 200) {
    var jsonResponse = jsonDecode(response.body);
    allBooks.value = EBookModel.fromJson(jsonResponse);
    //isLoading.value = false;
    update();
    // } else {
    //   throw Exception('Failed to load books');
    // }
    // } catch (e, stackTrace) {
    //   print('Error: $e StackTrace: $stackTrace');
    // }
  }

  // void fetchBooksByCategory(String categoryId) {
  //   var filteredBooks = bookCategory.value.data
  //       ?.where((book) => book.categoryId == categoryId)
  //       .toList();
  //   if (filteredBooks != null) {
  //     books.value = filteredBooks;
  //   }
  // }
}
