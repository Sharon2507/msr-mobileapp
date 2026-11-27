import 'package:flutter/material.dart';
import '../core/utils/localization.dart';
class CustomDropdown extends StatelessWidget { final String hint; final List<String> items; final String? value; final ValueChanged<String?> onChanged; const CustomDropdown({super.key,required this.hint,required this.items,required this.value,required this.onChanged});
 @override Widget build(BuildContext context)=>DropdownButtonFormField<String>(value:value,decoration:InputDecoration(hintText:context.tr(hint)),items:items.map((e)=>DropdownMenuItem(value:e,child:Text(context.tr(e)))).toList(),onChanged:onChanged,validator:(v)=>v==null?context.tr('$hint is required'):null); }
