import 'package:flutter/material.dart'; 
import 'package:notes/AddNotePage.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget{

  @override
  Widget build(BuildContext context){

    return MaterialApp(

      home: Notes()
    );
  }
}

class Notes extends StatefulWidget{

  @override
  _NotesState createState() => _NotesState();
}

  class Note {
  final String id;
  final String title;
  final String content;
  Note({required this.id, required this.title, required this.content});
  }

class _NotesState extends State<Notes> {


  List<Note> notes = [];
   void addNote(String title, String content){
      final newNote = Note(
        id: DateTime.now().toString(),
        title: title,
        content: content,
      );
      setState(() {
        notes.add(newNote);
      });
    }


  @override
  Widget build(BuildContext context){

   
    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.blue[800],
        title: 
        Text("Notes",
         style:TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
         )
         )
         ),

         
         body: ListView.builder(
          itemCount: notes.length,
          itemBuilder: (context , index){
            final note = notes[index];
            return ListTile(
              title: Text(note.title),
              subtitle: Text(note.content),
            );
          }
          ),   

          floatingActionButton: FloatingActionButton(
            child: Icon(Icons.add,
            color: Colors.white,
            size: 32),
            
            backgroundColor: Colors.purple,
            
            splashColor: Colors.blue[800],
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(18)
            ),
            onPressed:() async {
              final result = await Navigator.push(context, 
              MaterialPageRoute ( builder: (context) => Addnotepage()
              
              )
              
              );
              if (result != null){
                setState(() {
                  notes.add(Note(
                    id: DateTime.now().toString(),
                    title: result.title,
                    content: result.content
                  ));
                });
              }
            }
          
          
               
   ),

    );

  }
  }