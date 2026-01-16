// To parse this JSON data, do
//
//     final modelRegister = modelRegisterFromJson(jsonString);

import 'dart:convert';

ModelRegister modelRegisterFromJson(String str) => ModelRegister.fromJson(json.decode(str));

String modelRegisterToJson(ModelRegister data) => json.encode(data.toJson());

class ModelRegister {
    bool isSuccess;
    String message;
    Data data;

    ModelRegister({
        required this.isSuccess,
        required this.message,
        required this.data,
    });

    factory ModelRegister.fromJson(Map<String, dynamic> json) => ModelRegister(
        isSuccess: json["isSuccess"],
        message: json["message"],
        data: Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "isSuccess": isSuccess,
        "message": message,
        "data": data.toJson(),
    };
}

class Data {
    String username;
    String email;
    String password;
    String fullname;

    Data({
        required this.username,
        required this.email,
        required this.password,
        required this.fullname,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        username: json["username"],
        email: json["email"],
        password: json["password"],
        fullname: json["fullname"],
    );

    Map<String, dynamic> toJson() => {
        "username": username,
        "email": email,
        "password": password,
        "fullname": fullname,
    };
}
