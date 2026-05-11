import 'dart:io';

import 'package:blogapp/model/models.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:image_picker/image_picker.dart';

class BlogController extends GetxController {
  RxList<BlogModel> blogs = <BlogModel>[].obs;

  final ImagePicker picker = ImagePicker();

  // Add Blog
  void addBlog({
    required String title,
    required String description,
    File? image,
  }) {
    blogs.add(
      BlogModel(
        title: title,
        description: description,
        image: image,
      ),
    );
  }

  // Edit Blog
  void editBlog({
    required int index,
    required String title,
    required String description,
    File? image,
  }) {
    blogs[index].title = title;
    blogs[index].description = description;
    blogs[index].image = image;

    blogs.refresh();
  }

  // Delete Blog
  void deleteBlog(int index) {
    blogs.removeAt(index);
  }
}
