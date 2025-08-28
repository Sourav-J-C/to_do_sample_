import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import 'package:to_do_sample_/controller/todo_scrn_controller.dart';
import 'package:to_do_sample_/view/add_todo_scrn/add_todo_scrn.dart';
import 'package:to_do_sample_/view/todo_details_scrn/todo_details_scrn.dart';

class TodoScrn extends StatefulWidget {
  const TodoScrn({super.key});

  @override
  State<TodoScrn> createState() => _TodoScrnState();
}

class _TodoScrnState extends State<TodoScrn> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) async {
        await TodoScrnController.getAllTasks();
        setState(() {});
      },
    );

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.black,
          elevation: 10,
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AddTodoScrn(),
              ),
            );

            log("added a note");
            setState(() {});
          },
          foregroundColor: Colors.white,
          child: const Icon(
            Icons.add,
            size: 45,
          ),
        ),
        endDrawer: const Drawer(),
        appBar: AppBar(
          leading: const Center(
            child: CircleAvatar(),
          ),
          title: const Text(
            "sourav",
            style: TextStyle(
              color: Color.fromARGB(255, 83, 13, 8),
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          backgroundColor: Colors.grey,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(
                  left: 20.0, top: 20.0), // Added padding for better spacing
              child: Text(
                "Today Tasks",
                style: TextStyle(
                  color: Color.fromARGB(255, 8, 46, 77),
                  fontWeight: FontWeight.bold,
                  fontSize: 30,
                ),
              ),
            ),
            Expanded(
              child: MasonryGridView.builder(
                itemCount: TodoScrnController.taskList.length,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                gridDelegate:
                    const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2),
                itemBuilder: (context, index) => InkWell(
                  onTap: () {
                    // Navigate to TodoDetailsScrn with dynamic data
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TodoDetailsScrn(
                          title: TodoScrnController.taskList[index]["title"],
                          description: TodoScrnController.taskList[index]
                              ["des"],
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: TodoScrnController.taskList[index]
                                      ["isChecked"] ??
                                  false,
                              onChanged: (bool? value) {
                                setState(() {
                                  TodoScrnController.taskList[index]
                                      ["isChecked"] = value ?? false;
                                });
                              },
                            ),
                            Expanded(
                              child: Text(
                                TodoScrnController.taskList[index]["title"],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () async {
                                // Navigate to AddTodoScrn for editing
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AddTodoScrn(
                                      isEdit: true,
                                      taskId: TodoScrnController.taskList[index]
                                          ["id"],
                                      taskTitle: TodoScrnController
                                          .taskList[index]["title"],
                                      date: TodoScrnController.taskList[index]
                                          ["date"],
                                      details: TodoScrnController
                                          .taskList[index]["des"],
                                      category: TodoScrnController
                                          .taskList[index]["category"],
                                    ),
                                  ),
                                );

                                log("updated a note");
                                setState(() {});
                              },
                              icon: const Icon(Icons.edit),
                            ),
                          ],
                        ),
                        Text(
                          TodoScrnController.taskList[index]["des"],
                          textAlign: TextAlign.justify,
                          maxLines: index + 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 12,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              onPressed: () async {
                                // Delete task
                                var taskId =
                                    TodoScrnController.taskList[index]["id"];
                                await TodoScrnController.deleteTask(taskId);
                                setState(() {}); // Refresh UI
                              },
                              icon: const Icon(Icons.delete),
                            ),
                            const Spacer(),
                            const Icon(Icons.date_range),
                            Text(
                              TodoScrnController.taskList[index]["date"],
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
