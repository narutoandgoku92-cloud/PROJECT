import 'package:flutter/material.dart';


void main(){
  runApp(MyApp());
}

class MyApp extends StatelessWidget{

  @override
  Widget build(BuildContext context){

    return MaterialApp(
      home: LoginPage(),
    );
  }
}
class LoginPage extends StatefulWidget{
  final user = TextEditingController();
  final pass = TextEditingController();
  Map<String, String> credentials = {
    "admin": "pass1",
    "admin2": "pass2",
  };

  @override
  _LoginPage createState() => _LoginPage();
}

class _LoginPage extends State<LoginPage>{
  @override
    Widget build(BuildContext context){
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
        title: Text("Login Page",
         style: TextStyle(
          color: Colors.white,
          fontSize: 35,
          fontWeight: FontWeight.bold
         )),
      ),
      body: Center(
        
        child: Container(
          padding: EdgeInsets.only(top: 200, left: 50, right: 50  ),
          decoration: BoxDecoration(
            image: DecorationImage(
              opacity: 14,
              image: AssetImage("assets/gold.jpg"),
              fit: BoxFit.cover,
            ),
          ),
          child:  Column(
          children: [
            
            TextField(
              
              controller: widget.user,
              decoration: InputDecoration(
                hintText: "Username"
              ),
            ),
            TextField(
              controller: widget.pass,
              decoration: InputDecoration(
                hintText: "Password"
              ),
            ),
            ElevatedButton(
              onPressed: (){

                String username = widget.user.text;
                String password = widget.pass.text;

                print("Username: $username");
                print("Password: $password");
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Counter()),
                );
              }, 
              child: Text("Login")
              )
          ],
        ),
      ),
      )

    );
  }
}

class Counter extends StatefulWidget{

  @override
  _Counter createState() => _Counter();
}

class _Counter extends State<Counter>{
  int count = 0;  
  void increment(){
    setState(() {
      count++;
    });
  }

  void decrement(){
    setState(() {
      if(count > 0){
        count--;
      }else{
        count = 0;
      }
      
    });
  }

  void reset(){
    setState(() {
      count = 0;
    });
  }

  @override
  Widget build(BuildContext context){
  return Scaffold(
    backgroundColor: Colors.transparent,
    extendBodyBehindAppBar: true,
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      
      title: Text("Counter App", style: TextStyle(color: Colors.white)),
    ),
    body:Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/home.jpg"),
          fit: BoxFit.cover,
        ),
      ),
      child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("Counter",style: TextStyle(
            color: Colors.white,
            fontSize: 45,
            fontWeight: FontWeight.bold
          ),
          ),
          Text("$count", style: TextStyle(
            color: Colors.white,
            fontSize: 60,
            fontWeight: FontWeight.bold
          ),
          ),
        Row(
          spacing: 20,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.purple,
                maximumSize: Size(200, 100),
                minimumSize: Size(125, 50)
              ),
              onPressed: increment,
               child: Text("Increment",style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold
               ),
               ),
               ),

               ElevatedButton(
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.purple,
                  maximumSize: Size(200, 100),
                  minimumSize: Size(125, 50)
                ),
                onPressed: decrement, 
                child: Text("Decrement",style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold
                ),
                ),
                ),
                ElevatedButton(
                  
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.purple,
                    maximumSize: Size(200, 100),
                    minimumSize: Size(125, 50)
                  ),
                  onPressed: reset,
                   child: Text("Reset",style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold))
                )  
          ],
        )

        ],
      ),
    ),
    )
    
  );


  }

}