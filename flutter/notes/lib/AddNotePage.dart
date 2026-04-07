import 'package:flutter/material.dart';
import 'package:notes/main.dart';

class Addnotepage extends StatelessWidget{
     final title = TextEditingController()  ;
    final content = TextEditingController()  ;
    

    @override

    Widget build(BuildContext context){
        return Scaffold(
            appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.blue[800],  
        title: TextField(
            controller: title,
            decoration: InputDecoration(
              hintText: "Enter note title here",
             ),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
             ),
        ),
        ),
        body: Padding(
            padding: EdgeInsets.all(16),
            child: TextField(
                style: TextStyle(
                    fontSize: 25,
                    color: Colors.black
                ),
                controller: content,
                maxLines: null,
                decoration: InputDecoration(
                    hintText: "Enter note content here",
                    ),
            ),
            ),
            floatingActionButton: FloatingActionButton(
                elevation: 1.5,
                hoverColor: Colors.purple,
                hoverElevation: 300,
                
                splashColor: Colors.yellow,
                backgroundColor: Colors.black,
                child: Icon(Icons.save,
                color: Colors.white,
                size: 45),

                onPressed: (){
                    final note = Note(
                        id: DateTime.now().toString(),
                        title: title.text,
                        content: content.text
                    );
                    Navigator.pop(context, note);
                },
                    
                        
                    
                    
                    
                
            )

            

        );


   

}
}