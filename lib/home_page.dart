import 'package:flutter/material.dart';
import 'package:notes_app/data/local/db_helper.dart';

class HomePage extends StatefulWidget{
  const HomePage({super.key});

  @override
  State<HomePage> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomePage>{

  TextEditingController titleController = TextEditingController();
  TextEditingController descController = TextEditingController();

  List<Map<String, dynamic>> allNotes = [];
  DBHelper? dbRef;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    dbRef = DBHelper.getInstance;
    getNotes();
  }

  void getNotes() async {
    allNotes = await dbRef!.getAllNotes();
    setState((){

    });
  }



  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: Text("Notes"),
        centerTitle: true,
      ),

      /// All notes viewed here
      body: allNotes.isNotEmpty ? ListView.builder(itemBuilder: (context , index){
        return ListTile(
          leading: Text('${index+1}'),
          title: Text(allNotes[index][DBHelper.COLUMN_NOTE_TITLE]),
          subtitle: Text(allNotes[index][DBHelper.COLUMN_NOTE_DESC]),
          trailing: SizedBox(
            width: 100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // Edit

                InkWell(
                  onTap: (){
                    titleController.text = allNotes[index][DBHelper.COLUMN_NOTE_TITLE];
                    descController.text = allNotes[index][DBHelper.COLUMN_NOTE_DESC];
                    showModalBottomSheet(context: context ,
                        isScrollControlled: true,
                        builder: (context){
                      return getBottomSheetWidget(isUpdate: true , sno : allNotes[index][DBHelper.COLUMN_NOTE_SNO] );
                    });
                  },
                    child: Icon(Icons.edit, size: 30,color: Colors.green[300],)
                ),

                SizedBox(
                  width: 15,
                ),

                // Delete
                InkWell(
                    onTap: () async {
                      bool check = await dbRef!.deleteNote(
                        sno: allNotes[index][DBHelper.COLUMN_NOTE_SNO],
                      );
                      if (check) {
                        getNotes();
                      }
                    },
                    child: Icon(Icons.delete , size: 30, color: Colors.red[300])
                ),

              ]
            ),
          )
        );
      },
          itemCount: allNotes.length
      ) : Center(
          child: Text("No Notes Yet!!")),

      floatingActionButton: FloatingActionButton(onPressed: () async{
        /// Note to be added from here
        titleController.clear();
        descController.clear();
        showModalBottomSheet(context: context,
            isScrollControlled: true,
            builder: (context){
          return getBottomSheetWidget();
        });
      },
      child: Icon(Icons.add)
      ),
    );
  }

  // getBottomSheetWidget

  Widget getBottomSheetWidget ({bool isUpdate = false, int sno = 0}){
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SizedBox(
          width: double.infinity,
          child: Column(
              children:[
                Text(isUpdate ? 'Update Note' : 'Add Note',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600
                    )
                ),

                SizedBox(
                  height: 11,
                ),

                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hint: Text("Enter Title Here..."),
                    labelText: "Title",
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11)
                    ),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11)
                    ),
                  ),
                ),

                SizedBox(
                    height: 11
                ),

                TextField(
                  controller: descController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hint: Text("Enter Description Here..."),
                    labelText: "Description",
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11)
                    ),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11)
                    ),
                  ),
                ),

                SizedBox(
                    height: 11
                ),

                Row(
                    children:[

                      Expanded(
                        child: TextButton(
                            style: TextButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11)
                                ),
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white
                            ),
                            onPressed: (){
                              Navigator.pop(context);
                            }, child: Text("Cancel")),
                      ),

                      SizedBox(
                          width: 10
                      ),

                      Expanded(
                        child: TextButton(
                            style: TextButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(11)
                                ),
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white
                            ),
                            onPressed: () async{
                              var title = titleController.text.trim();
                              var desc = descController.text.trim();
                              if(title.isNotEmpty && desc.isNotEmpty){
                                if (isUpdate) {
                                  // UPDATE NOTE
                                  bool check = await dbRef!.updateNote(
                                    myTitle: title,
                                    myDesc: desc,
                                    sno: sno,
                                  );

                                  if (check) {
                                    getNotes();
                                    Navigator.pop(context);
                                  }

                                } else {
                                  // ADD NOTE
                                  bool check = await dbRef!.addNote(
                                    myTitle: title,
                                    myDesc: desc,
                                  );

                                  if (check) {
                                    getNotes();

                                    // Clear only when adding
                                    titleController.clear();
                                    descController.clear();

                                    // Close bottom sheet only when adding
                                    Navigator.pop(context);
                                  }
                                }

                              }else{
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Title and Description cannot be empty")));
                              }
                            },child: Text( isUpdate ? 'Update Note' : 'Add Note' )
                        ),
                      ),
                    ]
                )

              ]
          )
      ),
    );
  }
}

