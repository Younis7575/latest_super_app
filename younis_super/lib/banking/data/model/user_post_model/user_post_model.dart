
import 'package:fuodz/utils/safe.dart';
import 'dart:io';

class UserPostModel{
  final String firstname;
  final String lastName;
  final String mobile;
  final String email;
  final String username;
  final String countryCode;
  final String country;
  final String mobileCode;
  final File? image;
  final String? address;
  final String? state;
  final String? zip;
  final String? city;


  UserPostModel({
    required this.firstname,required this.lastName,required this.mobile,required this.email,required this.username,required this.countryCode,
    required this.country,required this.mobileCode,required this.image,required this.address,required this.state,required this.zip,required this.city
  });





  factory UserPostModel.fromMap(Map<String, dynamic> map) {
    return UserPostModel(
      firstname: Safe.str(map['firstname']),
      lastName: Safe.str(map['lastName']),
      mobile: Safe.str(map['mobile']),
      email: Safe.str(map['email']),
      username: Safe.str(map['username']),
      countryCode: Safe.str(map['countryCode']),
      country: Safe.str(map['country']),
      mobileCode: Safe.str(map['mobileCode']),
      image: map['image'] as File,
      address: Safe.str(map['address']),
      state: Safe.str(map['state']),
      zip: Safe.str(map['zip']),
      city: Safe.str(map['city']),
    );
  }
}