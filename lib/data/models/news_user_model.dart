import 'dart:ffi';

import 'package:news_pulse/domain/entities/news_user.dart';

class NewsUserModel extends NewsUser {
  new({
    required super.id,
    required super.name,
    required super.username,
    required super.email,
    required super.address,
    required super.phone,
    required super.website,
    required super.company,
  });

  factory NewsUserModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as int;
    final name = json['name'] as String;
    final username = json['username'] as String;
    final email = json['email'] as String;
    final address = Address.fromJson(json['address'] as Map<String, dynamic>);
    final phone = json['phone'] as String;
    final website = json['website'] as String;
    final company = Company.fromJson(json['company'] as Map<String, dynamic>);

    return NewsUserModel(
      id: id,
      name: name,
      username: username,
      email: email,
      address: address,
      phone: phone,
      website: website,
      company: company,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'address': address.toJson(),
      'phone': phone,
      'website': website,
      'company': company.toJson(),
    };
  }
}
