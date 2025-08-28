import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class TodoScrnController {
  static late Database database;
  static List<Map> taskList = []; // Stores tasks from the database
  static String? selectedCategory; // Selected category
  static const List<String> categories = [
    "Meeting",
    "Site Visit",
    "Pending",
    "Banking",
  ];

  // Initialize Database
  static Future<void> initDb() async {
    try {
      if (kIsWeb) {
        databaseFactory = databaseFactoryFfiWeb;
      }

      database = await openDatabase("task.db", version: 1,
          onCreate: (Database db, int version) async {
        await db.execute(
          'CREATE TABLE Task (id INTEGER PRIMARY KEY, title TEXT, des TEXT, date TEXT, category TEXT)',
        );
      });
      log("Database initialized successfully.");
    } catch (e) {
      log("Error initializing database: $e");
    }
  }

  // Fetch all notes
  static Future<void> getAllTasks() async {
    try {
      taskList = await database.rawQuery('SELECT * FROM Task');
      log("Fetched tasks: ${taskList.toString()}");
    } catch (e) {
      log("Error fetching tasks: $e");
    }
  }

  static Future<void> addTask({
    required String title,
    required String details,
    required String date,
  }) async {
    try {
      await database.rawInsert(
        'INSERT INTO Note(title, des, date, category) VALUES(?, ?, ?, ?)',
        [title, details, date, selectedCategory],
      );
      await getAllTasks(); // Refresh task list
    } catch (e) {
      log("Error adding task: $e");
    }
  }

  static Future<void> updateTask({
    required String title,
    required String details,
    required String date,
    required int taskId,
  }) async {
    try {
      await database.rawUpdate(
        'UPDATE Note SET title = ?, des = ?, date = ?, category = ? WHERE id = ?',
        [title, details, date, selectedCategory, taskId],
      );
      await getAllTasks(); // Refresh task list
    } catch (e) {
      log("Error updating task: $e");
    }
  }

  static Future<void> deleteTask(int taskId) async {
    try {
      await database.rawDelete('DELETE FROM Note WHERE id = ?', [taskId]);
      await getAllTasks(); // Refresh task list
    } catch (e) {
      log("Error deleting task: $e");
    }
  }

  // Handle date selection
  static Future<String> onDateSelection(BuildContext context) async {
    try {
      var selectedDate = await showDatePicker(
        context: context,
        firstDate: DateTime.now(),
        lastDate: DateTime(2030),
      );
      if (selectedDate != null) {
        String formattedDate = DateFormat("dd/MM/yyyy").format(selectedDate);
        return formattedDate;
      }
      return ""; // Return empty if no date is selected
    } catch (e) {
      log("Error selecting date: $e");
      return "";
    }
  }

  static void onCategorySelection(String? value) {
    selectedCategory = value;
  }
}
