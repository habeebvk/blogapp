import 'dart:io';

class BlogModel {
  String title;
  String description;
  File? image;

  BlogModel({
    required this.title,
    required this.description,
    this.image,
  });
}