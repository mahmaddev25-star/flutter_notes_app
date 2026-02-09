import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper{

  /// Private Constructor

  DBHelper._();

  /// Singleton OR Single Instance

  static final DBHelper getInstance = DBHelper._();


  static final TABLE_NOTE = "note";
  static final COLUMN_NOTE_SNO = "sr_no";
  static final COLUMN_NOTE_TITLE = "title";
  static final COLUMN_NOTE_DESC = "desc";

  /// Database Instance

  Database? myDB;

  /// Open Path(if -> exist then open else create)

  Future<Database> getDB() async{
    myDB ??= await openDB();
    return myDB!;
  }

  Future<Database> openDB() async{
    Directory appDir = await getApplicationDocumentsDirectory();
    String dbPath = join(appDir.path, "NoteDB.db");
    return await openDatabase(dbPath, onCreate: (db , version){

      /// Create tables here

      db.execute("create table $TABLE_NOTE($COLUMN_NOTE_SNO integer primary key autoincrement , $COLUMN_NOTE_TITLE text , $COLUMN_NOTE_DESC text)"
      );
    },version: 1
    );
  }

  /// Insertion of data

  Future<bool> addNote({required String myTitle , required String myDesc}) async{
    var db = await getDB();
    int rowsEffected = await db.insert(TABLE_NOTE, {
      COLUMN_NOTE_TITLE: myTitle ,
      COLUMN_NOTE_DESC: myDesc
    });
    return rowsEffected > 0 ;
    }

  /// Reading of data

  Future<List<Map<String, dynamic>>> getAllNotes() async{
    var db = await getDB();
    List<Map<String, dynamic>> mData = await db.query(TABLE_NOTE);
    return mData;
  }

  Future<bool> updateNote({required String myTitle, required String myDesc, required int sno}) async{
    var db = await getDB();
    int rowsEffected = await db.update(TABLE_NOTE, {
      COLUMN_NOTE_TITLE: myTitle,
      COLUMN_NOTE_DESC: myDesc
    }, where: "$COLUMN_NOTE_SNO = ?" , whereArgs: [sno]);
    return rowsEffected > 0;
  }

  Future<bool> deleteNote({required int sno}) async{
    var db = await getDB();
    int rowsEffected = await db.delete(TABLE_NOTE, where: "$COLUMN_NOTE_SNO = ?", whereArgs: ['$sno']);
    return rowsEffected > 0;
  }
}