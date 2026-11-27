import 'package:flutter/material.dart';
import '../core/utils/localization.dart';
import '../core/constants/app_colors.dart';
class CustomButton extends StatelessWidget { final String text; final VoidCallback? onPressed; final bool outlined, busy; const CustomButton({super.key,required this.text,required this.onPressed,this.outlined=false,this.busy=false});
 @override Widget build(BuildContext context)=>SizedBox(width:double.infinity,height:54,child:OutlinedButton(onPressed:busy?null:onPressed,style:OutlinedButton.styleFrom(backgroundColor:outlined?Colors.white:AppColors.red,foregroundColor:outlined?AppColors.navy:Colors.white,side:BorderSide(color:outlined?AppColors.border:AppColors.red),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(15))),child:busy?const SizedBox(height:22,width:22,child:CircularProgressIndicator(strokeWidth:2)):Text(context.tr(text),style:const TextStyle(fontSize:17,fontWeight:FontWeight.w600)))); }
