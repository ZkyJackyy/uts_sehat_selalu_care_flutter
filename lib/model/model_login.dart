// To parse this JSON data, do
//
//     final modelLogin = modelLoginFromJson(jsonString);

import 'dart:convert';

ModelLogin modelLoginFromJson(String str) => ModelLogin.fromJson(json.decode(str));

String modelLoginToJson(ModelLogin data) => json.encode(data.toJson());

class ModelLogin {
    bool isSuccess;
    String message;
    Data data;

    ModelLogin({
        required this.isSuccess,
        required this.message,
        required this.data,
    });

    factory ModelLogin.fromJson(Map<String, dynamic> json) => ModelLogin(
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
    int id;
    String username;
    String email;
    String fullname;
    // DateTime tglDaftar;

    Data({
        required this.id,
        required this.username,
        required this.email,
        required this.fullname,
        // required this.tglDaftar,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        username: json["username"],
        email: json["email"],
        fullname: json["fullname"],
        // tglDaftar: DateTime.parse(json["tgl_daftar"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "username": username,
        "email": email,
        "fullname": fullname,
        // "tgl_daftar": tglDaftar.toIso8601String(),
    };
}
