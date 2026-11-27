import 'package:flutter/material.dart';
import '../core/utils/localization.dart';
import '../core/constants/app_colors.dart';
class CategoryChip extends StatelessWidget { final String label; final bool selected; final VoidCallback onTap; const CategoryChip({super.key,required this.label,required this.selected,required this.onTap}); @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.only(right:8),child:ChoiceChip(label:Text(context.tr(label)),selected:selected,onSelected:(_)=>onTap(),selectedColor:AppColors.navy,labelStyle:TextStyle(color:selected?Colors.white:AppColors.text),backgroundColor:const Color(0xFFF0F3F7),side:BorderSide.none)); }
