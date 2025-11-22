import 'dart:convert';
import 'package:flutter/material.dart';

class Note {
  final String id;
  String title;
  String content;
  DateTime createdAt;
  int colorValue;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.colorValue,
  });

  factory Note.create({
    required String title,
    required String content,
    int? colorValue,
  }) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    return Note(
      id: id,
      title: title,
      content: content,
      createdAt: DateTime.now(),
      colorValue: colorValue ?? Colors.white.value,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'createdAt': createdAt.toIso8601String(),
    'colorValue': colorValue,
  };

  factory Note.fromJson(Map<String, dynamic> json) {
    dynamic rawColor = json['colorValue'];

    int color = Colors.white.value;

    if (rawColor is int) {
      color = rawColor;
    } else if (rawColor is String && rawColor.isNotEmpty) {
      color = int.tryParse(rawColor) ?? Colors.white.value;
    }

    return Note(
      id: json['id'],
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      colorValue: color,
    );
  }

  static List<Note> listFromJson(String jsonString) {
    if (jsonString.isEmpty) return [];
    final data = json.decode(jsonString) as List;
    return data.map((e) => Note.fromJson(e)).toList();
  }

  static String listToJson(List<Note> notes) {
    return json.encode(notes.map((n) => n.toJson()).toList());
  }
}
