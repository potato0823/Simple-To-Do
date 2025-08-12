
class Task{
  String title; //タスクのタイトル
  String? description;//タスクの詳細
  DateTime? dueDate; //タスクの期限

  Task({required this.title,this.description ,this.dueDate}); //コンストラクタでタイトルと期限を受け取る

  Map<String,dynamic>toJson(){ //オブジェクト→Map(Jsonの元データ) Task → toJson() → jsonEncode() → SharedPreferences.setString()
    return{
      'title':title,
      'description':description,
      'dueDate':dueDate?.toIso8601String()//dueDate?.toIso8601String()はDateTimeを国際標準形式の文字列に変換、? は「もし null じゃなかったら変換する
    };
  }
  factory Task.fromJson(Map<String,dynamic>json){ //SharedPreferences.getString() → jsonDecode() → Task.fromJson()
    return Task(
      title:json['title'],
      description: json['description'],
      dueDate: json['dueDate']!=null?DateTime.parse(json['dueDate']) :null, //DateTime.parse()は文字列をDateTime型に戻す。json['dueDate'] != null ? ... : null は「期限が null の場合は null をセットする」ための条件式（三項演算子）。
      );
  }
}
