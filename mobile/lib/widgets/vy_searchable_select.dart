import 'package:flutter/material.dart';
const _green=Color(0xFF244B35), _lime=Color(0xFFB6DF62), _line=Color(0xFFE5EBE3);
class VySelectOption<T>{const VySelectOption(this.value,this.label,{this.subtitle,this.icon});final T? value;final String label;final String? subtitle;final IconData? icon;}
class VySearchableSelect<T> extends StatelessWidget{
 const VySearchableSelect({required this.label,required this.value,required this.options,required this.onChanged,this.enabled=true,this.title,this.searchHint,this.icon,super.key});
 final String label;final T? value;final List<VySelectOption<T>> options;final ValueChanged<T?> onChanged;final bool enabled;final String? title,searchHint;final IconData? icon;
 static String normalize(String s)=>s.replaceAll('ي','ی').replaceAll('ك','ک').replaceAll(RegExp(r'[\u064B-\u065F\u0670]'),'').replaceAll(RegExp(r'\s+'),' ').trim().toLowerCase();
 @override Widget build(BuildContext context){
  final current=options.where((o)=>o.value==value).firstOrNull;
  return Material(color:enabled?Colors.white:const Color(0xFFF3F5F1),borderRadius:BorderRadius.circular(16),child:InkWell(borderRadius:BorderRadius.circular(16),onTap:!enabled?null:()async{
   final chosen=await showModalBottomSheet<VySelectOption<T>>(context:context,isScrollControlled:true,useSafeArea:true,backgroundColor:Colors.transparent,builder:(_)=>_VyPickerSheet<T>(title:title??label,hint:searchHint??('جست‌وجو در '+label+'...'),options:options,selected:value));
   if(chosen!=null)onChanged(chosen.value);
  },child:Container(constraints:const BoxConstraints(minHeight:60),padding:const EdgeInsets.symmetric(horizontal:13,vertical:9),decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),border:Border.all(color:current!=null&&enabled?_green.withValues(alpha:.4):_line)),child:Row(children:[
   Container(width:38,height:38,decoration:BoxDecoration(color:_lime.withValues(alpha:.22),borderRadius:BorderRadius.circular(12)),child:Icon(icon??Icons.expand_more_rounded,color:enabled?_green:Colors.black38)),const SizedBox(width:11),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[Text(label,style:const TextStyle(fontSize:10,color:Colors.black54,fontWeight:FontWeight.w600)),const SizedBox(height:3),Text(current?.label??('انتخاب '+label),maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:13,fontWeight:FontWeight.w800,color:enabled?(current==null?Colors.black45:_green):Colors.black38))])),
   const Icon(Icons.keyboard_arrow_down_rounded,color:_green),
  ]))));
 }
}
class _VyPickerSheet<T> extends StatefulWidget{
 const _VyPickerSheet({required this.title,required this.hint,required this.options,required this.selected});
 final String title,hint;final List<VySelectOption<T>> options;final T? selected;
 @override State<_VyPickerSheet<T>> createState()=>_VyPickerSheetState<T>();
}
class _VyPickerSheetState<T> extends State<_VyPickerSheet<T>>{
 final controller=TextEditingController();String query='';
 @override void dispose(){controller.dispose();super.dispose();}
 @override Widget build(BuildContext context){
  final q=VySearchableSelect.normalize(query);
  final items=widget.options.where((o)=>q.isEmpty||VySearchableSelect.normalize(o.label).contains(q)||VySearchableSelect.normalize(o.subtitle??'').contains(q)).toList();
  return DraggableScrollableSheet(initialChildSize:.78,minChildSize:.48,maxChildSize:.94,expand:false,builder:(context,scroll)=>Container(decoration:const BoxDecoration(color:Color(0xFFF9FBF7),borderRadius:BorderRadius.vertical(top:Radius.circular(27))),child:Column(children:[
   const SizedBox(height:10),Container(width:42,height:4,decoration:BoxDecoration(color:Colors.black12,borderRadius:BorderRadius.circular(8))),
   Padding(padding:const EdgeInsets.fromLTRB(18,17,18,12),child:Row(children:[Container(width:42,height:42,decoration:BoxDecoration(color:_lime.withValues(alpha:.25),borderRadius:BorderRadius.circular(13)),child:const Icon(Icons.manage_search_rounded,color:_green)),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(widget.title,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:_green)),Text(widget.options.length.toString()+' گزینه برای انتخاب',style:const TextStyle(fontSize:11,color:Colors.black54))])),IconButton(onPressed:()=>Navigator.pop(context),icon:const Icon(Icons.close_rounded))])),
   Padding(padding:const EdgeInsets.symmetric(horizontal:16),child:TextField(controller:controller,autofocus:true,onChanged:(v)=>setState(()=>query=v),decoration:InputDecoration(hintText:widget.hint,prefixIcon:const Icon(Icons.search_rounded,color:_green),suffixIcon:query.isEmpty?null:IconButton(onPressed:(){controller.clear();setState(()=>query='');},icon:const Icon(Icons.close_rounded)),filled:true,fillColor:Colors.white,contentPadding:const EdgeInsets.symmetric(vertical:14),border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:const BorderSide(color:_line)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:const BorderSide(color:_line)),focusedBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:const BorderSide(color:_green,width:1.4))))),
   const SizedBox(height:10),
   Expanded(child:items.isEmpty?const Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.search_off_rounded,size:38,color:Colors.black26),SizedBox(height:8),Text('موردی پیدا نشد',style:TextStyle(color:Colors.black54,fontWeight:FontWeight.w700))])):ListView.separated(controller:scroll,padding:const EdgeInsets.fromLTRB(14,4,14,18),itemCount:items.length,separatorBuilder:(_,__)=>const SizedBox(height:6),itemBuilder:(context,i){final o=items[i];final selected=o.value==widget.selected;return Material(color:selected?_lime.withValues(alpha:.22):Colors.white,borderRadius:BorderRadius.circular(14),child:InkWell(borderRadius:BorderRadius.circular(14),onTap:()=>Navigator.pop(context,o),child:Padding(padding:const EdgeInsets.symmetric(horizontal:13,vertical:12),child:Row(children:[Container(width:36,height:36,decoration:BoxDecoration(color:selected?_lime.withValues(alpha:.35):const Color(0xFFF1F4EF),borderRadius:BorderRadius.circular(11)),child:Icon(o.icon??Icons.place_outlined,size:19,color:_green)),const SizedBox(width:11),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(o.label,style:TextStyle(fontSize:13,fontWeight:selected?FontWeight.w900:FontWeight.w700,color:_green)),if(o.subtitle!=null)Text(o.subtitle!,style:const TextStyle(fontSize:10,color:Colors.black54))])),Icon(selected?Icons.check_circle_rounded:Icons.circle_outlined,color:selected?_green:Colors.black12,size:21)])))));}))
  ])));
 }
}