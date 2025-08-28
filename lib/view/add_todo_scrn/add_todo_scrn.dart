import 'package:flutter/material.dart';
import 'package:to_do_sample_/controller/todo_scrn_controller.dart';

class AddTodoScrn extends StatefulWidget {
  const AddTodoScrn({
    super.key,
    this.isEdit = false,
    this.taskTitle,
    this.details,
    this.date,
    this.category,
    this.taskId,
  });

  final bool isEdit;
  final String? taskTitle;
  final String? details;
  final String? date;
  final String? category;
  final int? taskId;

  @override
  State<AddTodoScrn> createState() => _AddTodoScrnState();
}

class _AddTodoScrnState extends State<AddTodoScrn> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController titleController = TextEditingController();
  TextEditingController detailsController = TextEditingController();
  TextEditingController dateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      titleController.text = widget.taskTitle ?? "";
      detailsController.text = widget.details ?? "";
      dateController.text = widget.date ?? "";
      TodoScrnController.onCategorySelection(widget.category);
    } else {
      TodoScrnController.onCategorySelection(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? "Update Task" : "Add Task"),
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Title"),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Title is required.";
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: detailsController,
                maxLines: 5,
                decoration: const InputDecoration(labelText: "Details"),
              ),
              TextFormField(
                controller: dateController,
                readOnly: true,
                onTap: () async {
                  dateController.text =
                      await TodoScrnController.onDateSelection(context);
                },
                decoration: const InputDecoration(labelText: "Date"),
              ),
              DropdownButtonFormField(
                value: TodoScrnController.selectedCategory,
                decoration: const InputDecoration(labelText: "Category"),
                items: TodoScrnController.categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: TodoScrnController.onCategorySelection,
              ),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    if (widget.isEdit) {
                      await TodoScrnController.updateTask(
                        title: titleController.text,
                        details: detailsController.text,
                        date: dateController.text,
                        taskId: widget.taskId!,
                      );
                    } else {
                      await TodoScrnController.addTask(
                        title: titleController.text,
                        details: detailsController.text,
                        date: dateController.text,
                      );
                    }
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  }
                },
                child: Text(
                  widget.isEdit ? "Update" : "Save",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
