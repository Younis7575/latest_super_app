import 'package:flutter/material.dart';

class CienmaSeat extends StatefulWidget {
  bool isReserved;
  bool isSelected;
  String number;

  CienmaSeat(
      {this.isSelected = false, this.isReserved = false, required this.number});

  @override
  _CienmaSeatState createState() => _CienmaSeatState();
}

class _CienmaSeatState extends State<CienmaSeat> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        onTap: () {
          setState(() {
            !widget.isReserved ? widget.isSelected = !widget.isSelected : null;
          });
        },
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
          width: MediaQuery.of(context).size.width / 15,
          height: MediaQuery.of(context).size.width / 15,
          decoration: BoxDecoration(
            color: widget.isSelected
                ? Colors.redAccent
                : widget.isReserved
                    ? Colors.black
                    : null,
            border: !widget.isSelected && !widget.isReserved
                ? Border.all(color: Colors.black, width: 1.0)
                : null,
          ),
          child: Text(
            widget.number,
            style: TextStyle(
                fontSize: 12,
                color: widget.isSelected ? Colors.white : Colors.black),
            textAlign: TextAlign.center,
          ),
        ));
  }
}
