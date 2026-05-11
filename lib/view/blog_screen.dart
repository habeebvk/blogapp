import 'dart:io';

import 'package:blogapp/controllers/controller.dart';
import 'package:blogapp/view/blog_detail.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:image_picker/image_picker.dart';

class BlogScreen extends StatelessWidget {
  BlogScreen({super.key});

  final BlogController controller =
      Get.put(BlogController());

  // ---------------- ADD / EDIT DIALOG ----------------

  void showBlogDialog({
    int? index,
  }) {
    final titleController = TextEditingController(
      text: index != null
          ? controller.blogs[index].title
          : "",
    );

    final descController = TextEditingController(
      text: index != null
          ? controller.blogs[index].description
          : "",
    );

    Rx<File?> selectedImage = Rx<File?>(
      index != null
          ? controller.blogs[index].image
          : null,
    );

    Get.dialog(
      AlertDialog(
        title: Text(
          index == null ? "Add Blog" : "Edit Blog",
        ),

        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              // IMAGE PICKER

              Obx(
                () => GestureDetector(
                  onTap: () async {
                    final pickedImage =
                        await controller.picker.pickImage(
                      source: ImageSource.gallery,
                    );

                    if (pickedImage != null) {
                      selectedImage.value =
                          File(pickedImage.path);
                    }
                  },

                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.grey,
                      ),
                      borderRadius:
                          BorderRadius.circular(12),
                    ),

                    child: selectedImage.value != null
                        ? ClipRRect(
                            borderRadius:
                                BorderRadius.circular(
                              12,
                            ),
                            child: Image.file(
                              selectedImage.value!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image, size: 40),
                              SizedBox(height: 10),
                              Text("Pick Image"),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // TITLE

              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  hintText: "Title",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              // DESCRIPTION

              TextField(
                controller: descController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: "Description",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),

        actions: [

          TextButton(
            onPressed: () {
              Get.back();
            },
            child: const Text("Cancel"),
          ),

          ElevatedButton(
            onPressed: () {

              if (titleController.text.isEmpty ||
                  descController.text.isEmpty) {
                Get.snackbar(
                  "Error",
                  "Please fill all fields",
                );
                return;
              }

              if (index == null) {

                // ADD

                controller.addBlog(
                  title: titleController.text,
                  description:
                      descController.text,
                  image: selectedImage.value,
                );

              } else {

                // EDIT

                controller.editBlog(
                  index: index,
                  title: titleController.text,
                  description:
                      descController.text,
                  image: selectedImage.value,
                );
              }

              Get.back();
            },

            child: Text(
              index == null ? "Add" : "Update",
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: const Text("Blog Notes"),
        centerTitle: true,
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showBlogDialog();
        },
        child: const Icon(Icons.add),
      ),

      body: Obx(() {

        if (controller.blogs.isEmpty) {
          return const Center(
            child: Text(
              "No Blogs Added",
              style: TextStyle(fontSize: 18),
            ),
          );
        }

        return ListView.builder(
          itemCount: controller.blogs.length,

          itemBuilder: (context, index) {

            final blog = controller.blogs[index];

            return Card(
              margin: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),

              child: ListTile(

                // ONLY TITLE IN LIST

                title: Text(
                  blog.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                onTap: () {

                  // OPEN DETAIL PAGE

                  Get.to(
                    () => BlogDetailScreen(
                      blog: blog,
                    ),
                  );
                },

                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    // EDIT

                    IconButton(
                      onPressed: () {
                        showBlogDialog(
                          index: index,
                        );
                      },

                      icon: const Icon(
                        Icons.edit,
                        color: Colors.blue,
                      ),
                    ),

                    // DELETE

                    IconButton(
                      onPressed: () {
                        controller.deleteBlog(index);
                      },

                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
