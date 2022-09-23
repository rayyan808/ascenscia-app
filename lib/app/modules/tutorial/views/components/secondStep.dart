import 'package:flutter/material.dart';

class secondStep extends StatefulWidget{
@override
State<StatefulWidget> createState() {
  return new secondStepState();
}
}

class secondStepState extends State<secondStep>{
@override
Widget build(BuildContext context) {
  return
    Container(
      child: Text('this is the second step'),
    );
}
}