import 'package:flutter/material.dart';

class Task{
  String title; //タスクのタイトル
  DateTime? dueDate; //タスクの期限

  Task({required this.title, this.dueDate}); //コンストラクタでタイトルと期限を受け取る
}
