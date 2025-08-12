import 'package:flutter/material.dart';
import 'Task.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> saveTasks(List<Task> tasks) async { //タスクのリストを保存する関数
  final prefs = await SharedPreferences.getInstance();
  final List<String> jsonList =
      tasks.map((task) => jsonEncode(task.toJson())).toList();
  await prefs.setStringList('tasks', jsonList);
}

Future<List<Task>> loadTasks() async {//タスクのリストを読み込む関数
  final prefs = await SharedPreferences.getInstance();
  final List<String>? jsonList = prefs.getStringList('tasks');

  if (jsonList == null) return [];

  return jsonList
      .map((jsonStr) => Task.fromJson(jsonDecode(jsonStr)))
      .toList();
}

class ToDoHome extends StatefulWidget{ 
  const ToDoHome({super.key});
  @override
  State<ToDoHome> createState() => ToDoHomeState(); 
}

class ToDoHomeState extends State<ToDoHome> {
  final List<Task> tasks = []; //タスクのリストを作成

  void addTask(Task task) {
    setState(() {
      tasks.add(task);//タスクをリストに追加
      saveTasks(tasks); //タスクを保存する関数を呼び出す
    });
  }

    void deleteTask(int index) {
    setState(() {
      tasks.removeAt(index); //タスクをリストから削除
      saveTasks(tasks); //タスクを保存する関数を呼び出す
    });
  }

  @override
  void initState() {
    super.initState();
    loadData(); //アプリ起動時にタスクを読み込む
  }

  Future<void> loadData() async {
    final loadedTasks = await loadTasks(); //保存されているタスクを読み込む
    setState(() {
      tasks.addAll(loadedTasks); //読み込んだタスクをリストに追加
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple To-Do',style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          ),
        ),
        backgroundColor: Colors.deepOrange,
      ),
      body: Column(
        children: [
          ToDoInput(onAdd: addTask), //入力フォームを表示
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length, //リストのアイテム数だけアイテムを作る
              itemBuilder: (context, index) {
                final task = tasks[index]; //リストのアイテムを取得
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), // カードの間隔
                  elevation: 3, // 影の強さ
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10), // 角丸
                  ),
                child: ListTile(
                  title: Text(task.title), //リストのアイテムを表示
                  subtitle:Text(task.description??''),
                  leading: task.dueDate != null 
                    ? Text('期限: ${task.dueDate!.year}/${task.dueDate!.month}/${task.dueDate!.day}') //期限が設定されていれば表示
                    : null, //期限がない場合はnull
                  trailing:  IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.red),//削除アイコンを表示
                    onPressed: () {
                      setState(() {
                      showDialog( 
                        context: context, 
                        builder: (context){ //ダイアログを表示して削除確認
                          return AlertDialog(
                            title: const Text('削除確認'),
                            content: const Text('このタスクを削除しますか？'),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop(); //ダイアログを閉じる
                                },
                                child: const Text('キャンセル'),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop(); //ダイアログを閉じる
                                  setState(() {
                                    tasks.removeAt(index); //タップされたアイテムをリストから削除
                                  });
                                },
                                child: const Text('削除'),
                              ),
                            ],
                          );
                        }
                      ); //ダイアログを表示
                    }
                      );
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditTaskPage(
                          task: task,
                          onSave: (editedTask) {
                            setState(() {
                              tasks[index] = editedTask; //編集されたタスクをリストに反映
                            });
                          },
                        ),
                      ),
                    ); //タップされたアイテムを編集する画面に遷移
                  },
                ),);
              },
            ),
          ),
        ],
      ),
    );
  }
}


class ToDoInput extends StatefulWidget {
  final Function(Task) onAdd;
  const ToDoInput({super.key,required this.onAdd,});
  @override 
  State<ToDoInput> createState() => ToDoInputState();
}

class ToDoInputState extends State<ToDoInput> {
  final titleController = TextEditingController();
  final detailController = TextEditingController();
  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }


void submit(){ //submit関数を作成
  if(titleController.text.isNotEmpty){ //入力が空でない場合
  widget.onAdd(Task(title: titleController.text, description: detailController.text, dueDate: selectedDate)); //入力されたテキストをタスクとして追加
  titleController.clear(); //入力フォームをクリア
  detailController.clear();
  setState(() {
    selectedDate = null; //選択された日付もクリア
  }); //状態を更新して画面を再描画
  }
  else{
    return; //入力が空の場合は何もしない
  }
}

DateTime? selectedDate; //期限として選ばれた日付を保存する変数 [?] は「nullを許容」
Future<void> pickDate(BuildContext context) async { //非同期処理で日付を選ぶ関数
  final DateTime? picked = await showDatePicker( //Flutter標準の 日付選択UI（カレンダー） を表示,「picked」に選択された日付が入る
    context: context,
    initialDate: DateTime.now(), //初期表示の日付は今日
    firstDate: DateTime(2000), //最初に選べる日付は2000年
    lastDate: DateTime(2100), //最後に選べる日付は2100年
  );
  if (picked != null) { //もし日付が選ばれたら
    setState(() { //状態を更新して画面を再描画
      selectedDate = picked; // //selectedDate にその日付を保存
    });
  }
}


@override //親クラス（State クラス）の build メソッドを 上書きして実装する という宣言
Widget build(BuildContext context) { //画面に表示するUI(入力欄と追加ボタン)を作る
  double screenWidth = MediaQuery.of(context).size.width;//画面幅取得
    return  Row(
      children: [
      Expanded(child: 
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox( 
            width: screenWidth * 0.5,
            child: Padding(padding:EdgeInsets.fromLTRB(30, 20, 10, 0), //入力欄の周りにパディングを追加
              child:TextField(
                controller: titleController,
                decoration: InputDecoration(
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.deepOrange),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.deepOrange, width: 2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  hintText: 'タスクを入力',
                ),
              ),
            )
          ),
          SizedBox(
            width: screenWidth *0.7,
            child: Padding(padding: EdgeInsets.fromLTRB(30, 20, 10, 20),
              child: TextField(
                controller: detailController,
                decoration: InputDecoration(
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.deepOrange),
                  borderRadius: BorderRadius.circular(4),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.deepOrange, width: 2),
                  borderRadius: BorderRadius.circular(4),
                ),
                hintText:'詳細を入力',
                ),
              ),
            ),
          ),
        ]),
      ),
        Container(
          margin: const EdgeInsets.fromLTRB(0,10,10,0), //ボタンの周りにマージンを追加
          child:
          ElevatedButton (
            onPressed: () => pickDate(context), //ボタンが押されたときにpickDate関数を呼び出す
            child: Text(selectedDate == null 
              ? '期限を選択'
              : '期限: ${selectedDate!.year}/${selectedDate!.month}/${selectedDate!.day}'), //選択された日付があれば表示、なければ「期限を選択」と表示
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(0,10,10,0), //ボタンの周りにパディングを追加(そのためにcontainerに入れた)
          child: IconButton(
            icon: const Icon(Icons.add),
            onPressed: submit, //ボタンが押されたときにsubmit関数を呼び出す
          ),
        ),
      ]
    );
  }
}

class EditTaskPage extends StatefulWidget {
  final Task task;
  final Function(Task) onSave; //タスクを保存するためのコールバック関数
  const EditTaskPage({super.key, required this.task, required this.onSave});
  @override
  State<EditTaskPage> createState() => EditTaskPageState();//状態を持つウィジェットにするためにStateクラスを作成
}

class EditTaskPageState extends State<EditTaskPage> {
  late TextEditingController titleController; //タイトル入力用のコントローラー
  DateTime? selectedDate; //期限として選ばれた日付を保存する変数

  Future<void> pickDate() async { //非同期処理(タスクタイトルから独立した処理)で日付を選ぶ関数
  //Flutter標準の 日付選択UI（カレンダー） を表示
  //「picked」に選択された日付が入る
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.task.title); //初期値としてタスクのタイトルを設定
    selectedDate = widget.task.dueDate; //初期値としてタスクの期限を設定
  }

  @override
  void dispose() {
    titleController.dispose(); //コントローラーを破棄
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('タスク編集'),
        backgroundColor: Colors.deepOrange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'タスクタイトル'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => pickDate(), //期限を選ぶボタン
              child: Text(selectedDate == null 
                ? '期限を選択'
                : '期限: ${selectedDate!.year}/${selectedDate!.month}/${selectedDate!.day}'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                widget.onSave(Task(title: titleController.text, dueDate: selectedDate));
                Navigator.of(context).pop(); //編集後に前の画面に戻る
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }
}

void main(){
  final a = MaterialApp(
    home: ToDoHome()
  );
 
runApp(a);
}