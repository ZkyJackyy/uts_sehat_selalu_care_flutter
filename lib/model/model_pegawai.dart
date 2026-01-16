// To parse this JSON data, do
//
//     final modelEmployee = modelEmployeeFromJson(jsonString);

import 'dart:convert';

ModelEmployee modelEmployeeFromJson(String str) => ModelEmployee.fromJson(json.decode(str));

String modelEmployeeToJson(ModelEmployee data) => json.encode(data.toJson());

class ModelEmployee {
    bool isSuccess;
    String message;
    List<Datum> data;

    ModelEmployee({
        required this.isSuccess,
        required this.message,
        required this.data,
    });

    factory ModelEmployee.fromJson(Map<String, dynamic> json) => ModelEmployee(
        isSuccess: json["isSuccess"],
        message: json["message"],
        data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "isSuccess": isSuccess,
        "message": message,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
    };
}

class Datum {
    String id;
    String name;
    String role;
    String phone;
    String email;
    String department;
    DateTime createdAt;
    DateTime updatedAt;

    Datum({
        required this.id,
        required this.name,
        required this.role,
        required this.phone,
        required this.email,
        required this.department,
        required this.createdAt,
        required this.updatedAt,
    });

    factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        name: json["name"],
        role: json["role"],
        phone: json["phone"],
        email: json["email"],
        department: json["department"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "role": role,
        "phone": phone,
        "email": email,
        "department": department,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
    };
}
