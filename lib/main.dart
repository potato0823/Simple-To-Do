import 'package:flutter/material.dart';

class ToDoHome extends StatefulWidget{
  const ToDoHome({super.key});

  @override
  State<ToDoHome> createState() => ToDoHomeState();
}

class ToDoHomeState extends State<ToDoHome> {
  final List<String> tasks = []; //タスクのリストを作成

  void addTask(String task) {
    setState(() {
      tasks.add(task); //タスクをリストに追加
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
                return ListTile(
                  title: Text(tasks[index]), //リストのアイテムを表示
                  trailing:  Icon(Icons.delete_forever, color: Colors.red), //削除アイコンを表示
                  onTap: () {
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
                    });
                  },
                );
              },

            ),
          ),
        ],
      ),
    );
  }
}


class ToDoInput extends StatefulWidget {
  final Function(String) onAdd;
  const ToDoInput({super.key,required this.onAdd});
  @override 
  State<ToDoInput> createState() => ToDoInputState();
}

class ToDoInputState extends State<ToDoInput> {
  final controller = TextEditingController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }


void submit(){ //submit関数を作成
  if(controller.text.isNotEmpty){ //入力が空でない場合
  widget.onAdd(controller.text); //入力されたテキストをonAddに渡す
  controller.clear(); //入力フォームをクリア
  }
  else{
    return; //入力が空の場合は何もしない
  }
}

@override //親クラス（State クラス）の build メソッドを 上書きして実装する という宣言
Widget build(BuildContext context) { //画面に表示するUI(入力欄と追加ボタン)を作る
    return  Row(
      children: [
        Expanded( //残りの横幅いっぱいに広がるようにする
          child: Padding(padding:   const EdgeInsets.all(50.0), //入力欄の周りにパディングを追加
            child:TextField(
              controller: controller,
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
        Container(
          padding: const EdgeInsets.fromLTRB(0,0,70,0), //ボタンの周りにパディングを追加(そのためにcontainerに入れた)
          child: IconButton(
            icon: const Icon(Icons.add),
            onPressed: submit, //ボタンが押されたときにsubmit関数を呼び出す
          ),
        ),
      ],
    );
  }
}




void main(){
  final a = MaterialApp(
    home: ToDoHome()
  );
 
runApp(a);
}