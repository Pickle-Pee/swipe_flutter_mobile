import 'package:flutter/material.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/pages/interest/interest.dart';

class UpdateInteresting extends StatefulWidget {
  final List<Interest> interest;
  final Function() updateVIEW;
  const UpdateInteresting({super.key,required this.interest,required this.updateVIEW});

  @override
  State<UpdateInteresting> createState() => _UpdateInterestingState();
}

class _UpdateInterestingState extends State<UpdateInteresting> {
  @override
  Widget build(BuildContext context) {
    return InterestPage(initialList:widget.interest,inProfile: true,updateVIEW:widget.updateVIEW );
  }
}