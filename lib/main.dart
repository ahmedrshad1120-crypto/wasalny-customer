import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://jtinryxmrknwryvooyyz.supabase.co');
const supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');
const green = Color(0xFF087F5B);
final db = Supabase.instance.client;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseKey.isEmpty) { runApp(const MaterialApp(home: Scaffold(body: Center(child: Text('إعداد الاتصال غير مكتمل'))))); return; }
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);
  runApp(const App());
}
Color appBrandColor = green;
Color appBackgroundColor = const Color(0xFFF5F7F6);
String appDisplayName = 'وصلني';
String? brandLogoUrl;
String? brandBannerUrl;
String? brandSplashUrl;

Color _brandColor(dynamic value, Color fallback) {
  final raw = value?.toString().replaceAll('#', '') ?? '';
  if (!RegExp(r'^[0-9a-fA-F]{6}(BuildContext c,String s)=>ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(s)));
Future<T> retry<T>(Future<T> Function() f) async {
  for(var i=0;i<3;i++){try{return await f();}catch(e){final s=e.toString().toLowerCase();final dns=s.contains('failed host lookup')||s.contains('errno = 7')||s.contains('no address associated with hostname');if(!dns||i==2)rethrow;await Future.delayed(Duration(seconds:i+1));}}
  throw Exception('network');
}
class Start extends StatefulWidget {const Start({super.key}); @override State<Start> createState()=>_StartState();}
class _StartState extends State<Start>{
 bool loading=true;
 @override void initState(){super.initState();check();}
 Future<void> check()async{final u=db.auth.currentUser;if(u!=null){try{final p=await db.from('profiles').select('role,is_active').eq('id',u.id).single();if(!mounted)return;if(p['is_active']==true){go(p['role']);return;}}catch(_){}}
 if(mounted)setState(()=>loading=false);}
 void go(String role)=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>role=='driver'?const Driver():const Customer()));
 @override Widget build(BuildContext c)=>loading?const Scaffold(body:Center(child:CircularProgressIndicator())):const Login();
}
class Login extends StatefulWidget{const Login({super.key});@override State<Login> createState()=>_LoginState();}
class _LoginState extends State<Login>{
 final name=TextEditingController(),phone=TextEditingController(),email=TextEditingController(),pass=TextEditingController(),vehicle=TextEditingController(text:'توكتوك'),number=TextEditingController();
 bool register=false,busy=false,hide=true;String role='customer';
 @override void dispose(){for(final c in [name,phone,email,pass,vehicle,number]){c.dispose();}super.dispose();}
 Future<void> submit()async{
 if(email.text.trim().isEmpty||pass.text.length<6){msg(context,'أدخل البريد وكلمة مرور من 6 أحرف على الأقل');return;}
 if(register&&(name.text.trim().isEmpty||phone.text.trim().isEmpty)){msg(context,'أدخل الاسم ورقم الهاتف');return;}
 if(register&&role=='driver'&&(vehicle.text.trim().isEmpty||number.text.trim().isEmpty)){msg(context,'أدخل بيانات المركبة');return;}
 setState(()=>busy=true);
 try{
 if(register){final r=await retry(()=>db.auth.signUp(email:email.text.trim(),password:pass.text,data:{'full_name':name.text.trim(),'phone':phone.text.trim(),'role':role,'vehicle_type':vehicle.text.trim(),'vehicle_number':number.text.trim()}));
 if(!mounted)return;if(r.session==null){msg(context,'تم إنشاء الحساب. أكد بريدك الإلكتروني ثم سجل الدخول.');setState(()=>register=false);return;} await enter(r.user!.id);
 }else{await retry(()=>db.auth.signInWithPassword(email:email.text.trim(),password:pass.text));final u=db.auth.currentUser;if(u==null)throw Exception('تعذر تحديد الحساب');await enter(u.id);}
 }on AuthException catch(e){if(mounted){final m=e.message.toLowerCase();if(m.contains('already registered')||m.contains('already exists')){setState(()=>register=false);msg(context,'هذا البريد مسجل بالفعل. انتقل إلى تسجيل الدخول واستخدم كلمة المرور التي أنشأت بها الحساب.');}else if(m.contains('invalid login credentials')){msg(context,'بيانات الدخول غير صحيحة. تأكد من البريد وكلمة المرور، أو استخدم بريدًا جديدًا إذا كنت تنشئ حسابًا.');}else{msg(context,e.message);}}}catch(e){if(mounted)msg(context,'تعذر إتمام العملية: '+e.toString());}finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> enter(String id)async{final p=await db.from('profiles').select('role,is_active').eq('id',id).single();if(p['is_active']!=true){await db.auth.signOut();throw Exception('الحساب غير نشط');}if(!mounted)return;Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>p['role']=='driver'?const Driver():const Customer()));}
 Widget field(TextEditingController c,String label,{bool secret=false,TextInputType type=TextInputType.text})=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(controller:c,keyboardType:type,obscureText:secret&&hide,decoration:InputDecoration(labelText:label,suffixIcon:secret?IconButton(onPressed:()=>setState(()=>hide=!hide),icon:Icon(hide?Icons.visibility:Icons.visibility_off)):null)));
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text(appDisplayName),backgroundColor:appBrandColor,foregroundColor:Colors.white),body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(22),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:480),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 if(brandBannerUrl!=null)ClipRRect(borderRadius:BorderRadius.circular(14),child:Image.network(brandBannerUrl!,height:130,fit:BoxFit.cover,errorBuilder:(c,e,s)=>const SizedBox.shrink())),
 Center(child:brandLogoUrl==null?Icon(Icons.electric_rickshaw,size:76,color:appBrandColor):Image.network(brandLogoUrl!,width:110,height:90,fit:BoxFit.contain,errorBuilder:(c,e,s)=>Icon(Icons.electric_rickshaw,size:76,color:appBrandColor))),Text(register?'إنشاء حساب':'تسجيل الدخول',textAlign:TextAlign.center,style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold)),const SizedBox(height:20),
 if(register)...[SegmentedButton<String>(segments:const [ButtonSegment(value:'customer',label:Text('عميل')),ButtonSegment(value:'driver',label:Text('سائق'))],selected:{role},onSelectionChanged:(v)=>setState(()=>role=v.first)),const SizedBox(height:14),field(name,'الاسم بالكامل'),field(phone,'رقم الهاتف',type:TextInputType.phone)],
 field(email,'البريد الإلكتروني',type:TextInputType.emailAddress),field(pass,'كلمة المرور',secret:true),
 if(register&&role=='driver')... [field(vehicle,'نوع المركبة'),field(number,'رقم المركبة')],
 FilledButton(onPressed:busy?null:submit,style:FilledButton.styleFrom(backgroundColor:appBrandColor,padding:const EdgeInsets.all(16)),child:busy?const CircularProgressIndicator(color:Colors.white):Text(register?'إنشاء الحساب':'دخول')),
 TextButton(onPressed:busy?null:()=>setState(()=>register=!register),child:Text(register?'لديك حساب؟ تسجيل الدخول':'إنشاء حساب جديد'))
 ])))));
}
Future<void> logout(BuildContext c)async{await db.auth.signOut();if(!c.mounted)return;Navigator.pushAndRemoveUntil(c,MaterialPageRoute(builder:(_)=>const Login()),(_)=>false);}
String statusText(String s)=>{'requested':'بانتظار سائق','accepted':'تم قبول الرحلة','arrived':'السائق وصل','in_progress':'الرحلة جارية','completed':'مكتملة','cancelled':'ملغاة'}[s]??s;
String price(dynamic v)=>v==null?'بانتظار عرض السعر':(v as num).toStringAsFixed(2)+' جنيه';

class Customer extends StatefulWidget{const Customer({super.key});@override State<Customer> createState()=>_CustomerState();}
class _CustomerState extends State<Customer>{
 final from=TextEditingController(),to=TextEditingController();bool busy=false,locating=false;double? pickupLat,pickupLng;Timer? searchTimer;
 Stream<List<Map<String,dynamic>>> get feed=>db.from('trips').stream(primaryKey:['id']).eq('customer_id',db.auth.currentUser!.id).order('created_at',ascending:false);
 @override void initState(){super.initState();searchTimer=Timer.periodic(const Duration(seconds:15),(_)=>advanceSearches());}
 Future<void> advanceSearches()async{
  try{
   final rows=await db.from('trips').select('id').eq('customer_id',db.auth.currentUser!.id).eq('status','requested').eq('trip_type','city');
   for(final row in rows){await db.rpc('advance_wasalny_trip_search',params:{'p_trip_id':row['id']});}
  }catch(_){}
 }
 @override void dispose(){searchTimer?.cancel();from.dispose();to.dispose();super.dispose();}
 Future<void> choosePickupGps()async{
 setState(()=>locating=true);
 try{
  if(!await Geolocator.isLocationServiceEnabled())throw Exception('فعّل خدمة الموقع GPS في الهاتف');
  var permission=await Geolocator.checkPermission();
  if(permission==LocationPermission.denied)permission=await Geolocator.requestPermission();
  if(permission==LocationPermission.denied||permission==LocationPermission.deniedForever)throw Exception('اسمح للتطبيق بالوصول إلى موقعك من إعدادات الهاتف');
  final pos=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high));
  if(!mounted)return;
  setState((){pickupLat=pos.latitude;pickupLng=pos.longitude;});
  from.text='موقعي الحالي';
  msg(context,'تم تحديد موقع الانطلاق من GPS');
 }catch(e){if(mounted)msg(context,'تعذر تحديد الموقع: '+e.toString());}
 finally{if(mounted)setState(()=>locating=false);}
 }
 Future<void> create(String type)async{
 if(from.text.trim().isEmpty||to.text.trim().isEmpty){msg(context,'أدخل مكان الانطلاق والوجهة');return;}
 setState(()=>busy=true);
 try{
  dynamic tripId;
  if(type=='city'){
   tripId=await db.rpc('create_wasalny_trip',params:{'p_pickup_address':from.text.trim(),'p_destination_address':to.text.trim(),'p_distance_km':null});
  }else{
   tripId=await db.rpc('create_outside_wasalny_trip',params:{'p_pickup_address':from.text.trim(),'p_destination_address':to.text.trim(),'p_distance_km':null});
  }
  String? locationWarning;
  if(pickupLat!=null&&pickupLng!=null){
   try{await db.rpc('set_wasalny_trip_pickup_location',params:{'p_trip_id':tripId.toString(),'p_latitude':pickupLat,'p_longitude':pickupLng});}
   catch(e){locationWarning='تم إنشاء الرحلة لكن تعذر حفظ إحداثيات GPS: $e';}
  }
  if(!mounted)return;
  from.clear();to.clear();pickupLat=null;pickupLng=null;
  Navigator.pop(context);
  msg(context,locationWarning??(type=='city'?'تم إرسال طلب الرحلة':'تم نشر الرحلة لاستقبال عروض السائقين'));
 }catch(e){if(mounted)msg(context,'تعذر إنشاء الرحلة: '+e.toString());}
 finally{if(mounted)setState(()=>busy=false);}
 }
 void newTrip()=>showModalBottomSheet(context:context,isScrollControlled:true,useSafeArea:true,builder:(ctx)=>Padding(padding:EdgeInsets.fromLTRB(18,20,18,MediaQuery.of(ctx).viewInsets.bottom+18),child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 const Text('طلب رحلة',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(height:14),
 Row(children:[
  Expanded(child:TextField(controller:from,onChanged:(v){if(pickupLat!=null)setState((){pickupLat=null;pickupLng=null;});},decoration:const InputDecoration(labelText:'مكان الانطلاق أو علامة مميزة'))),
  const SizedBox(width:8),
  IconButton(tooltip:'تحديد موقعي الحالي',onPressed:locating?null:choosePickupGps,icon:locating?const SizedBox(width:22,height:22,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.my_location,color:green,size:28))
 ]),
 if(pickupLat!=null&&pickupLng!=null)const Text('تم تحديد موقع الانطلاق عبر GPS',style:TextStyle(color:green,fontSize:12)),
 const SizedBox(height:10),
 TextField(controller:to,decoration:const InputDecoration(labelText:'الوجهة')),const SizedBox(height:10),
 FilledButton(onPressed:busy?null:()=>create('city'),style:FilledButton.styleFrom(backgroundColor:appBrandColor),child:const Text('رحلة داخل المدينة - 15 جنيه ثابت')),
 OutlinedButton(onPressed:busy?null:()=>create('outside'),child:const Text('رحلة خارج المدينة')),
 const Text('داخل المدينة: 15 جنيهًا للرحلة. خارج المدينة: السائق يحدد السعر وأنت تختار العرض المناسب.',textAlign:TextAlign.center)
 ]))));
 Future<void> acceptOffer(String id)async{try{await db.rpc('accept_wasalny_trip_offer',params:{'p_offer_id':id});if(mounted)msg(context,'تم قبول عرض السائق');}catch(e){if(mounted)msg(context,'تعذر قبول العرض: '+e.toString());}}
 Future<Map<String,dynamic>?> driverDetails(String tripId)async{
   final result=await db.rpc('get_trip_driver_public_details',params:{'p_trip_id':tripId});
   if(result is List && result.isNotEmpty)return Map<String,dynamic>.from(result.first as Map);
   return null;
 }
 Widget assignedDriver(String tripId)=>FutureBuilder<Map<String,dynamic>?>(
   future:driverDetails(tripId),
   builder:(c,s){
     if(s.connectionState==ConnectionState.waiting)return const Padding(padding:EdgeInsets.symmetric(vertical:8),child:LinearProgressIndicator());
     if(s.hasError||!s.hasData||s.data==null)return const Text('بيانات السائق غير متاحة حاليًا');
     final d=s.data!;
     final path=d['profile_photo_path']?.toString();
     final photoUrl=path==null||path.isEmpty?null:db.storage.from('driver-avatars').getPublicUrl(path);
     return Container(
       margin:const EdgeInsets.only(top:12),
       padding:const EdgeInsets.all(12),
       decoration:BoxDecoration(color:green.withOpacity(.08),borderRadius:BorderRadius.circular(12)),
       child:Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
         ClipOval(
           child:photoUrl==null
             ?Container(width:58,height:58,color:Colors.black12,child:const Icon(Icons.person,size:34))
             :Image.network(photoUrl,width:58,height:58,fit:BoxFit.cover,errorBuilder:(c,e,s)=>Container(width:58,height:58,color:Colors.black12,child:const Icon(Icons.person,size:34))),
         ),
         const SizedBox(width:12),
         Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
           Text(d['driver_name']?.toString().isNotEmpty==true?d['driver_name'].toString():'السائق',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),
           if((d['driver_phone']??'').toString().isNotEmpty)Text('الهاتف: ${d['driver_phone']}'),
           Text('المركبة: ${d['vehicle_type']??'—'}'),
           Text('رقم المركبة: ${d['vehicle_number']??'—'}',style:const TextStyle(fontWeight:FontWeight.w600)),
         ])),
       ]),
     );
   });
 Widget liveMap(Map<String,dynamic> t){
  final lat=(t['pickup_lat'] as num?)?.toDouble();
  final lng=(t['pickup_lng'] as num?)?.toDouble();
  if(lat==null||lng==null)return const Text('لم يتم حفظ إحداثيات نقطة الانطلاق لهذه الرحلة');
  return StreamBuilder<List<Map<String,dynamic>>>(
   stream:db.from('trip_driver_locations').stream(primaryKey:['trip_id']).eq('trip_id',t['id']),
   builder:(context,snapshot){
    final markers=<Marker>[
     Marker(point:LatLng(lat,lng),width:46,height:46,child:const Icon(Icons.person_pin_circle,color:Colors.green,size:42)),
     if(snapshot.hasData&&snapshot.data!.isNotEmpty)
      Marker(point:LatLng((snapshot.data!.first['latitude'] as num).toDouble(),(snapshot.data!.first['longitude'] as num).toDouble()),width:46,height:46,child:const Icon(Icons.electric_rickshaw,color:Colors.red,size:38)),
    ];
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     const SizedBox(height:10),
     const Text('موقع السائق المباشر',style:TextStyle(fontWeight:FontWeight.bold)),
     SizedBox(height:220,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:FlutterMap(
      options:MapOptions(initialCenter:snapshot.hasData&&snapshot.data!.isNotEmpty?LatLng((snapshot.data!.first['latitude'] as num).toDouble(),(snapshot.data!.first['longitude'] as num).toDouble()):LatLng(lat,lng),initialZoom:14),
      children:[
       TileLayer(urlTemplate:'https://tile.openstreetmap.org/{z}/{x}/{y}.png',userAgentPackageName:'com.wasalny.customer'),
       MarkerLayer(markers:markers),
      ],
     ))),
     const Align(alignment:Alignment.centerRight,child:Text('© OpenStreetMap contributors',style:TextStyle(fontSize:10,color:Colors.black54))),
     if(!snapshot.hasData||snapshot.data!.isEmpty)const Text('في انتظار أول تحديث لموقع السائق...')
    ]);
   });
 }
 Widget trip(Map<String,dynamic> t)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Row(children:[Expanded(child:Text(t['trip_type']=='outside'?'رحلة خارج المدينة':'رحلة داخل المدينة',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:17))),Chip(label:Text(statusText(t['status'])))]),
 Text('من: '+t['pickup_address']),Text('إلى: '+t['destination_address']),Text('السعر: '+price(t['fare']),style:const TextStyle(color:green,fontWeight:FontWeight.bold)),
 if(t['trip_type']=='city'&&t['status']=='requested'&&t['pickup_lat']!=null&&t['pickup_lng']!=null)Padding(padding:const EdgeInsets.only(top:6),child:Text('نبحث عن سائق في نطاق ${t['search_radius_m']??100} متر${(t['search_radius_m']??100)>=2000?' - وصلنا لأقصى نطاق بحث':''}',style:const TextStyle(color:green,fontWeight:FontWeight.w600))),
 if(t['trip_type']=='outside'&&t['status']=='requested')
   StreamBuilder<List<Map<String,dynamic>>>(
     stream:db.from('trip_offers').stream(primaryKey:['id']).eq('trip_id',t['id']).order('proposed_fare'),
     builder:(c,s){
       if(!s.hasData)return const LinearProgressIndicator();
       final offers=s.data!.where((o)=>o['status']=='pending').toList();
       if(offers.isEmpty)return const Text('لم تصل عروض بعد');
       return Column(children:offers.map<Widget>((o)=>ListTile(
         contentPadding:EdgeInsets.zero,
         title:Text(price(o['proposed_fare'])),
         subtitle:const Text('عرض من سائق معتمد'),
         trailing:TextButton(onPressed:()=>acceptOffer(o['id'].toString()),child:const Text('قبول')),
       )).toList());
     }),
 if(t['status']=='requested')TextButton(onPressed:()async{try{await db.rpc('cancel_wasalny_trip',params:{'p_trip_id':t['id']});}catch(e){if(mounted)msg(context,e.toString());}},child:const Text('إلغاء الرحلة')),
 if(t['driver_id']!=null)assignedDriver(t['id'].toString()),
 if(t['driver_id']!=null&&['accepted','arrived','in_progress'].contains(t['status']))liveMap(t)
 ])));
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('وصلني - العميل'),backgroundColor:appBrandColor,foregroundColor:Colors.white,actions:[IconButton(onPressed:()=>logout(c),icon:const Icon(Icons.logout))]),floatingActionButton:FloatingActionButton.extended(onPressed:newTrip,backgroundColor:appBrandColor,foregroundColor:Colors.white,icon:const Icon(Icons.add_road),label:const Text('اطلب رحلة')),body:StreamBuilder<List<Map<String,dynamic>>>(stream:feed,builder:(c,s){if(s.hasError)return const Center(child:Text('تعذر تحميل الرحلات. تحقق من الإنترنت.'));if(!s.hasData)return const Center(child:CircularProgressIndicator());if(s.data!.isEmpty)return const Center(child:Text('لا توجد رحلات بعد. اضغط اطلب رحلة.'));return ListView(padding:const EdgeInsets.fromLTRB(12,12,12,90),children:[const Text('رحلاتي',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),...s.data!.map(trip)]);}));
}

class Driver extends StatefulWidget{const Driver({super.key});@override State<Driver> createState()=>_DriverState();}
class _DriverState extends State<Driver>{
 String approval='pending';bool checking=true;StreamSubscription<Position>? locationSubscription;Timer? presenceHeartbeat;Timer? alertSettingsTimer;
 final AudioPlayer alertPlayer=AudioPlayer();
 bool alertSoundEnabled=true;String? alertSoundUrl;bool _initialAvailableLoaded=false;
 final Set<String> _knownAvailableTripIds=<String>{};
 Stream<List<Map<String,dynamic>>> get available=>db.from('trips').stream(primaryKey:['id']).eq('status','requested').order('created_at');
 @override void initState(){super.initState();loadAlertSettings();alertSettingsTimer=Timer.periodic(const Duration(minutes:1),(_)=>loadAlertSettings());refresh();}
 @override void dispose(){locationSubscription?.cancel();presenceHeartbeat?.cancel();alertSettingsTimer?.cancel();alertPlayer.dispose();super.dispose();}
 Future<void> loadAlertSettings()async{
  try{
   final row=await db.from('app_settings').select('trip_alert_sound_path,trip_alert_sound_enabled').eq('id',1).maybeSingle();
   if(row==null)return;
   final path=row['trip_alert_sound_path']?.toString();
   if(!mounted)return;
   setState((){alertSoundEnabled=row['trip_alert_sound_enabled']==true;alertSoundUrl=path==null||path.isEmpty?null:db.storage.from('trip-alert-sounds').getPublicUrl(path);});
  }catch(_){}
 }
 void _processAvailableTrips(List<Map<String,dynamic>> rows){
  final ids=rows.map((r)=>r['id'].toString()).toSet();
  if(!_initialAvailableLoaded){_knownAvailableTripIds.addAll(ids);_initialAvailableLoaded=true;return;}
  final hasNew=ids.any((id)=>!_knownAvailableTripIds.contains(id));
  _knownAvailableTripIds.addAll(ids);
  if(hasNew&&alertSoundEnabled&&alertSoundUrl!=null){_playTripAlert();}
 }
 Future<void> _playTripAlert()async{
  final url=alertSoundUrl;if(!alertSoundEnabled||url==null||url.isEmpty)return;
  try{await alertPlayer.stop();await alertPlayer.play(UrlSource(url),volume:1.0);}catch(_){}
 }
 Future<void> _publishLocation(Position position)async{
  final userId=db.auth.currentUser?.id;
  if(userId==null)return;
  try{
   await db.from('driver_presence').upsert({
    'driver_id':userId,
    'latitude':position.latitude,
    'longitude':position.longitude,
    'accuracy_m':position.accuracy,
    'updated_at':DateTime.now().toUtc().toIso8601String()
   },onConflict:'driver_id');
   final active=await db.from('trips').select('id').eq('driver_id',userId).inFilter('status',['accepted','arrived','in_progress']).limit(1);
   if(active is List&&active.isNotEmpty){
    await db.from('trip_driver_locations').upsert({
     'trip_id':active.first['id'],
     'driver_id':userId,
     'latitude':position.latitude,
     'longitude':position.longitude,
     'accuracy_m':position.accuracy,
     'heading':position.heading,
     'updated_at':DateTime.now().toUtc().toIso8601String()
    },onConflict:'trip_id');
   }
  }catch(_){}
 }
 Future<void> refresh()async{
  try{
   final d=await db.from('drivers').select('approval_status,national_id_front_path,national_id_back_path,profile_photo_path').eq('id',db.auth.currentUser!.id).maybeSingle();
   if(!mounted)return;
   final hasDocs=d?['national_id_front_path']!=null&&d?['national_id_back_path']!=null&&d?['profile_photo_path']!=null;
   final status=d?['approval_status']??'pending';
   final next=status=='approved'&&!hasDocs?'pending':status;
   setState((){approval=next;checking=false;});
   if(next=='approved')_startLocationTracking();
   else{await locationSubscription?.cancel();locationSubscription=null;presenceHeartbeat?.cancel();presenceHeartbeat=null;}
  }catch(_){if(mounted)setState(()=>checking=false);}
 }
 Future<void> _startLocationTracking()async{
  if(locationSubscription!=null)return;
  try{
   final userId=db.auth.currentUser?.id;
   if(userId==null)return;
   if(!await Geolocator.isLocationServiceEnabled()){if(mounted)msg(context,'فعّل GPS حتى تظهر لك الرحلات القريبة ويتمكن العميل من تتبعك أثناء الرحلة');return;}
   var permission=await Geolocator.checkPermission();
   if(permission==LocationPermission.denied)permission=await Geolocator.requestPermission();
   if(permission==LocationPermission.denied||permission==LocationPermission.deniedForever){if(mounted)msg(context,'اسمح للتطبيق بالوصول إلى الموقع لتفعيل تتبع الرحلات');return;}
   locationSubscription=Geolocator.getPositionStream(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high,distanceFilter:10)).listen(_publishLocation);
   presenceHeartbeat??=Timer.periodic(const Duration(seconds:45),(_)async{
    try{
     final position=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high));
     await _publishLocation(position);
    }catch(_){}
   });
   final initial=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high));
   await _publishLocation(initial);
  }catch(e){if(mounted)msg(context,'تعذر تشغيل تتبع الموقع: $e');}
 }
 Future<void> accept(String id)async{try{await db.rpc('accept_wasalny_trip',params:{'p_trip_id':id});_startLocationTracking();if(mounted)msg(context,'تم قبول الرحلة');}catch(e){if(mounted)msg(context,'تعذر قبول الرحلة: '+e.toString());}}
 Future<void> offer(String id)async{final ctl=TextEditingController();final v=await showDialog<double>(context:context,builder:(c)=>AlertDialog(title:const Text('حدد سعرك'),content:TextField(controller:ctl,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'السعر بالجنيه (الحد الأدنى 15)')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,double.tryParse(ctl.text.replaceAll(',','.'))),child:const Text('إرسال'))]));ctl.dispose();if(v==null)return;try{await db.rpc('create_wasalny_trip_offer',params:{'p_trip_id':id,'p_proposed_fare':v});if(mounted)msg(context,'تم إرسال العرض للعميل');}catch(e){if(mounted)msg(context,'تعذر إرسال العرض: '+e.toString());}}
 Future<void> change(String id,String next)async{try{await db.rpc('update_wasalny_trip_status',params:{'p_trip_id':id,'p_new_status':next});_startLocationTracking();if(mounted)msg(context,'تم تحديث حالة الرحلة');}catch(e){if(mounted)msg(context,e.toString());}}
 Widget card(Map<String,dynamic> t)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t['trip_type']=='outside'?'رحلة خارج المدينة':'رحلة داخل المدينة',style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold)),Text('من: '+t['pickup_address']),Text('إلى: '+t['destination_address']),if(t['trip_type']=='outside')OutlinedButton(onPressed:()=>offer(t['id'].toString()),child:const Text('تقديم عرض سعر'))else FilledButton(onPressed:()=>accept(t['id'].toString()),style:FilledButton.styleFrom(backgroundColor:appBrandColor),child:const Text('قبول الرحلة'))])));
 Widget pickupMap(Map<String,dynamic> t){
  final lat=(t['pickup_lat'] as num?)?.toDouble();
  final lng=(t['pickup_lng'] as num?)?.toDouble();
  if(lat==null||lng==null)return const Text('لم يحدد العميل موقعه عبر GPS؛ استخدم عنوان الانطلاق المكتوب.');
  return Padding(padding:const EdgeInsets.only(top:10),child:SizedBox(height:190,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:FlutterMap(
   options:MapOptions(initialCenter:LatLng(lat,lng),initialZoom:15),
   children:[
    TileLayer(urlTemplate:'https://tile.openstreetmap.org/{z}/{x}/{y}.png',userAgentPackageName:'com.wasalny.customer'),
    MarkerLayer(markers:[Marker(point:LatLng(lat,lng),width:48,height:48,child:const Icon(Icons.location_on,color:Colors.red,size:42))]),
   ],
  ))));
 }
 Widget mine()=>StreamBuilder<List<Map<String,dynamic>>>(
   stream:db.from('trips').stream(primaryKey:['id']).eq('driver_id',db.auth.currentUser!.id).order('created_at',ascending:false),
   builder:(c,s){
     if(!s.hasData)return const Center(child:CircularProgressIndicator());
     if(s.data!.isEmpty)return const Center(child:Text('لم تقبل أي رحلة بعد'));
     return ListView(padding:const EdgeInsets.all(12),children:s.data!.map<Widget>((t){
       final st=t['status'] as String;
       final String? next=st=='accepted'?'arrived':st=='arrived'?'in_progress':st=='in_progress'?'completed':null;
       final label=next=='arrived'?'وصلت للعميل':next=='in_progress'?'بدء الرحلة':next=='completed'?'إنهاء الرحلة':null;
       return Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(
         crossAxisAlignment:CrossAxisAlignment.start,
         children:[
           Text('${t['pickup_address']} ← ${t['destination_address']}',style:const TextStyle(fontWeight:FontWeight.bold)),
           Text('الحالة: '+statusText(st)),
           if(st=='accepted'||st=='arrived'||st=='in_progress')pickupMap(t),
           Text('السعر: '+price(t['fare'])),
           if(label!=null)FilledButton(onPressed:()=>change(t['id'].toString(),next!),child:Text(label)),
         ],
       )));
     }).toList());
   });
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('وصلني - السائق'),backgroundColor:appBrandColor,foregroundColor:Colors.white,actions:[IconButton(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const DriverWalletPage())),icon:const Icon(Icons.account_balance_wallet)),IconButton(onPressed:refresh,icon:const Icon(Icons.refresh)),IconButton(onPressed:()=>logout(c),icon:const Icon(Icons.logout))]),body:checking?const Center(child:CircularProgressIndicator()):approval!='approved'?Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
 const Icon(Icons.pending_actions,size:70,color:green),
 Text(approval=='rejected'?'تم رفض الحساب. يمكنك إعادة إرسال مستندات التوثيق للمراجعة.':'أكمل توثيق حسابك برفع صورة البطاقة من الوجهين وصورتك الشخصية. لن تظهر الرحلات قبل مراجعة الإدارة.',textAlign:TextAlign.center),
 const SizedBox(height:14),
 FilledButton.icon(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const DriverVerificationPage())).then((_)=>refresh()),icon:const Icon(Icons.verified_user),label:const Text('استكمال توثيق الحساب')),
 OutlinedButton(onPressed:refresh,child:const Text('تحديث الحالة'))
]))):DefaultTabController(length:2,child:Column(children:[const TabBar(labelColor:green,tabs:[Tab(text:'الطلبات المتاحة'),Tab(text:'رحلاتي')]),Expanded(child:TabBarView(children:[StreamBuilder<List<Map<String,dynamic>>>(stream:available,builder:(c,s){if(s.hasData)_processAvailableTrips(s.data!);if(s.hasError)return const Center(child:Text('تعذر تحميل الطلبات'));if(!s.hasData)return const Center(child:CircularProgressIndicator());if(s.data!.isEmpty)return const Center(child:Text('لا توجد طلبات متاحة'));return ListView(padding:const EdgeInsets.all(12),children:s.data!.map(card).toList());}),mine()]))])));
}


class DriverWalletPage extends StatelessWidget {
  const DriverWalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = db.auth.currentUser!.id;
    return Scaffold(
      appBar: AppBar(title: const Text('محفظتي'), backgroundColor: green, foregroundColor: Colors.white),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: db.from('wallets').stream(primaryKey: ['user_id']).eq('user_id', userId),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('تعذر تحميل المحفظة.'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final rows = snapshot.data!;
          final wallet = rows.isEmpty ? null : rows.first;
          final balance = (wallet?['balance'] as num?)?.toDouble() ?? 0;
          final reserved = (wallet?['reserved_balance'] as num?)?.toDouble() ?? 0;
          final availableBalance = balance - reserved;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('الرصيد الإجمالي'),
                  const SizedBox(height: 8),
                  Text(balance.toStringAsFixed(2) + ' جنيه',
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: green)),
                  const Divider(height: 28),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('المتاح للاستخدام'),
                    Text(availableBalance.toStringAsFixed(2) + ' جنيه'),
                  ]),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('محجوز لرحلات مقبولة'),
                    Text(reserved.toStringAsFixed(2) + ' جنيه'),
                  ]),
                ]),
              )),
              Card(child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const Text('تُحجز عمولة الرحلة عند قبولها وتُخصم بعد اكتمالها. إذا لم يكفِ الرصيد المتاح فلن تتمكن من قبول رحلة جديدة.'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletTopupPage())),
                    icon: const Icon(Icons.add_card),
                    label: const Text('شحن المحفظة'),
                    style: FilledButton.styleFrom(backgroundColor: green),
                  ),
                ]),
              )),
              const SizedBox(height: 18),
              const Text('سجل العمليات', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: db.from('wallet_transactions').stream(primaryKey: ['id'])
                  .eq('user_id', userId).order('created_at', ascending: false),
                builder: (context, txSnapshot) {
                  if (txSnapshot.hasError) return const Text('تعذر تحميل سجل العمليات.');
                  if (!txSnapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final txs = txSnapshot.data!;
                  if (txs.isEmpty) return const Card(child: Padding(
                    padding: EdgeInsets.all(16), child: Text('لا توجد عمليات مالية حتى الآن.')));
                  return Column(children: txs.map((tx) {
                    final credit = tx['transaction_type'] == 'credit';
                    final amount = (tx['amount'] as num).toDouble();
                    return Card(child: ListTile(
                      leading: Icon(credit ? Icons.add_circle : Icons.remove_circle,
                        color: credit ? Colors.green : Colors.red),
                      title: Text(credit ? 'شحن المحفظة' : 'عمولة رحلة'),
                      subtitle: Text(tx['description']?.toString() ?? ''),
                      trailing: Text((credit ? '+' : '-') + amount.toStringAsFixed(2) + ' ج',
                        style: TextStyle(fontWeight: FontWeight.bold,
                          color: credit ? Colors.green : Colors.red)),
                    ));
                  }).toList());
                },
              ),
            ],
          );
        },
      ),
    );
  }
}


class WalletTopupPage extends StatefulWidget {
  const WalletTopupPage({super.key});
  @override
  State<WalletTopupPage> createState() => _WalletTopupPageState();
}

class _WalletTopupPageState extends State<WalletTopupPage> {
  final amount = TextEditingController();
  final reference = TextEditingController();
  final picker = ImagePicker();
  String method = 'vodafone_cash';
  XFile? proof;
  Map<String, dynamic>? settings;
  bool loading = true;
  bool sending = false;

  @override
  void initState() { super.initState(); loadSettings(); }
  @override
  void dispose() { amount.dispose(); reference.dispose(); super.dispose(); }

  Future<void> loadSettings() async {
    try {
      final row = await db.from('wallet_topup_settings')
          .select('vodafone_cash_number,instapay_address,instructions')
          .eq('id', true).single();
      if (mounted) setState(() { settings = row; loading = false; });
    } catch (e) {
      if (mounted) setState(() { loading = false; });
    }
  }

  Future<void> chooseProof() async {
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 82, maxWidth: 1600);
    if (file != null && mounted) setState(() => proof = file);
  }

  Future<void> submit() async {
    final value = double.tryParse(amount.text.trim().replaceAll(',', '.'));
    if (value == null || value <= 0 || value > 100000) { msg(context, 'أدخل مبلغًا صحيحًا.'); return; }
    if (reference.text.trim().length < 3) { msg(context, 'أدخل الرقم المرجعي للتحويل.'); return; }
    if (proof == null) { msg(context, 'ارفق صورة إثبات التحويل أولًا.'); return; }
    setState(() => sending = true);
    final userId = db.auth.currentUser!.id;
    final ext = proof!.name.contains('.') ? proof!.name.split('.').last.toLowerCase() : 'jpg';
    final path = '$userId/${DateTime.now().microsecondsSinceEpoch}.$ext';
    try {
      final bytes = await proof!.readAsBytes();
      await db.storage.from('wallet-topup-proofs').uploadBinary(
        path, bytes,
        fileOptions: FileOptions(contentType: proof!.mimeType ?? 'image/jpeg', upsert: false),
      );
      try {
        await db.from('wallet_topup_requests').insert({
          'user_id': userId,
          'amount': value,
          'payment_method': method,
          'sender_reference': reference.text.trim(),
          'proof_path': path,
        });
      } catch (e) {
        await db.storage.from('wallet-topup-proofs').remove([path]);
        rethrow;
      }
      if (!mounted) return;
      amount.clear(); reference.clear();
      setState(() { proof = null; sending = false; });
      msg(context, 'تم إرسال طلب الشحن. سيُضاف الرصيد بعد مراجعة الإدارة.');
    } catch (e) {
      if (mounted) { setState(() => sending = false); msg(context, 'تعذر إرسال الطلب: $e'); }
    }
  }

  @override
  Widget build(BuildContext context) {
    final number = method == 'vodafone_cash'
        ? (settings?['vodafone_cash_number']?.toString() ?? '')
        : (settings?['instapay_address']?.toString() ?? '');
    return Scaffold(
      appBar: AppBar(title: const Text('شحن المحفظة'), backgroundColor: green, foregroundColor: Colors.white),
      body: loading ? const Center(child: CircularProgressIndicator()) : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('بيانات التحويل', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: method,
                decoration: const InputDecoration(labelText: 'وسيلة الدفع'),
                items: const [
                  DropdownMenuItem(value: 'vodafone_cash', child: Text('فودافون كاش')),
                  DropdownMenuItem(value: 'instapay', child: Text('إنستا باي')),
                ],
                onChanged: sending ? null : (v) => setState(() => method = v ?? 'vodafone_cash'),
              ),
              const SizedBox(height: 12),
              SelectableText(number.isEmpty ? 'لم يضف المدير بيانات هذه الوسيلة بعد.' : number,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: green)),
              if ((settings?['instructions']?.toString() ?? '').isNotEmpty)
                Padding(padding: const EdgeInsets.only(top: 10), child: Text(settings!['instructions'].toString())),
              const SizedBox(height: 8),
              const Text('حوّل المبلغ إلى البيانات أعلاه، ثم ارفع صورة الإيصال. لا يتم إضافة الرصيد تلقائيًا بمجرد رفع الصورة.'),
            ],
          ))),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'مبلغ الشحن بالجنيه')),
              const SizedBox(height: 10),
              TextField(controller: reference, decoration: const InputDecoration(labelText: 'الرقم المرجعي للتحويل')),
              const SizedBox(height: 12),
              OutlinedButton.icon(onPressed: sending ? null : chooseProof,
                icon: const Icon(Icons.image), label: Text(proof == null ? 'اختيار صورة التحويل' : 'تم اختيار: ${proof!.name}')),
              const SizedBox(height: 12),
              FilledButton(onPressed: sending ? null : submit,
                style: FilledButton.styleFrom(backgroundColor: green),
                child: sending ? const CircularProgressIndicator(color: Colors.white) : const Text('إرسال طلب الشحن')),
            ],
          ))),
          const SizedBox(height: 12),
          const Text('طلباتي السابقة', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: db.from('wallet_topup_requests').stream(primaryKey: ['id'])
              .eq('user_id', db.auth.currentUser!.id).order('created_at', ascending: false),
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Text('تعذر تحميل طلبات الشحن.');
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              if (snapshot.data!.isEmpty) return const Text('لا توجد طلبات سابقة.');
              return Column(children: snapshot.data!.map((r) {
                final status = r['status']?.toString() ?? 'pending';
                final label = status == 'approved' ? 'تمت الموافقة' : status == 'rejected' ? 'مرفوض' : 'قيد المراجعة';
                return Card(child: ListTile(
                  title: Text('${(r['amount'] as num).toStringAsFixed(2)} جنيه — $label'),
                  subtitle: Text('${r['payment_method'] == 'instapay' ? 'إنستا باي' : 'فودافون كاش'} · ${r['admin_note'] ?? ''}'),
                ));
              }).toList());
            },
          ),
        ],
      ),
    );
  }
}


class DriverVerificationPage extends StatefulWidget {
  const DriverVerificationPage({super.key});
  @override
  State<DriverVerificationPage> createState() => _DriverVerificationPageState();
}

class _DriverVerificationPageState extends State<DriverVerificationPage> {
  final picker = ImagePicker();
  XFile? front;
  XFile? back;
  XFile? photo;
  bool busy = false;

  Future<XFile?> chooseImage() async => picker.pickImage(
    source: ImageSource.gallery, imageQuality: 82, maxWidth: 1600);

  Future<void> pick(String kind) async {
    final file = await chooseImage();
    if (file == null || !mounted) return;
    setState(() {
      if (kind == 'front') front = file;
      if (kind == 'back') back = file;
      if (kind == 'photo') photo = file;
    });
  }

  String extensionOf(XFile file) {
    final ext = file.name.contains('.') ? file.name.split('.').last.toLowerCase() : 'jpg';
    return ['jpg','jpeg','png','webp'].contains(ext) ? ext : 'jpg';
  }

  Future<String> upload(XFile file, String bucket, String label, String userId) async {
    final path = '$userId/${DateTime.now().microsecondsSinceEpoch}_$label.${extensionOf(file)}';
    await db.storage.from(bucket).uploadBinary(
      path, await file.readAsBytes(),
      fileOptions: FileOptions(contentType: file.mimeType ?? 'image/jpeg', upsert: false),
    );
    return path;
  }

  Future<void> submit() async {
    if (front == null || back == null || photo == null) {
      msg(context, 'يجب اختيار صور البطاقة من الأمام والخلف والصورة الشخصية.');
      return;
    }
    setState(() => busy = true);
    final userId = db.auth.currentUser!.id;
    final uploaded = <MapEntry<String,String>>[];
    try {
      final frontPath = await upload(front!, 'driver-verification-documents', 'national_id_front', userId);
      uploaded.add(MapEntry('driver-verification-documents', frontPath));
      final backPath = await upload(back!, 'driver-verification-documents', 'national_id_back', userId);
      uploaded.add(MapEntry('driver-verification-documents', backPath));
      final photoPath = await upload(photo!, 'driver-avatars', 'profile_photo', userId);
      uploaded.add(MapEntry('driver-avatars', photoPath));
      await db.rpc('submit_driver_verification', params: {
        'p_national_id_front_path': frontPath,
        'p_national_id_back_path': backPath,
        'p_profile_photo_path': photoPath,
      });
      if (!mounted) return;
      msg(context, 'تم إرسال مستنداتك بنجاح. ستراجع الإدارة الطلب قبل تفعيل الحساب.');
      Navigator.pop(context, true);
    } catch (e) {
      for (final item in uploaded) {
        try { await db.storage.from(item.key).remove([item.value]); } catch (_) {}
      }
      if (mounted) msg(context, 'تعذر إرسال المستندات: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget imageChoice(String title, XFile? file, VoidCallback onTap) => Card(
    child: ListTile(
      leading: const Icon(Icons.image, color: green),
      title: Text(title),
      subtitle: Text(file?.name ?? 'لم يتم اختيار صورة'),
      trailing: OutlinedButton(onPressed: busy ? null : onTap, child: const Text('اختيار')),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('توثيق حساب السائق'), backgroundColor: green, foregroundColor: Colors.white),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('لإكمال تسجيل السائق، ارفع صورًا واضحة للبطاقة الشخصية من الوجهين وصورة شخصية حديثة.', style: TextStyle(fontSize: 16)),
        const SizedBox(height: 12),
        imageChoice('البطاقة الشخصية — الوجه الأمامي', front, () => pick('front')),
        imageChoice('البطاقة الشخصية — الوجه الخلفي', back, () => pick('back')),
        imageChoice('الصورة الشخصية للسائق', photo, () => pick('photo')),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: busy ? null : submit,
          style: FilledButton.styleFrom(backgroundColor: green, padding: const EdgeInsets.all(15)),
          child: busy ? const CircularProgressIndicator(color: Colors.white) : const Text('إرسال للمراجعة'),
        ),
        const SizedBox(height: 8),
        const Text('صور البطاقة محفوظة في مساحة خاصة ولا تظهر للعملاء.'),
      ],
    ),
  );
}
).hasMatch(raw)) return fallback;
  return Color(int.parse('FF$raw', radix: 16));
}

class App extends StatefulWidget {
  const App({super.key});
  @override State<App> createState() => _AppState();
}
class _AppState extends State<App> {
  StreamSubscription<List<Map<String, dynamic>>>? _brandingSubscription;

  @override void initState() {
    super.initState();
    _loadBranding();
    _brandingSubscription = db.from('app_settings').stream(primaryKey: ['id'])
      .eq('id', 1).listen((rows) {
        if (rows.isNotEmpty) _applyBranding(rows.first);
      });
  }

  Future<void> _loadBranding() async {
    try {
      final row = await db.from('app_settings')
        .select('app_name,brand_primary_color,brand_background_color,brand_logo_path,brand_banner_path,brand_splash_path')
        .eq('id', 1).maybeSingle();
      if (row != null) _applyBranding(row);
    } catch (_) {}
  }

  void _applyBranding(Map<String, dynamic> row) {
    final logo = row['brand_logo_path']?.toString();
    final banner = row['brand_banner_path']?.toString();
    final splash = row['brand_splash_path']?.toString();
    final storage = db.storage.from('app-branding');
    if (!mounted) return;
    setState(() {
      appDisplayName = row['app_name']?.toString().trim().isNotEmpty == true
        ? row['app_name'].toString() : 'وصلني';
      appBrandColor = _brandColor(row['brand_primary_color'], green);
      appBackgroundColor = _brandColor(row['brand_background_color'], const Color(0xFFF5F7F6));
      brandLogoUrl = logo == null || logo.isEmpty ? null : storage.getPublicUrl(logo);
      brandBannerUrl = banner == null || banner.isEmpty ? null : storage.getPublicUrl(banner);
      brandSplashUrl = splash == null || splash.isEmpty ? null : storage.getPublicUrl(splash);
    });
  }

  @override void dispose() {
    _brandingSubscription?.cancel();
    super.dispose();
  }

  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner:false, title:appDisplayName,
    theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:appBrandColor),fontFamily:'Arial',scaffoldBackgroundColor:appBackgroundColor),
    home:const Start());
}
void msg(BuildContext c,String s)=>ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(s)));
Future<T> retry<T>(Future<T> Function() f) async {
  for(var i=0;i<3;i++){try{return await f();}catch(e){final s=e.toString().toLowerCase();final dns=s.contains('failed host lookup')||s.contains('errno = 7')||s.contains('no address associated with hostname');if(!dns||i==2)rethrow;await Future.delayed(Duration(seconds:i+1));}}
  throw Exception('network');
}
class Start extends StatefulWidget {const Start({super.key}); @override State<Start> createState()=>_StartState();}
class _StartState extends State<Start>{
 bool loading=true;
 @override void initState(){super.initState();check();}
 Future<void> check()async{final u=db.auth.currentUser;if(u!=null){try{final p=await db.from('profiles').select('role,is_active').eq('id',u.id).single();if(!mounted)return;if(p['is_active']==true){go(p['role']);return;}}catch(_){}}
 if(mounted)setState(()=>loading=false);}
 void go(String role)=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>role=='driver'?const Driver():const Customer()));
 @override Widget build(BuildContext c)=>loading?const Scaffold(body:Center(child:CircularProgressIndicator())):const Login();
}
class Login extends StatefulWidget{const Login({super.key});@override State<Login> createState()=>_LoginState();}
class _LoginState extends State<Login>{
 final name=TextEditingController(),phone=TextEditingController(),email=TextEditingController(),pass=TextEditingController(),vehicle=TextEditingController(text:'توكتوك'),number=TextEditingController();
 bool register=false,busy=false,hide=true;String role='customer';
 @override void dispose(){for(final c in [name,phone,email,pass,vehicle,number]){c.dispose();}super.dispose();}
 Future<void> submit()async{
 if(email.text.trim().isEmpty||pass.text.length<6){msg(context,'أدخل البريد وكلمة مرور من 6 أحرف على الأقل');return;}
 if(register&&(name.text.trim().isEmpty||phone.text.trim().isEmpty)){msg(context,'أدخل الاسم ورقم الهاتف');return;}
 if(register&&role=='driver'&&(vehicle.text.trim().isEmpty||number.text.trim().isEmpty)){msg(context,'أدخل بيانات المركبة');return;}
 setState(()=>busy=true);
 try{
 if(register){final r=await retry(()=>db.auth.signUp(email:email.text.trim(),password:pass.text,data:{'full_name':name.text.trim(),'phone':phone.text.trim(),'role':role,'vehicle_type':vehicle.text.trim(),'vehicle_number':number.text.trim()}));
 if(!mounted)return;if(r.session==null){msg(context,'تم إنشاء الحساب. أكد بريدك الإلكتروني ثم سجل الدخول.');setState(()=>register=false);return;} await enter(r.user!.id);
 }else{await retry(()=>db.auth.signInWithPassword(email:email.text.trim(),password:pass.text));final u=db.auth.currentUser;if(u==null)throw Exception('تعذر تحديد الحساب');await enter(u.id);}
 }on AuthException catch(e){if(mounted){final m=e.message.toLowerCase();if(m.contains('already registered')||m.contains('already exists')){setState(()=>register=false);msg(context,'هذا البريد مسجل بالفعل. انتقل إلى تسجيل الدخول واستخدم كلمة المرور التي أنشأت بها الحساب.');}else if(m.contains('invalid login credentials')){msg(context,'بيانات الدخول غير صحيحة. تأكد من البريد وكلمة المرور، أو استخدم بريدًا جديدًا إذا كنت تنشئ حسابًا.');}else{msg(context,e.message);}}}catch(e){if(mounted)msg(context,'تعذر إتمام العملية: '+e.toString());}finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> enter(String id)async{final p=await db.from('profiles').select('role,is_active').eq('id',id).single();if(p['is_active']!=true){await db.auth.signOut();throw Exception('الحساب غير نشط');}if(!mounted)return;Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>p['role']=='driver'?const Driver():const Customer()));}
 Widget field(TextEditingController c,String label,{bool secret=false,TextInputType type=TextInputType.text})=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(controller:c,keyboardType:type,obscureText:secret&&hide,decoration:InputDecoration(labelText:label,suffixIcon:secret?IconButton(onPressed:()=>setState(()=>hide=!hide),icon:Icon(hide?Icons.visibility:Icons.visibility_off)):null)));
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('وصلني'),backgroundColor:appBrandColor,foregroundColor:Colors.white),body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(22),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:480),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 const Icon(Icons.electric_rickshaw,size:76,color:green),Text(register?'إنشاء حساب':'تسجيل الدخول',textAlign:TextAlign.center,style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold)),const SizedBox(height:20),
 if(register)...[SegmentedButton<String>(segments:const [ButtonSegment(value:'customer',label:Text('عميل')),ButtonSegment(value:'driver',label:Text('سائق'))],selected:{role},onSelectionChanged:(v)=>setState(()=>role=v.first)),const SizedBox(height:14),field(name,'الاسم بالكامل'),field(phone,'رقم الهاتف',type:TextInputType.phone)],
 field(email,'البريد الإلكتروني',type:TextInputType.emailAddress),field(pass,'كلمة المرور',secret:true),
 if(register&&role=='driver')... [field(vehicle,'نوع المركبة'),field(number,'رقم المركبة')],
 FilledButton(onPressed:busy?null:submit,style:FilledButton.styleFrom(backgroundColor:appBrandColor,padding:const EdgeInsets.all(16)),child:busy?const CircularProgressIndicator(color:Colors.white):Text(register?'إنشاء الحساب':'دخول')),
 TextButton(onPressed:busy?null:()=>setState(()=>register=!register),child:Text(register?'لديك حساب؟ تسجيل الدخول':'إنشاء حساب جديد'))
 ])))));
}
Future<void> logout(BuildContext c)async{await db.auth.signOut();if(!c.mounted)return;Navigator.pushAndRemoveUntil(c,MaterialPageRoute(builder:(_)=>const Login()),(_)=>false);}
String statusText(String s)=>{'requested':'بانتظار سائق','accepted':'تم قبول الرحلة','arrived':'السائق وصل','in_progress':'الرحلة جارية','completed':'مكتملة','cancelled':'ملغاة'}[s]??s;
String price(dynamic v)=>v==null?'بانتظار عرض السعر':(v as num).toStringAsFixed(2)+' جنيه';

class Customer extends StatefulWidget{const Customer({super.key});@override State<Customer> createState()=>_CustomerState();}
class _CustomerState extends State<Customer>{
 final from=TextEditingController(),to=TextEditingController();bool busy=false,locating=false;double? pickupLat,pickupLng;Timer? searchTimer;
 Stream<List<Map<String,dynamic>>> get feed=>db.from('trips').stream(primaryKey:['id']).eq('customer_id',db.auth.currentUser!.id).order('created_at',ascending:false);
 @override void initState(){super.initState();searchTimer=Timer.periodic(const Duration(seconds:15),(_)=>advanceSearches());}
 Future<void> advanceSearches()async{
  try{
   final rows=await db.from('trips').select('id').eq('customer_id',db.auth.currentUser!.id).eq('status','requested').eq('trip_type','city');
   for(final row in rows){await db.rpc('advance_wasalny_trip_search',params:{'p_trip_id':row['id']});}
  }catch(_){}
 }
 @override void dispose(){searchTimer?.cancel();from.dispose();to.dispose();super.dispose();}
 Future<void> choosePickupGps()async{
 setState(()=>locating=true);
 try{
  if(!await Geolocator.isLocationServiceEnabled())throw Exception('فعّل خدمة الموقع GPS في الهاتف');
  var permission=await Geolocator.checkPermission();
  if(permission==LocationPermission.denied)permission=await Geolocator.requestPermission();
  if(permission==LocationPermission.denied||permission==LocationPermission.deniedForever)throw Exception('اسمح للتطبيق بالوصول إلى موقعك من إعدادات الهاتف');
  final pos=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high));
  if(!mounted)return;
  setState((){pickupLat=pos.latitude;pickupLng=pos.longitude;});
  from.text='موقعي الحالي';
  msg(context,'تم تحديد موقع الانطلاق من GPS');
 }catch(e){if(mounted)msg(context,'تعذر تحديد الموقع: '+e.toString());}
 finally{if(mounted)setState(()=>locating=false);}
 }
 Future<void> create(String type)async{
 if(from.text.trim().isEmpty||to.text.trim().isEmpty){msg(context,'أدخل مكان الانطلاق والوجهة');return;}
 setState(()=>busy=true);
 try{
  dynamic tripId;
  if(type=='city'){
   tripId=await db.rpc('create_wasalny_trip',params:{'p_pickup_address':from.text.trim(),'p_destination_address':to.text.trim(),'p_distance_km':null});
  }else{
   tripId=await db.rpc('create_outside_wasalny_trip',params:{'p_pickup_address':from.text.trim(),'p_destination_address':to.text.trim(),'p_distance_km':null});
  }
  String? locationWarning;
  if(pickupLat!=null&&pickupLng!=null){
   try{await db.rpc('set_wasalny_trip_pickup_location',params:{'p_trip_id':tripId.toString(),'p_latitude':pickupLat,'p_longitude':pickupLng});}
   catch(e){locationWarning='تم إنشاء الرحلة لكن تعذر حفظ إحداثيات GPS: $e';}
  }
  if(!mounted)return;
  from.clear();to.clear();pickupLat=null;pickupLng=null;
  Navigator.pop(context);
  msg(context,locationWarning??(type=='city'?'تم إرسال طلب الرحلة':'تم نشر الرحلة لاستقبال عروض السائقين'));
 }catch(e){if(mounted)msg(context,'تعذر إنشاء الرحلة: '+e.toString());}
 finally{if(mounted)setState(()=>busy=false);}
 }
 void newTrip()=>showModalBottomSheet(context:context,isScrollControlled:true,useSafeArea:true,builder:(ctx)=>Padding(padding:EdgeInsets.fromLTRB(18,20,18,MediaQuery.of(ctx).viewInsets.bottom+18),child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 const Text('طلب رحلة',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(height:14),
 Row(children:[
  Expanded(child:TextField(controller:from,onChanged:(v){if(pickupLat!=null)setState((){pickupLat=null;pickupLng=null;});},decoration:const InputDecoration(labelText:'مكان الانطلاق أو علامة مميزة'))),
  const SizedBox(width:8),
  IconButton(tooltip:'تحديد موقعي الحالي',onPressed:locating?null:choosePickupGps,icon:locating?const SizedBox(width:22,height:22,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.my_location,color:green,size:28))
 ]),
 if(pickupLat!=null&&pickupLng!=null)const Text('تم تحديد موقع الانطلاق عبر GPS',style:TextStyle(color:green,fontSize:12)),
 const SizedBox(height:10),
 TextField(controller:to,decoration:const InputDecoration(labelText:'الوجهة')),const SizedBox(height:10),
 FilledButton(onPressed:busy?null:()=>create('city'),style:FilledButton.styleFrom(backgroundColor:appBrandColor),child:const Text('رحلة داخل المدينة - 15 جنيه ثابت')),
 OutlinedButton(onPressed:busy?null:()=>create('outside'),child:const Text('رحلة خارج المدينة')),
 const Text('داخل المدينة: 15 جنيهًا للرحلة. خارج المدينة: السائق يحدد السعر وأنت تختار العرض المناسب.',textAlign:TextAlign.center)
 ]))));
 Future<void> acceptOffer(String id)async{try{await db.rpc('accept_wasalny_trip_offer',params:{'p_offer_id':id});if(mounted)msg(context,'تم قبول عرض السائق');}catch(e){if(mounted)msg(context,'تعذر قبول العرض: '+e.toString());}}
 Future<Map<String,dynamic>?> driverDetails(String tripId)async{
   final result=await db.rpc('get_trip_driver_public_details',params:{'p_trip_id':tripId});
   if(result is List && result.isNotEmpty)return Map<String,dynamic>.from(result.first as Map);
   return null;
 }
 Widget assignedDriver(String tripId)=>FutureBuilder<Map<String,dynamic>?>(
   future:driverDetails(tripId),
   builder:(c,s){
     if(s.connectionState==ConnectionState.waiting)return const Padding(padding:EdgeInsets.symmetric(vertical:8),child:LinearProgressIndicator());
     if(s.hasError||!s.hasData||s.data==null)return const Text('بيانات السائق غير متاحة حاليًا');
     final d=s.data!;
     final path=d['profile_photo_path']?.toString();
     final photoUrl=path==null||path.isEmpty?null:db.storage.from('driver-avatars').getPublicUrl(path);
     return Container(
       margin:const EdgeInsets.only(top:12),
       padding:const EdgeInsets.all(12),
       decoration:BoxDecoration(color:green.withOpacity(.08),borderRadius:BorderRadius.circular(12)),
       child:Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
         ClipOval(
           child:photoUrl==null
             ?Container(width:58,height:58,color:Colors.black12,child:const Icon(Icons.person,size:34))
             :Image.network(photoUrl,width:58,height:58,fit:BoxFit.cover,errorBuilder:(c,e,s)=>Container(width:58,height:58,color:Colors.black12,child:const Icon(Icons.person,size:34))),
         ),
         const SizedBox(width:12),
         Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
           Text(d['driver_name']?.toString().isNotEmpty==true?d['driver_name'].toString():'السائق',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),
           if((d['driver_phone']??'').toString().isNotEmpty)Text('الهاتف: ${d['driver_phone']}'),
           Text('المركبة: ${d['vehicle_type']??'—'}'),
           Text('رقم المركبة: ${d['vehicle_number']??'—'}',style:const TextStyle(fontWeight:FontWeight.w600)),
         ])),
       ]),
     );
   });
 Widget liveMap(Map<String,dynamic> t){
  final lat=(t['pickup_lat'] as num?)?.toDouble();
  final lng=(t['pickup_lng'] as num?)?.toDouble();
  if(lat==null||lng==null)return const Text('لم يتم حفظ إحداثيات نقطة الانطلاق لهذه الرحلة');
  return StreamBuilder<List<Map<String,dynamic>>>(
   stream:db.from('trip_driver_locations').stream(primaryKey:['trip_id']).eq('trip_id',t['id']),
   builder:(context,snapshot){
    final markers=<Marker>[
     Marker(point:LatLng(lat,lng),width:46,height:46,child:const Icon(Icons.person_pin_circle,color:Colors.green,size:42)),
     if(snapshot.hasData&&snapshot.data!.isNotEmpty)
      Marker(point:LatLng((snapshot.data!.first['latitude'] as num).toDouble(),(snapshot.data!.first['longitude'] as num).toDouble()),width:46,height:46,child:const Icon(Icons.electric_rickshaw,color:Colors.red,size:38)),
    ];
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     const SizedBox(height:10),
     const Text('موقع السائق المباشر',style:TextStyle(fontWeight:FontWeight.bold)),
     SizedBox(height:220,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:FlutterMap(
      options:MapOptions(initialCenter:snapshot.hasData&&snapshot.data!.isNotEmpty?LatLng((snapshot.data!.first['latitude'] as num).toDouble(),(snapshot.data!.first['longitude'] as num).toDouble()):LatLng(lat,lng),initialZoom:14),
      children:[
       TileLayer(urlTemplate:'https://tile.openstreetmap.org/{z}/{x}/{y}.png',userAgentPackageName:'com.wasalny.customer'),
       MarkerLayer(markers:markers),
      ],
     ))),
     const Align(alignment:Alignment.centerRight,child:Text('© OpenStreetMap contributors',style:TextStyle(fontSize:10,color:Colors.black54))),
     if(!snapshot.hasData||snapshot.data!.isEmpty)const Text('في انتظار أول تحديث لموقع السائق...')
    ]);
   });
 }
 Widget trip(Map<String,dynamic> t)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Row(children:[Expanded(child:Text(t['trip_type']=='outside'?'رحلة خارج المدينة':'رحلة داخل المدينة',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:17))),Chip(label:Text(statusText(t['status'])))]),
 Text('من: '+t['pickup_address']),Text('إلى: '+t['destination_address']),Text('السعر: '+price(t['fare']),style:const TextStyle(color:green,fontWeight:FontWeight.bold)),
 if(t['trip_type']=='city'&&t['status']=='requested'&&t['pickup_lat']!=null&&t['pickup_lng']!=null)Padding(padding:const EdgeInsets.only(top:6),child:Text('نبحث عن سائق في نطاق ${t['search_radius_m']??100} متر${(t['search_radius_m']??100)>=2000?' - وصلنا لأقصى نطاق بحث':''}',style:const TextStyle(color:green,fontWeight:FontWeight.w600))),
 if(t['trip_type']=='outside'&&t['status']=='requested')
   StreamBuilder<List<Map<String,dynamic>>>(
     stream:db.from('trip_offers').stream(primaryKey:['id']).eq('trip_id',t['id']).order('proposed_fare'),
     builder:(c,s){
       if(!s.hasData)return const LinearProgressIndicator();
       final offers=s.data!.where((o)=>o['status']=='pending').toList();
       if(offers.isEmpty)return const Text('لم تصل عروض بعد');
       return Column(children:offers.map<Widget>((o)=>ListTile(
         contentPadding:EdgeInsets.zero,
         title:Text(price(o['proposed_fare'])),
         subtitle:const Text('عرض من سائق معتمد'),
         trailing:TextButton(onPressed:()=>acceptOffer(o['id'].toString()),child:const Text('قبول')),
       )).toList());
     }),
 if(t['status']=='requested')TextButton(onPressed:()async{try{await db.rpc('cancel_wasalny_trip',params:{'p_trip_id':t['id']});}catch(e){if(mounted)msg(context,e.toString());}},child:const Text('إلغاء الرحلة')),
 if(t['driver_id']!=null)assignedDriver(t['id'].toString()),
 if(t['driver_id']!=null&&['accepted','arrived','in_progress'].contains(t['status']))liveMap(t)
 ])));
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('وصلني - العميل'),backgroundColor:appBrandColor,foregroundColor:Colors.white,actions:[IconButton(onPressed:()=>logout(c),icon:const Icon(Icons.logout))]),floatingActionButton:FloatingActionButton.extended(onPressed:newTrip,backgroundColor:appBrandColor,foregroundColor:Colors.white,icon:const Icon(Icons.add_road),label:const Text('اطلب رحلة')),body:StreamBuilder<List<Map<String,dynamic>>>(stream:feed,builder:(c,s){if(s.hasError)return const Center(child:Text('تعذر تحميل الرحلات. تحقق من الإنترنت.'));if(!s.hasData)return const Center(child:CircularProgressIndicator());if(s.data!.isEmpty)return const Center(child:Text('لا توجد رحلات بعد. اضغط اطلب رحلة.'));return ListView(padding:const EdgeInsets.fromLTRB(12,12,12,90),children:[const Text('رحلاتي',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),...s.data!.map(trip)]);}));
}

class Driver extends StatefulWidget{const Driver({super.key});@override State<Driver> createState()=>_DriverState();}
class _DriverState extends State<Driver>{
 String approval='pending';bool checking=true;StreamSubscription<Position>? locationSubscription;Timer? presenceHeartbeat;Timer? alertSettingsTimer;
 final AudioPlayer alertPlayer=AudioPlayer();
 bool alertSoundEnabled=true;String? alertSoundUrl;bool _initialAvailableLoaded=false;
 final Set<String> _knownAvailableTripIds=<String>{};
 Stream<List<Map<String,dynamic>>> get available=>db.from('trips').stream(primaryKey:['id']).eq('status','requested').order('created_at');
 @override void initState(){super.initState();loadAlertSettings();alertSettingsTimer=Timer.periodic(const Duration(minutes:1),(_)=>loadAlertSettings());refresh();}
 @override void dispose(){locationSubscription?.cancel();presenceHeartbeat?.cancel();alertSettingsTimer?.cancel();alertPlayer.dispose();super.dispose();}
 Future<void> loadAlertSettings()async{
  try{
   final row=await db.from('app_settings').select('trip_alert_sound_path,trip_alert_sound_enabled').eq('id',1).maybeSingle();
   if(row==null)return;
   final path=row['trip_alert_sound_path']?.toString();
   if(!mounted)return;
   setState((){alertSoundEnabled=row['trip_alert_sound_enabled']==true;alertSoundUrl=path==null||path.isEmpty?null:db.storage.from('trip-alert-sounds').getPublicUrl(path);});
  }catch(_){}
 }
 void _processAvailableTrips(List<Map<String,dynamic>> rows){
  final ids=rows.map((r)=>r['id'].toString()).toSet();
  if(!_initialAvailableLoaded){_knownAvailableTripIds.addAll(ids);_initialAvailableLoaded=true;return;}
  final hasNew=ids.any((id)=>!_knownAvailableTripIds.contains(id));
  _knownAvailableTripIds.addAll(ids);
  if(hasNew&&alertSoundEnabled&&alertSoundUrl!=null){_playTripAlert();}
 }
 Future<void> _playTripAlert()async{
  final url=alertSoundUrl;if(!alertSoundEnabled||url==null||url.isEmpty)return;
  try{await alertPlayer.stop();await alertPlayer.play(UrlSource(url),volume:1.0);}catch(_){}
 }
 Future<void> _publishLocation(Position position)async{
  final userId=db.auth.currentUser?.id;
  if(userId==null)return;
  try{
   await db.from('driver_presence').upsert({
    'driver_id':userId,
    'latitude':position.latitude,
    'longitude':position.longitude,
    'accuracy_m':position.accuracy,
    'updated_at':DateTime.now().toUtc().toIso8601String()
   },onConflict:'driver_id');
   final active=await db.from('trips').select('id').eq('driver_id',userId).inFilter('status',['accepted','arrived','in_progress']).limit(1);
   if(active is List&&active.isNotEmpty){
    await db.from('trip_driver_locations').upsert({
     'trip_id':active.first['id'],
     'driver_id':userId,
     'latitude':position.latitude,
     'longitude':position.longitude,
     'accuracy_m':position.accuracy,
     'heading':position.heading,
     'updated_at':DateTime.now().toUtc().toIso8601String()
    },onConflict:'trip_id');
   }
  }catch(_){}
 }
 Future<void> refresh()async{
  try{
   final d=await db.from('drivers').select('approval_status,national_id_front_path,national_id_back_path,profile_photo_path').eq('id',db.auth.currentUser!.id).maybeSingle();
   if(!mounted)return;
   final hasDocs=d?['national_id_front_path']!=null&&d?['national_id_back_path']!=null&&d?['profile_photo_path']!=null;
   final status=d?['approval_status']??'pending';
   final next=status=='approved'&&!hasDocs?'pending':status;
   setState((){approval=next;checking=false;});
   if(next=='approved')_startLocationTracking();
   else{await locationSubscription?.cancel();locationSubscription=null;presenceHeartbeat?.cancel();presenceHeartbeat=null;}
  }catch(_){if(mounted)setState(()=>checking=false);}
 }
 Future<void> _startLocationTracking()async{
  if(locationSubscription!=null)return;
  try{
   final userId=db.auth.currentUser?.id;
   if(userId==null)return;
   if(!await Geolocator.isLocationServiceEnabled()){if(mounted)msg(context,'فعّل GPS حتى تظهر لك الرحلات القريبة ويتمكن العميل من تتبعك أثناء الرحلة');return;}
   var permission=await Geolocator.checkPermission();
   if(permission==LocationPermission.denied)permission=await Geolocator.requestPermission();
   if(permission==LocationPermission.denied||permission==LocationPermission.deniedForever){if(mounted)msg(context,'اسمح للتطبيق بالوصول إلى الموقع لتفعيل تتبع الرحلات');return;}
   locationSubscription=Geolocator.getPositionStream(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high,distanceFilter:10)).listen(_publishLocation);
   presenceHeartbeat??=Timer.periodic(const Duration(seconds:45),(_)async{
    try{
     final position=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high));
     await _publishLocation(position);
    }catch(_){}
   });
   final initial=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high));
   await _publishLocation(initial);
  }catch(e){if(mounted)msg(context,'تعذر تشغيل تتبع الموقع: $e');}
 }
 Future<void> accept(String id)async{try{await db.rpc('accept_wasalny_trip',params:{'p_trip_id':id});_startLocationTracking();if(mounted)msg(context,'تم قبول الرحلة');}catch(e){if(mounted)msg(context,'تعذر قبول الرحلة: '+e.toString());}}
 Future<void> offer(String id)async{final ctl=TextEditingController();final v=await showDialog<double>(context:context,builder:(c)=>AlertDialog(title:const Text('حدد سعرك'),content:TextField(controller:ctl,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'السعر بالجنيه (الحد الأدنى 15)')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,double.tryParse(ctl.text.replaceAll(',','.'))),child:const Text('إرسال'))]));ctl.dispose();if(v==null)return;try{await db.rpc('create_wasalny_trip_offer',params:{'p_trip_id':id,'p_proposed_fare':v});if(mounted)msg(context,'تم إرسال العرض للعميل');}catch(e){if(mounted)msg(context,'تعذر إرسال العرض: '+e.toString());}}
 Future<void> change(String id,String next)async{try{await db.rpc('update_wasalny_trip_status',params:{'p_trip_id':id,'p_new_status':next});_startLocationTracking();if(mounted)msg(context,'تم تحديث حالة الرحلة');}catch(e){if(mounted)msg(context,e.toString());}}
 Widget card(Map<String,dynamic> t)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t['trip_type']=='outside'?'رحلة خارج المدينة':'رحلة داخل المدينة',style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold)),Text('من: '+t['pickup_address']),Text('إلى: '+t['destination_address']),if(t['trip_type']=='outside')OutlinedButton(onPressed:()=>offer(t['id'].toString()),child:const Text('تقديم عرض سعر'))else FilledButton(onPressed:()=>accept(t['id'].toString()),style:FilledButton.styleFrom(backgroundColor:appBrandColor),child:const Text('قبول الرحلة'))])));
 Widget pickupMap(Map<String,dynamic> t){
  final lat=(t['pickup_lat'] as num?)?.toDouble();
  final lng=(t['pickup_lng'] as num?)?.toDouble();
  if(lat==null||lng==null)return const Text('لم يحدد العميل موقعه عبر GPS؛ استخدم عنوان الانطلاق المكتوب.');
  return Padding(padding:const EdgeInsets.only(top:10),child:SizedBox(height:190,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:FlutterMap(
   options:MapOptions(initialCenter:LatLng(lat,lng),initialZoom:15),
   children:[
    TileLayer(urlTemplate:'https://tile.openstreetmap.org/{z}/{x}/{y}.png',userAgentPackageName:'com.wasalny.customer'),
    MarkerLayer(markers:[Marker(point:LatLng(lat,lng),width:48,height:48,child:const Icon(Icons.location_on,color:Colors.red,size:42))]),
   ],
  ))));
 }
 Widget mine()=>StreamBuilder<List<Map<String,dynamic>>>(
   stream:db.from('trips').stream(primaryKey:['id']).eq('driver_id',db.auth.currentUser!.id).order('created_at',ascending:false),
   builder:(c,s){
     if(!s.hasData)return const Center(child:CircularProgressIndicator());
     if(s.data!.isEmpty)return const Center(child:Text('لم تقبل أي رحلة بعد'));
     return ListView(padding:const EdgeInsets.all(12),children:s.data!.map<Widget>((t){
       final st=t['status'] as String;
       final String? next=st=='accepted'?'arrived':st=='arrived'?'in_progress':st=='in_progress'?'completed':null;
       final label=next=='arrived'?'وصلت للعميل':next=='in_progress'?'بدء الرحلة':next=='completed'?'إنهاء الرحلة':null;
       return Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(
         crossAxisAlignment:CrossAxisAlignment.start,
         children:[
           Text('${t['pickup_address']} ← ${t['destination_address']}',style:const TextStyle(fontWeight:FontWeight.bold)),
           Text('الحالة: '+statusText(st)),
           if(st=='accepted'||st=='arrived'||st=='in_progress')pickupMap(t),
           Text('السعر: '+price(t['fare'])),
           if(label!=null)FilledButton(onPressed:()=>change(t['id'].toString(),next!),child:Text(label)),
         ],
       )));
     }).toList());
   });
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('وصلني - السائق'),backgroundColor:appBrandColor,foregroundColor:Colors.white,actions:[IconButton(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const DriverWalletPage())),icon:const Icon(Icons.account_balance_wallet)),IconButton(onPressed:refresh,icon:const Icon(Icons.refresh)),IconButton(onPressed:()=>logout(c),icon:const Icon(Icons.logout))]),body:checking?const Center(child:CircularProgressIndicator()):approval!='approved'?Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
 const Icon(Icons.pending_actions,size:70,color:green),
 Text(approval=='rejected'?'تم رفض الحساب. يمكنك إعادة إرسال مستندات التوثيق للمراجعة.':'أكمل توثيق حسابك برفع صورة البطاقة من الوجهين وصورتك الشخصية. لن تظهر الرحلات قبل مراجعة الإدارة.',textAlign:TextAlign.center),
 const SizedBox(height:14),
 FilledButton.icon(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const DriverVerificationPage())).then((_)=>refresh()),icon:const Icon(Icons.verified_user),label:const Text('استكمال توثيق الحساب')),
 OutlinedButton(onPressed:refresh,child:const Text('تحديث الحالة'))
]))):DefaultTabController(length:2,child:Column(children:[const TabBar(labelColor:green,tabs:[Tab(text:'الطلبات المتاحة'),Tab(text:'رحلاتي')]),Expanded(child:TabBarView(children:[StreamBuilder<List<Map<String,dynamic>>>(stream:available,builder:(c,s){if(s.hasData)_processAvailableTrips(s.data!);if(s.hasError)return const Center(child:Text('تعذر تحميل الطلبات'));if(!s.hasData)return const Center(child:CircularProgressIndicator());if(s.data!.isEmpty)return const Center(child:Text('لا توجد طلبات متاحة'));return ListView(padding:const EdgeInsets.all(12),children:s.data!.map(card).toList());}),mine()]))])));
}


class DriverWalletPage extends StatelessWidget {
  const DriverWalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = db.auth.currentUser!.id;
    return Scaffold(
      appBar: AppBar(title: const Text('محفظتي'), backgroundColor: green, foregroundColor: Colors.white),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: db.from('wallets').stream(primaryKey: ['user_id']).eq('user_id', userId),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('تعذر تحميل المحفظة.'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final rows = snapshot.data!;
          final wallet = rows.isEmpty ? null : rows.first;
          final balance = (wallet?['balance'] as num?)?.toDouble() ?? 0;
          final reserved = (wallet?['reserved_balance'] as num?)?.toDouble() ?? 0;
          final availableBalance = balance - reserved;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('الرصيد الإجمالي'),
                  const SizedBox(height: 8),
                  Text(balance.toStringAsFixed(2) + ' جنيه',
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: green)),
                  const Divider(height: 28),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('المتاح للاستخدام'),
                    Text(availableBalance.toStringAsFixed(2) + ' جنيه'),
                  ]),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('محجوز لرحلات مقبولة'),
                    Text(reserved.toStringAsFixed(2) + ' جنيه'),
                  ]),
                ]),
              )),
              Card(child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const Text('تُحجز عمولة الرحلة عند قبولها وتُخصم بعد اكتمالها. إذا لم يكفِ الرصيد المتاح فلن تتمكن من قبول رحلة جديدة.'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletTopupPage())),
                    icon: const Icon(Icons.add_card),
                    label: const Text('شحن المحفظة'),
                    style: FilledButton.styleFrom(backgroundColor: green),
                  ),
                ]),
              )),
              const SizedBox(height: 18),
              const Text('سجل العمليات', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: db.from('wallet_transactions').stream(primaryKey: ['id'])
                  .eq('user_id', userId).order('created_at', ascending: false),
                builder: (context, txSnapshot) {
                  if (txSnapshot.hasError) return const Text('تعذر تحميل سجل العمليات.');
                  if (!txSnapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final txs = txSnapshot.data!;
                  if (txs.isEmpty) return const Card(child: Padding(
                    padding: EdgeInsets.all(16), child: Text('لا توجد عمليات مالية حتى الآن.')));
                  return Column(children: txs.map((tx) {
                    final credit = tx['transaction_type'] == 'credit';
                    final amount = (tx['amount'] as num).toDouble();
                    return Card(child: ListTile(
                      leading: Icon(credit ? Icons.add_circle : Icons.remove_circle,
                        color: credit ? Colors.green : Colors.red),
                      title: Text(credit ? 'شحن المحفظة' : 'عمولة رحلة'),
                      subtitle: Text(tx['description']?.toString() ?? ''),
                      trailing: Text((credit ? '+' : '-') + amount.toStringAsFixed(2) + ' ج',
                        style: TextStyle(fontWeight: FontWeight.bold,
                          color: credit ? Colors.green : Colors.red)),
                    ));
                  }).toList());
                },
              ),
            ],
          );
        },
      ),
    );
  }
}


class WalletTopupPage extends StatefulWidget {
  const WalletTopupPage({super.key});
  @override
  State<WalletTopupPage> createState() => _WalletTopupPageState();
}

class _WalletTopupPageState extends State<WalletTopupPage> {
  final amount = TextEditingController();
  final reference = TextEditingController();
  final picker = ImagePicker();
  String method = 'vodafone_cash';
  XFile? proof;
  Map<String, dynamic>? settings;
  bool loading = true;
  bool sending = false;

  @override
  void initState() { super.initState(); loadSettings(); }
  @override
  void dispose() { amount.dispose(); reference.dispose(); super.dispose(); }

  Future<void> loadSettings() async {
    try {
      final row = await db.from('wallet_topup_settings')
          .select('vodafone_cash_number,instapay_address,instructions')
          .eq('id', true).single();
      if (mounted) setState(() { settings = row; loading = false; });
    } catch (e) {
      if (mounted) setState(() { loading = false; });
    }
  }

  Future<void> chooseProof() async {
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 82, maxWidth: 1600);
    if (file != null && mounted) setState(() => proof = file);
  }

  Future<void> submit() async {
    final value = double.tryParse(amount.text.trim().replaceAll(',', '.'));
    if (value == null || value <= 0 || value > 100000) { msg(context, 'أدخل مبلغًا صحيحًا.'); return; }
    if (reference.text.trim().length < 3) { msg(context, 'أدخل الرقم المرجعي للتحويل.'); return; }
    if (proof == null) { msg(context, 'ارفق صورة إثبات التحويل أولًا.'); return; }
    setState(() => sending = true);
    final userId = db.auth.currentUser!.id;
    final ext = proof!.name.contains('.') ? proof!.name.split('.').last.toLowerCase() : 'jpg';
    final path = '$userId/${DateTime.now().microsecondsSinceEpoch}.$ext';
    try {
      final bytes = await proof!.readAsBytes();
      await db.storage.from('wallet-topup-proofs').uploadBinary(
        path, bytes,
        fileOptions: FileOptions(contentType: proof!.mimeType ?? 'image/jpeg', upsert: false),
      );
      try {
        await db.from('wallet_topup_requests').insert({
          'user_id': userId,
          'amount': value,
          'payment_method': method,
          'sender_reference': reference.text.trim(),
          'proof_path': path,
        });
      } catch (e) {
        await db.storage.from('wallet-topup-proofs').remove([path]);
        rethrow;
      }
      if (!mounted) return;
      amount.clear(); reference.clear();
      setState(() { proof = null; sending = false; });
      msg(context, 'تم إرسال طلب الشحن. سيُضاف الرصيد بعد مراجعة الإدارة.');
    } catch (e) {
      if (mounted) { setState(() => sending = false); msg(context, 'تعذر إرسال الطلب: $e'); }
    }
  }

  @override
  Widget build(BuildContext context) {
    final number = method == 'vodafone_cash'
        ? (settings?['vodafone_cash_number']?.toString() ?? '')
        : (settings?['instapay_address']?.toString() ?? '');
    return Scaffold(
      appBar: AppBar(title: const Text('شحن المحفظة'), backgroundColor: green, foregroundColor: Colors.white),
      body: loading ? const Center(child: CircularProgressIndicator()) : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('بيانات التحويل', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: method,
                decoration: const InputDecoration(labelText: 'وسيلة الدفع'),
                items: const [
                  DropdownMenuItem(value: 'vodafone_cash', child: Text('فودافون كاش')),
                  DropdownMenuItem(value: 'instapay', child: Text('إنستا باي')),
                ],
                onChanged: sending ? null : (v) => setState(() => method = v ?? 'vodafone_cash'),
              ),
              const SizedBox(height: 12),
              SelectableText(number.isEmpty ? 'لم يضف المدير بيانات هذه الوسيلة بعد.' : number,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: green)),
              if ((settings?['instructions']?.toString() ?? '').isNotEmpty)
                Padding(padding: const EdgeInsets.only(top: 10), child: Text(settings!['instructions'].toString())),
              const SizedBox(height: 8),
              const Text('حوّل المبلغ إلى البيانات أعلاه، ثم ارفع صورة الإيصال. لا يتم إضافة الرصيد تلقائيًا بمجرد رفع الصورة.'),
            ],
          ))),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'مبلغ الشحن بالجنيه')),
              const SizedBox(height: 10),
              TextField(controller: reference, decoration: const InputDecoration(labelText: 'الرقم المرجعي للتحويل')),
              const SizedBox(height: 12),
              OutlinedButton.icon(onPressed: sending ? null : chooseProof,
                icon: const Icon(Icons.image), label: Text(proof == null ? 'اختيار صورة التحويل' : 'تم اختيار: ${proof!.name}')),
              const SizedBox(height: 12),
              FilledButton(onPressed: sending ? null : submit,
                style: FilledButton.styleFrom(backgroundColor: green),
                child: sending ? const CircularProgressIndicator(color: Colors.white) : const Text('إرسال طلب الشحن')),
            ],
          ))),
          const SizedBox(height: 12),
          const Text('طلباتي السابقة', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: db.from('wallet_topup_requests').stream(primaryKey: ['id'])
              .eq('user_id', db.auth.currentUser!.id).order('created_at', ascending: false),
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Text('تعذر تحميل طلبات الشحن.');
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              if (snapshot.data!.isEmpty) return const Text('لا توجد طلبات سابقة.');
              return Column(children: snapshot.data!.map((r) {
                final status = r['status']?.toString() ?? 'pending';
                final label = status == 'approved' ? 'تمت الموافقة' : status == 'rejected' ? 'مرفوض' : 'قيد المراجعة';
                return Card(child: ListTile(
                  title: Text('${(r['amount'] as num).toStringAsFixed(2)} جنيه — $label'),
                  subtitle: Text('${r['payment_method'] == 'instapay' ? 'إنستا باي' : 'فودافون كاش'} · ${r['admin_note'] ?? ''}'),
                ));
              }).toList());
            },
          ),
        ],
      ),
    );
  }
}


class DriverVerificationPage extends StatefulWidget {
  const DriverVerificationPage({super.key});
  @override
  State<DriverVerificationPage> createState() => _DriverVerificationPageState();
}

class _DriverVerificationPageState extends State<DriverVerificationPage> {
  final picker = ImagePicker();
  XFile? front;
  XFile? back;
  XFile? photo;
  bool busy = false;

  Future<XFile?> chooseImage() async => picker.pickImage(
    source: ImageSource.gallery, imageQuality: 82, maxWidth: 1600);

  Future<void> pick(String kind) async {
    final file = await chooseImage();
    if (file == null || !mounted) return;
    setState(() {
      if (kind == 'front') front = file;
      if (kind == 'back') back = file;
      if (kind == 'photo') photo = file;
    });
  }

  String extensionOf(XFile file) {
    final ext = file.name.contains('.') ? file.name.split('.').last.toLowerCase() : 'jpg';
    return ['jpg','jpeg','png','webp'].contains(ext) ? ext : 'jpg';
  }

  Future<String> upload(XFile file, String bucket, String label, String userId) async {
    final path = '$userId/${DateTime.now().microsecondsSinceEpoch}_$label.${extensionOf(file)}';
    await db.storage.from(bucket).uploadBinary(
      path, await file.readAsBytes(),
      fileOptions: FileOptions(contentType: file.mimeType ?? 'image/jpeg', upsert: false),
    );
    return path;
  }

  Future<void> submit() async {
    if (front == null || back == null || photo == null) {
      msg(context, 'يجب اختيار صور البطاقة من الأمام والخلف والصورة الشخصية.');
      return;
    }
    setState(() => busy = true);
    final userId = db.auth.currentUser!.id;
    final uploaded = <MapEntry<String,String>>[];
    try {
      final frontPath = await upload(front!, 'driver-verification-documents', 'national_id_front', userId);
      uploaded.add(MapEntry('driver-verification-documents', frontPath));
      final backPath = await upload(back!, 'driver-verification-documents', 'national_id_back', userId);
      uploaded.add(MapEntry('driver-verification-documents', backPath));
      final photoPath = await upload(photo!, 'driver-avatars', 'profile_photo', userId);
      uploaded.add(MapEntry('driver-avatars', photoPath));
      await db.rpc('submit_driver_verification', params: {
        'p_national_id_front_path': frontPath,
        'p_national_id_back_path': backPath,
        'p_profile_photo_path': photoPath,
      });
      if (!mounted) return;
      msg(context, 'تم إرسال مستنداتك بنجاح. ستراجع الإدارة الطلب قبل تفعيل الحساب.');
      Navigator.pop(context, true);
    } catch (e) {
      for (final item in uploaded) {
        try { await db.storage.from(item.key).remove([item.value]); } catch (_) {}
      }
      if (mounted) msg(context, 'تعذر إرسال المستندات: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget imageChoice(String title, XFile? file, VoidCallback onTap) => Card(
    child: ListTile(
      leading: const Icon(Icons.image, color: green),
      title: Text(title),
      subtitle: Text(file?.name ?? 'لم يتم اختيار صورة'),
      trailing: OutlinedButton(onPressed: busy ? null : onTap, child: const Text('اختيار')),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('توثيق حساب السائق'), backgroundColor: green, foregroundColor: Colors.white),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('لإكمال تسجيل السائق، ارفع صورًا واضحة للبطاقة الشخصية من الوجهين وصورة شخصية حديثة.', style: TextStyle(fontSize: 16)),
        const SizedBox(height: 12),
        imageChoice('البطاقة الشخصية — الوجه الأمامي', front, () => pick('front')),
        imageChoice('البطاقة الشخصية — الوجه الخلفي', back, () => pick('back')),
        imageChoice('الصورة الشخصية للسائق', photo, () => pick('photo')),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: busy ? null : submit,
          style: FilledButton.styleFrom(backgroundColor: green, padding: const EdgeInsets.all(15)),
          child: busy ? const CircularProgressIndicator(color: Colors.white) : const Text('إرسال للمراجعة'),
        ),
        const SizedBox(height: 8),
        const Text('صور البطاقة محفوظة في مساحة خاصة ولا تظهر للعملاء.'),
      ],
    ),
  );
}
).hasMatch(raw)) return fallback;
  return Color(int.parse('FF$raw', radix: 16));
}

void msg(BuildContext c,String s)=>ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(s)));
Future<T> retry<T>(Future<T> Function() f) async {
  for(var i=0;i<3;i++){try{return await f();}catch(e){final s=e.toString().toLowerCase();final dns=s.contains('failed host lookup')||s.contains('errno = 7')||s.contains('no address associated with hostname');if(!dns||i==2)rethrow;await Future.delayed(Duration(seconds:i+1));}}
  throw Exception('network');
}
class Start extends StatefulWidget {const Start({super.key}); @override State<Start> createState()=>_StartState();}
class _StartState extends State<Start>{
 bool loading=true;
 @override void initState(){super.initState();check();}
 Future<void> check()async{final u=db.auth.currentUser;if(u!=null){try{final p=await db.from('profiles').select('role,is_active').eq('id',u.id).single();if(!mounted)return;if(p['is_active']==true){go(p['role']);return;}}catch(_){}}
 if(mounted)setState(()=>loading=false);}
 void go(String role)=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>role=='driver'?const Driver():const Customer()));
 @override Widget build(BuildContext c)=>loading?const Scaffold(body:Center(child:CircularProgressIndicator())):const Login();
}
class Login extends StatefulWidget{const Login({super.key});@override State<Login> createState()=>_LoginState();}
class _LoginState extends State<Login>{
 final name=TextEditingController(),phone=TextEditingController(),email=TextEditingController(),pass=TextEditingController(),vehicle=TextEditingController(text:'توكتوك'),number=TextEditingController();
 bool register=false,busy=false,hide=true;String role='customer';
 @override void dispose(){for(final c in [name,phone,email,pass,vehicle,number]){c.dispose();}super.dispose();}
 Future<void> submit()async{
 if(email.text.trim().isEmpty||pass.text.length<6){msg(context,'أدخل البريد وكلمة مرور من 6 أحرف على الأقل');return;}
 if(register&&(name.text.trim().isEmpty||phone.text.trim().isEmpty)){msg(context,'أدخل الاسم ورقم الهاتف');return;}
 if(register&&role=='driver'&&(vehicle.text.trim().isEmpty||number.text.trim().isEmpty)){msg(context,'أدخل بيانات المركبة');return;}
 setState(()=>busy=true);
 try{
 if(register){final r=await retry(()=>db.auth.signUp(email:email.text.trim(),password:pass.text,data:{'full_name':name.text.trim(),'phone':phone.text.trim(),'role':role,'vehicle_type':vehicle.text.trim(),'vehicle_number':number.text.trim()}));
 if(!mounted)return;if(r.session==null){msg(context,'تم إنشاء الحساب. أكد بريدك الإلكتروني ثم سجل الدخول.');setState(()=>register=false);return;} await enter(r.user!.id);
 }else{await retry(()=>db.auth.signInWithPassword(email:email.text.trim(),password:pass.text));final u=db.auth.currentUser;if(u==null)throw Exception('تعذر تحديد الحساب');await enter(u.id);}
 }on AuthException catch(e){if(mounted){final m=e.message.toLowerCase();if(m.contains('already registered')||m.contains('already exists')){setState(()=>register=false);msg(context,'هذا البريد مسجل بالفعل. انتقل إلى تسجيل الدخول واستخدم كلمة المرور التي أنشأت بها الحساب.');}else if(m.contains('invalid login credentials')){msg(context,'بيانات الدخول غير صحيحة. تأكد من البريد وكلمة المرور، أو استخدم بريدًا جديدًا إذا كنت تنشئ حسابًا.');}else{msg(context,e.message);}}}catch(e){if(mounted)msg(context,'تعذر إتمام العملية: '+e.toString());}finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> enter(String id)async{final p=await db.from('profiles').select('role,is_active').eq('id',id).single();if(p['is_active']!=true){await db.auth.signOut();throw Exception('الحساب غير نشط');}if(!mounted)return;Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>p['role']=='driver'?const Driver():const Customer()));}
 Widget field(TextEditingController c,String label,{bool secret=false,TextInputType type=TextInputType.text})=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(controller:c,keyboardType:type,obscureText:secret&&hide,decoration:InputDecoration(labelText:label,suffixIcon:secret?IconButton(onPressed:()=>setState(()=>hide=!hide),icon:Icon(hide?Icons.visibility:Icons.visibility_off)):null)));
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text(appDisplayName),backgroundColor:appBrandColor,foregroundColor:Colors.white),body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(22),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:480),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 if(brandBannerUrl!=null)ClipRRect(borderRadius:BorderRadius.circular(14),child:Image.network(brandBannerUrl!,height:130,fit:BoxFit.cover,errorBuilder:(c,e,s)=>const SizedBox.shrink())),
 Center(child:brandLogoUrl==null?Icon(Icons.electric_rickshaw,size:76,color:appBrandColor):Image.network(brandLogoUrl!,width:110,height:90,fit:BoxFit.contain,errorBuilder:(c,e,s)=>Icon(Icons.electric_rickshaw,size:76,color:appBrandColor))),Text(register?'إنشاء حساب':'تسجيل الدخول',textAlign:TextAlign.center,style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold)),const SizedBox(height:20),
 if(register)...[SegmentedButton<String>(segments:const [ButtonSegment(value:'customer',label:Text('عميل')),ButtonSegment(value:'driver',label:Text('سائق'))],selected:{role},onSelectionChanged:(v)=>setState(()=>role=v.first)),const SizedBox(height:14),field(name,'الاسم بالكامل'),field(phone,'رقم الهاتف',type:TextInputType.phone)],
 field(email,'البريد الإلكتروني',type:TextInputType.emailAddress),field(pass,'كلمة المرور',secret:true),
 if(register&&role=='driver')... [field(vehicle,'نوع المركبة'),field(number,'رقم المركبة')],
 FilledButton(onPressed:busy?null:submit,style:FilledButton.styleFrom(backgroundColor:appBrandColor,padding:const EdgeInsets.all(16)),child:busy?const CircularProgressIndicator(color:Colors.white):Text(register?'إنشاء الحساب':'دخول')),
 TextButton(onPressed:busy?null:()=>setState(()=>register=!register),child:Text(register?'لديك حساب؟ تسجيل الدخول':'إنشاء حساب جديد'))
 ])))));
}
Future<void> logout(BuildContext c)async{await db.auth.signOut();if(!c.mounted)return;Navigator.pushAndRemoveUntil(c,MaterialPageRoute(builder:(_)=>const Login()),(_)=>false);}
String statusText(String s)=>{'requested':'بانتظار سائق','accepted':'تم قبول الرحلة','arrived':'السائق وصل','in_progress':'الرحلة جارية','completed':'مكتملة','cancelled':'ملغاة'}[s]??s;
String price(dynamic v)=>v==null?'بانتظار عرض السعر':(v as num).toStringAsFixed(2)+' جنيه';

class Customer extends StatefulWidget{const Customer({super.key});@override State<Customer> createState()=>_CustomerState();}
class _CustomerState extends State<Customer>{
 final from=TextEditingController(),to=TextEditingController();bool busy=false,locating=false;double? pickupLat,pickupLng;Timer? searchTimer;
 Stream<List<Map<String,dynamic>>> get feed=>db.from('trips').stream(primaryKey:['id']).eq('customer_id',db.auth.currentUser!.id).order('created_at',ascending:false);
 @override void initState(){super.initState();searchTimer=Timer.periodic(const Duration(seconds:15),(_)=>advanceSearches());}
 Future<void> advanceSearches()async{
  try{
   final rows=await db.from('trips').select('id').eq('customer_id',db.auth.currentUser!.id).eq('status','requested').eq('trip_type','city');
   for(final row in rows){await db.rpc('advance_wasalny_trip_search',params:{'p_trip_id':row['id']});}
  }catch(_){}
 }
 @override void dispose(){searchTimer?.cancel();from.dispose();to.dispose();super.dispose();}
 Future<void> choosePickupGps()async{
 setState(()=>locating=true);
 try{
  if(!await Geolocator.isLocationServiceEnabled())throw Exception('فعّل خدمة الموقع GPS في الهاتف');
  var permission=await Geolocator.checkPermission();
  if(permission==LocationPermission.denied)permission=await Geolocator.requestPermission();
  if(permission==LocationPermission.denied||permission==LocationPermission.deniedForever)throw Exception('اسمح للتطبيق بالوصول إلى موقعك من إعدادات الهاتف');
  final pos=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high));
  if(!mounted)return;
  setState((){pickupLat=pos.latitude;pickupLng=pos.longitude;});
  from.text='موقعي الحالي';
  msg(context,'تم تحديد موقع الانطلاق من GPS');
 }catch(e){if(mounted)msg(context,'تعذر تحديد الموقع: '+e.toString());}
 finally{if(mounted)setState(()=>locating=false);}
 }
 Future<void> create(String type)async{
 if(from.text.trim().isEmpty||to.text.trim().isEmpty){msg(context,'أدخل مكان الانطلاق والوجهة');return;}
 setState(()=>busy=true);
 try{
  dynamic tripId;
  if(type=='city'){
   tripId=await db.rpc('create_wasalny_trip',params:{'p_pickup_address':from.text.trim(),'p_destination_address':to.text.trim(),'p_distance_km':null});
  }else{
   tripId=await db.rpc('create_outside_wasalny_trip',params:{'p_pickup_address':from.text.trim(),'p_destination_address':to.text.trim(),'p_distance_km':null});
  }
  String? locationWarning;
  if(pickupLat!=null&&pickupLng!=null){
   try{await db.rpc('set_wasalny_trip_pickup_location',params:{'p_trip_id':tripId.toString(),'p_latitude':pickupLat,'p_longitude':pickupLng});}
   catch(e){locationWarning='تم إنشاء الرحلة لكن تعذر حفظ إحداثيات GPS: $e';}
  }
  if(!mounted)return;
  from.clear();to.clear();pickupLat=null;pickupLng=null;
  Navigator.pop(context);
  msg(context,locationWarning??(type=='city'?'تم إرسال طلب الرحلة':'تم نشر الرحلة لاستقبال عروض السائقين'));
 }catch(e){if(mounted)msg(context,'تعذر إنشاء الرحلة: '+e.toString());}
 finally{if(mounted)setState(()=>busy=false);}
 }
 void newTrip()=>showModalBottomSheet(context:context,isScrollControlled:true,useSafeArea:true,builder:(ctx)=>Padding(padding:EdgeInsets.fromLTRB(18,20,18,MediaQuery.of(ctx).viewInsets.bottom+18),child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 const Text('طلب رحلة',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(height:14),
 Row(children:[
  Expanded(child:TextField(controller:from,onChanged:(v){if(pickupLat!=null)setState((){pickupLat=null;pickupLng=null;});},decoration:const InputDecoration(labelText:'مكان الانطلاق أو علامة مميزة'))),
  const SizedBox(width:8),
  IconButton(tooltip:'تحديد موقعي الحالي',onPressed:locating?null:choosePickupGps,icon:locating?const SizedBox(width:22,height:22,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.my_location,color:green,size:28))
 ]),
 if(pickupLat!=null&&pickupLng!=null)const Text('تم تحديد موقع الانطلاق عبر GPS',style:TextStyle(color:green,fontSize:12)),
 const SizedBox(height:10),
 TextField(controller:to,decoration:const InputDecoration(labelText:'الوجهة')),const SizedBox(height:10),
 FilledButton(onPressed:busy?null:()=>create('city'),style:FilledButton.styleFrom(backgroundColor:appBrandColor),child:const Text('رحلة داخل المدينة - 15 جنيه ثابت')),
 OutlinedButton(onPressed:busy?null:()=>create('outside'),child:const Text('رحلة خارج المدينة')),
 const Text('داخل المدينة: 15 جنيهًا للرحلة. خارج المدينة: السائق يحدد السعر وأنت تختار العرض المناسب.',textAlign:TextAlign.center)
 ]))));
 Future<void> acceptOffer(String id)async{try{await db.rpc('accept_wasalny_trip_offer',params:{'p_offer_id':id});if(mounted)msg(context,'تم قبول عرض السائق');}catch(e){if(mounted)msg(context,'تعذر قبول العرض: '+e.toString());}}
 Future<Map<String,dynamic>?> driverDetails(String tripId)async{
   final result=await db.rpc('get_trip_driver_public_details',params:{'p_trip_id':tripId});
   if(result is List && result.isNotEmpty)return Map<String,dynamic>.from(result.first as Map);
   return null;
 }
 Widget assignedDriver(String tripId)=>FutureBuilder<Map<String,dynamic>?>(
   future:driverDetails(tripId),
   builder:(c,s){
     if(s.connectionState==ConnectionState.waiting)return const Padding(padding:EdgeInsets.symmetric(vertical:8),child:LinearProgressIndicator());
     if(s.hasError||!s.hasData||s.data==null)return const Text('بيانات السائق غير متاحة حاليًا');
     final d=s.data!;
     final path=d['profile_photo_path']?.toString();
     final photoUrl=path==null||path.isEmpty?null:db.storage.from('driver-avatars').getPublicUrl(path);
     return Container(
       margin:const EdgeInsets.only(top:12),
       padding:const EdgeInsets.all(12),
       decoration:BoxDecoration(color:green.withOpacity(.08),borderRadius:BorderRadius.circular(12)),
       child:Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
         ClipOval(
           child:photoUrl==null
             ?Container(width:58,height:58,color:Colors.black12,child:const Icon(Icons.person,size:34))
             :Image.network(photoUrl,width:58,height:58,fit:BoxFit.cover,errorBuilder:(c,e,s)=>Container(width:58,height:58,color:Colors.black12,child:const Icon(Icons.person,size:34))),
         ),
         const SizedBox(width:12),
         Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
           Text(d['driver_name']?.toString().isNotEmpty==true?d['driver_name'].toString():'السائق',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),
           if((d['driver_phone']??'').toString().isNotEmpty)Text('الهاتف: ${d['driver_phone']}'),
           Text('المركبة: ${d['vehicle_type']??'—'}'),
           Text('رقم المركبة: ${d['vehicle_number']??'—'}',style:const TextStyle(fontWeight:FontWeight.w600)),
         ])),
       ]),
     );
   });
 Widget liveMap(Map<String,dynamic> t){
  final lat=(t['pickup_lat'] as num?)?.toDouble();
  final lng=(t['pickup_lng'] as num?)?.toDouble();
  if(lat==null||lng==null)return const Text('لم يتم حفظ إحداثيات نقطة الانطلاق لهذه الرحلة');
  return StreamBuilder<List<Map<String,dynamic>>>(
   stream:db.from('trip_driver_locations').stream(primaryKey:['trip_id']).eq('trip_id',t['id']),
   builder:(context,snapshot){
    final markers=<Marker>[
     Marker(point:LatLng(lat,lng),width:46,height:46,child:const Icon(Icons.person_pin_circle,color:Colors.green,size:42)),
     if(snapshot.hasData&&snapshot.data!.isNotEmpty)
      Marker(point:LatLng((snapshot.data!.first['latitude'] as num).toDouble(),(snapshot.data!.first['longitude'] as num).toDouble()),width:46,height:46,child:const Icon(Icons.electric_rickshaw,color:Colors.red,size:38)),
    ];
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     const SizedBox(height:10),
     const Text('موقع السائق المباشر',style:TextStyle(fontWeight:FontWeight.bold)),
     SizedBox(height:220,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:FlutterMap(
      options:MapOptions(initialCenter:snapshot.hasData&&snapshot.data!.isNotEmpty?LatLng((snapshot.data!.first['latitude'] as num).toDouble(),(snapshot.data!.first['longitude'] as num).toDouble()):LatLng(lat,lng),initialZoom:14),
      children:[
       TileLayer(urlTemplate:'https://tile.openstreetmap.org/{z}/{x}/{y}.png',userAgentPackageName:'com.wasalny.customer'),
       MarkerLayer(markers:markers),
      ],
     ))),
     const Align(alignment:Alignment.centerRight,child:Text('© OpenStreetMap contributors',style:TextStyle(fontSize:10,color:Colors.black54))),
     if(!snapshot.hasData||snapshot.data!.isEmpty)const Text('في انتظار أول تحديث لموقع السائق...')
    ]);
   });
 }
 Widget trip(Map<String,dynamic> t)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Row(children:[Expanded(child:Text(t['trip_type']=='outside'?'رحلة خارج المدينة':'رحلة داخل المدينة',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:17))),Chip(label:Text(statusText(t['status'])))]),
 Text('من: '+t['pickup_address']),Text('إلى: '+t['destination_address']),Text('السعر: '+price(t['fare']),style:const TextStyle(color:green,fontWeight:FontWeight.bold)),
 if(t['trip_type']=='city'&&t['status']=='requested'&&t['pickup_lat']!=null&&t['pickup_lng']!=null)Padding(padding:const EdgeInsets.only(top:6),child:Text('نبحث عن سائق في نطاق ${t['search_radius_m']??100} متر${(t['search_radius_m']??100)>=2000?' - وصلنا لأقصى نطاق بحث':''}',style:const TextStyle(color:green,fontWeight:FontWeight.w600))),
 if(t['trip_type']=='outside'&&t['status']=='requested')
   StreamBuilder<List<Map<String,dynamic>>>(
     stream:db.from('trip_offers').stream(primaryKey:['id']).eq('trip_id',t['id']).order('proposed_fare'),
     builder:(c,s){
       if(!s.hasData)return const LinearProgressIndicator();
       final offers=s.data!.where((o)=>o['status']=='pending').toList();
       if(offers.isEmpty)return const Text('لم تصل عروض بعد');
       return Column(children:offers.map<Widget>((o)=>ListTile(
         contentPadding:EdgeInsets.zero,
         title:Text(price(o['proposed_fare'])),
         subtitle:const Text('عرض من سائق معتمد'),
         trailing:TextButton(onPressed:()=>acceptOffer(o['id'].toString()),child:const Text('قبول')),
       )).toList());
     }),
 if(t['status']=='requested')TextButton(onPressed:()async{try{await db.rpc('cancel_wasalny_trip',params:{'p_trip_id':t['id']});}catch(e){if(mounted)msg(context,e.toString());}},child:const Text('إلغاء الرحلة')),
 if(t['driver_id']!=null)assignedDriver(t['id'].toString()),
 if(t['driver_id']!=null&&['accepted','arrived','in_progress'].contains(t['status']))liveMap(t)
 ])));
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('وصلني - العميل'),backgroundColor:appBrandColor,foregroundColor:Colors.white,actions:[IconButton(onPressed:()=>logout(c),icon:const Icon(Icons.logout))]),floatingActionButton:FloatingActionButton.extended(onPressed:newTrip,backgroundColor:appBrandColor,foregroundColor:Colors.white,icon:const Icon(Icons.add_road),label:const Text('اطلب رحلة')),body:StreamBuilder<List<Map<String,dynamic>>>(stream:feed,builder:(c,s){if(s.hasError)return const Center(child:Text('تعذر تحميل الرحلات. تحقق من الإنترنت.'));if(!s.hasData)return const Center(child:CircularProgressIndicator());if(s.data!.isEmpty)return const Center(child:Text('لا توجد رحلات بعد. اضغط اطلب رحلة.'));return ListView(padding:const EdgeInsets.fromLTRB(12,12,12,90),children:[const Text('رحلاتي',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),...s.data!.map(trip)]);}));
}

class Driver extends StatefulWidget{const Driver({super.key});@override State<Driver> createState()=>_DriverState();}
class _DriverState extends State<Driver>{
 String approval='pending';bool checking=true;StreamSubscription<Position>? locationSubscription;Timer? presenceHeartbeat;Timer? alertSettingsTimer;
 final AudioPlayer alertPlayer=AudioPlayer();
 bool alertSoundEnabled=true;String? alertSoundUrl;bool _initialAvailableLoaded=false;
 final Set<String> _knownAvailableTripIds=<String>{};
 Stream<List<Map<String,dynamic>>> get available=>db.from('trips').stream(primaryKey:['id']).eq('status','requested').order('created_at');
 @override void initState(){super.initState();loadAlertSettings();alertSettingsTimer=Timer.periodic(const Duration(minutes:1),(_)=>loadAlertSettings());refresh();}
 @override void dispose(){locationSubscription?.cancel();presenceHeartbeat?.cancel();alertSettingsTimer?.cancel();alertPlayer.dispose();super.dispose();}
 Future<void> loadAlertSettings()async{
  try{
   final row=await db.from('app_settings').select('trip_alert_sound_path,trip_alert_sound_enabled').eq('id',1).maybeSingle();
   if(row==null)return;
   final path=row['trip_alert_sound_path']?.toString();
   if(!mounted)return;
   setState((){alertSoundEnabled=row['trip_alert_sound_enabled']==true;alertSoundUrl=path==null||path.isEmpty?null:db.storage.from('trip-alert-sounds').getPublicUrl(path);});
  }catch(_){}
 }
 void _processAvailableTrips(List<Map<String,dynamic>> rows){
  final ids=rows.map((r)=>r['id'].toString()).toSet();
  if(!_initialAvailableLoaded){_knownAvailableTripIds.addAll(ids);_initialAvailableLoaded=true;return;}
  final hasNew=ids.any((id)=>!_knownAvailableTripIds.contains(id));
  _knownAvailableTripIds.addAll(ids);
  if(hasNew&&alertSoundEnabled&&alertSoundUrl!=null){_playTripAlert();}
 }
 Future<void> _playTripAlert()async{
  final url=alertSoundUrl;if(!alertSoundEnabled||url==null||url.isEmpty)return;
  try{await alertPlayer.stop();await alertPlayer.play(UrlSource(url),volume:1.0);}catch(_){}
 }
 Future<void> _publishLocation(Position position)async{
  final userId=db.auth.currentUser?.id;
  if(userId==null)return;
  try{
   await db.from('driver_presence').upsert({
    'driver_id':userId,
    'latitude':position.latitude,
    'longitude':position.longitude,
    'accuracy_m':position.accuracy,
    'updated_at':DateTime.now().toUtc().toIso8601String()
   },onConflict:'driver_id');
   final active=await db.from('trips').select('id').eq('driver_id',userId).inFilter('status',['accepted','arrived','in_progress']).limit(1);
   if(active is List&&active.isNotEmpty){
    await db.from('trip_driver_locations').upsert({
     'trip_id':active.first['id'],
     'driver_id':userId,
     'latitude':position.latitude,
     'longitude':position.longitude,
     'accuracy_m':position.accuracy,
     'heading':position.heading,
     'updated_at':DateTime.now().toUtc().toIso8601String()
    },onConflict:'trip_id');
   }
  }catch(_){}
 }
 Future<void> refresh()async{
  try{
   final d=await db.from('drivers').select('approval_status,national_id_front_path,national_id_back_path,profile_photo_path').eq('id',db.auth.currentUser!.id).maybeSingle();
   if(!mounted)return;
   final hasDocs=d?['national_id_front_path']!=null&&d?['national_id_back_path']!=null&&d?['profile_photo_path']!=null;
   final status=d?['approval_status']??'pending';
   final next=status=='approved'&&!hasDocs?'pending':status;
   setState((){approval=next;checking=false;});
   if(next=='approved')_startLocationTracking();
   else{await locationSubscription?.cancel();locationSubscription=null;presenceHeartbeat?.cancel();presenceHeartbeat=null;}
  }catch(_){if(mounted)setState(()=>checking=false);}
 }
 Future<void> _startLocationTracking()async{
  if(locationSubscription!=null)return;
  try{
   final userId=db.auth.currentUser?.id;
   if(userId==null)return;
   if(!await Geolocator.isLocationServiceEnabled()){if(mounted)msg(context,'فعّل GPS حتى تظهر لك الرحلات القريبة ويتمكن العميل من تتبعك أثناء الرحلة');return;}
   var permission=await Geolocator.checkPermission();
   if(permission==LocationPermission.denied)permission=await Geolocator.requestPermission();
   if(permission==LocationPermission.denied||permission==LocationPermission.deniedForever){if(mounted)msg(context,'اسمح للتطبيق بالوصول إلى الموقع لتفعيل تتبع الرحلات');return;}
   locationSubscription=Geolocator.getPositionStream(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high,distanceFilter:10)).listen(_publishLocation);
   presenceHeartbeat??=Timer.periodic(const Duration(seconds:45),(_)async{
    try{
     final position=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high));
     await _publishLocation(position);
    }catch(_){}
   });
   final initial=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high));
   await _publishLocation(initial);
  }catch(e){if(mounted)msg(context,'تعذر تشغيل تتبع الموقع: $e');}
 }
 Future<void> accept(String id)async{try{await db.rpc('accept_wasalny_trip',params:{'p_trip_id':id});_startLocationTracking();if(mounted)msg(context,'تم قبول الرحلة');}catch(e){if(mounted)msg(context,'تعذر قبول الرحلة: '+e.toString());}}
 Future<void> offer(String id)async{final ctl=TextEditingController();final v=await showDialog<double>(context:context,builder:(c)=>AlertDialog(title:const Text('حدد سعرك'),content:TextField(controller:ctl,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'السعر بالجنيه (الحد الأدنى 15)')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,double.tryParse(ctl.text.replaceAll(',','.'))),child:const Text('إرسال'))]));ctl.dispose();if(v==null)return;try{await db.rpc('create_wasalny_trip_offer',params:{'p_trip_id':id,'p_proposed_fare':v});if(mounted)msg(context,'تم إرسال العرض للعميل');}catch(e){if(mounted)msg(context,'تعذر إرسال العرض: '+e.toString());}}
 Future<void> change(String id,String next)async{try{await db.rpc('update_wasalny_trip_status',params:{'p_trip_id':id,'p_new_status':next});_startLocationTracking();if(mounted)msg(context,'تم تحديث حالة الرحلة');}catch(e){if(mounted)msg(context,e.toString());}}
 Widget card(Map<String,dynamic> t)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t['trip_type']=='outside'?'رحلة خارج المدينة':'رحلة داخل المدينة',style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold)),Text('من: '+t['pickup_address']),Text('إلى: '+t['destination_address']),if(t['trip_type']=='outside')OutlinedButton(onPressed:()=>offer(t['id'].toString()),child:const Text('تقديم عرض سعر'))else FilledButton(onPressed:()=>accept(t['id'].toString()),style:FilledButton.styleFrom(backgroundColor:appBrandColor),child:const Text('قبول الرحلة'))])));
 Widget pickupMap(Map<String,dynamic> t){
  final lat=(t['pickup_lat'] as num?)?.toDouble();
  final lng=(t['pickup_lng'] as num?)?.toDouble();
  if(lat==null||lng==null)return const Text('لم يحدد العميل موقعه عبر GPS؛ استخدم عنوان الانطلاق المكتوب.');
  return Padding(padding:const EdgeInsets.only(top:10),child:SizedBox(height:190,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:FlutterMap(
   options:MapOptions(initialCenter:LatLng(lat,lng),initialZoom:15),
   children:[
    TileLayer(urlTemplate:'https://tile.openstreetmap.org/{z}/{x}/{y}.png',userAgentPackageName:'com.wasalny.customer'),
    MarkerLayer(markers:[Marker(point:LatLng(lat,lng),width:48,height:48,child:const Icon(Icons.location_on,color:Colors.red,size:42))]),
   ],
  ))));
 }
 Widget mine()=>StreamBuilder<List<Map<String,dynamic>>>(
   stream:db.from('trips').stream(primaryKey:['id']).eq('driver_id',db.auth.currentUser!.id).order('created_at',ascending:false),
   builder:(c,s){
     if(!s.hasData)return const Center(child:CircularProgressIndicator());
     if(s.data!.isEmpty)return const Center(child:Text('لم تقبل أي رحلة بعد'));
     return ListView(padding:const EdgeInsets.all(12),children:s.data!.map<Widget>((t){
       final st=t['status'] as String;
       final String? next=st=='accepted'?'arrived':st=='arrived'?'in_progress':st=='in_progress'?'completed':null;
       final label=next=='arrived'?'وصلت للعميل':next=='in_progress'?'بدء الرحلة':next=='completed'?'إنهاء الرحلة':null;
       return Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(
         crossAxisAlignment:CrossAxisAlignment.start,
         children:[
           Text('${t['pickup_address']} ← ${t['destination_address']}',style:const TextStyle(fontWeight:FontWeight.bold)),
           Text('الحالة: '+statusText(st)),
           if(st=='accepted'||st=='arrived'||st=='in_progress')pickupMap(t),
           Text('السعر: '+price(t['fare'])),
           if(label!=null)FilledButton(onPressed:()=>change(t['id'].toString(),next!),child:Text(label)),
         ],
       )));
     }).toList());
   });
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('وصلني - السائق'),backgroundColor:appBrandColor,foregroundColor:Colors.white,actions:[IconButton(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const DriverWalletPage())),icon:const Icon(Icons.account_balance_wallet)),IconButton(onPressed:refresh,icon:const Icon(Icons.refresh)),IconButton(onPressed:()=>logout(c),icon:const Icon(Icons.logout))]),body:checking?const Center(child:CircularProgressIndicator()):approval!='approved'?Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
 const Icon(Icons.pending_actions,size:70,color:green),
 Text(approval=='rejected'?'تم رفض الحساب. يمكنك إعادة إرسال مستندات التوثيق للمراجعة.':'أكمل توثيق حسابك برفع صورة البطاقة من الوجهين وصورتك الشخصية. لن تظهر الرحلات قبل مراجعة الإدارة.',textAlign:TextAlign.center),
 const SizedBox(height:14),
 FilledButton.icon(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const DriverVerificationPage())).then((_)=>refresh()),icon:const Icon(Icons.verified_user),label:const Text('استكمال توثيق الحساب')),
 OutlinedButton(onPressed:refresh,child:const Text('تحديث الحالة'))
]))):DefaultTabController(length:2,child:Column(children:[const TabBar(labelColor:green,tabs:[Tab(text:'الطلبات المتاحة'),Tab(text:'رحلاتي')]),Expanded(child:TabBarView(children:[StreamBuilder<List<Map<String,dynamic>>>(stream:available,builder:(c,s){if(s.hasData)_processAvailableTrips(s.data!);if(s.hasError)return const Center(child:Text('تعذر تحميل الطلبات'));if(!s.hasData)return const Center(child:CircularProgressIndicator());if(s.data!.isEmpty)return const Center(child:Text('لا توجد طلبات متاحة'));return ListView(padding:const EdgeInsets.all(12),children:s.data!.map(card).toList());}),mine()]))])));
}


class DriverWalletPage extends StatelessWidget {
  const DriverWalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = db.auth.currentUser!.id;
    return Scaffold(
      appBar: AppBar(title: const Text('محفظتي'), backgroundColor: green, foregroundColor: Colors.white),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: db.from('wallets').stream(primaryKey: ['user_id']).eq('user_id', userId),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('تعذر تحميل المحفظة.'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final rows = snapshot.data!;
          final wallet = rows.isEmpty ? null : rows.first;
          final balance = (wallet?['balance'] as num?)?.toDouble() ?? 0;
          final reserved = (wallet?['reserved_balance'] as num?)?.toDouble() ?? 0;
          final availableBalance = balance - reserved;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('الرصيد الإجمالي'),
                  const SizedBox(height: 8),
                  Text(balance.toStringAsFixed(2) + ' جنيه',
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: green)),
                  const Divider(height: 28),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('المتاح للاستخدام'),
                    Text(availableBalance.toStringAsFixed(2) + ' جنيه'),
                  ]),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('محجوز لرحلات مقبولة'),
                    Text(reserved.toStringAsFixed(2) + ' جنيه'),
                  ]),
                ]),
              )),
              Card(child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const Text('تُحجز عمولة الرحلة عند قبولها وتُخصم بعد اكتمالها. إذا لم يكفِ الرصيد المتاح فلن تتمكن من قبول رحلة جديدة.'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletTopupPage())),
                    icon: const Icon(Icons.add_card),
                    label: const Text('شحن المحفظة'),
                    style: FilledButton.styleFrom(backgroundColor: green),
                  ),
                ]),
              )),
              const SizedBox(height: 18),
              const Text('سجل العمليات', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: db.from('wallet_transactions').stream(primaryKey: ['id'])
                  .eq('user_id', userId).order('created_at', ascending: false),
                builder: (context, txSnapshot) {
                  if (txSnapshot.hasError) return const Text('تعذر تحميل سجل العمليات.');
                  if (!txSnapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final txs = txSnapshot.data!;
                  if (txs.isEmpty) return const Card(child: Padding(
                    padding: EdgeInsets.all(16), child: Text('لا توجد عمليات مالية حتى الآن.')));
                  return Column(children: txs.map((tx) {
                    final credit = tx['transaction_type'] == 'credit';
                    final amount = (tx['amount'] as num).toDouble();
                    return Card(child: ListTile(
                      leading: Icon(credit ? Icons.add_circle : Icons.remove_circle,
                        color: credit ? Colors.green : Colors.red),
                      title: Text(credit ? 'شحن المحفظة' : 'عمولة رحلة'),
                      subtitle: Text(tx['description']?.toString() ?? ''),
                      trailing: Text((credit ? '+' : '-') + amount.toStringAsFixed(2) + ' ج',
                        style: TextStyle(fontWeight: FontWeight.bold,
                          color: credit ? Colors.green : Colors.red)),
                    ));
                  }).toList());
                },
              ),
            ],
          );
        },
      ),
    );
  }
}


class WalletTopupPage extends StatefulWidget {
  const WalletTopupPage({super.key});
  @override
  State<WalletTopupPage> createState() => _WalletTopupPageState();
}

class _WalletTopupPageState extends State<WalletTopupPage> {
  final amount = TextEditingController();
  final reference = TextEditingController();
  final picker = ImagePicker();
  String method = 'vodafone_cash';
  XFile? proof;
  Map<String, dynamic>? settings;
  bool loading = true;
  bool sending = false;

  @override
  void initState() { super.initState(); loadSettings(); }
  @override
  void dispose() { amount.dispose(); reference.dispose(); super.dispose(); }

  Future<void> loadSettings() async {
    try {
      final row = await db.from('wallet_topup_settings')
          .select('vodafone_cash_number,instapay_address,instructions')
          .eq('id', true).single();
      if (mounted) setState(() { settings = row; loading = false; });
    } catch (e) {
      if (mounted) setState(() { loading = false; });
    }
  }

  Future<void> chooseProof() async {
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 82, maxWidth: 1600);
    if (file != null && mounted) setState(() => proof = file);
  }

  Future<void> submit() async {
    final value = double.tryParse(amount.text.trim().replaceAll(',', '.'));
    if (value == null || value <= 0 || value > 100000) { msg(context, 'أدخل مبلغًا صحيحًا.'); return; }
    if (reference.text.trim().length < 3) { msg(context, 'أدخل الرقم المرجعي للتحويل.'); return; }
    if (proof == null) { msg(context, 'ارفق صورة إثبات التحويل أولًا.'); return; }
    setState(() => sending = true);
    final userId = db.auth.currentUser!.id;
    final ext = proof!.name.contains('.') ? proof!.name.split('.').last.toLowerCase() : 'jpg';
    final path = '$userId/${DateTime.now().microsecondsSinceEpoch}.$ext';
    try {
      final bytes = await proof!.readAsBytes();
      await db.storage.from('wallet-topup-proofs').uploadBinary(
        path, bytes,
        fileOptions: FileOptions(contentType: proof!.mimeType ?? 'image/jpeg', upsert: false),
      );
      try {
        await db.from('wallet_topup_requests').insert({
          'user_id': userId,
          'amount': value,
          'payment_method': method,
          'sender_reference': reference.text.trim(),
          'proof_path': path,
        });
      } catch (e) {
        await db.storage.from('wallet-topup-proofs').remove([path]);
        rethrow;
      }
      if (!mounted) return;
      amount.clear(); reference.clear();
      setState(() { proof = null; sending = false; });
      msg(context, 'تم إرسال طلب الشحن. سيُضاف الرصيد بعد مراجعة الإدارة.');
    } catch (e) {
      if (mounted) { setState(() => sending = false); msg(context, 'تعذر إرسال الطلب: $e'); }
    }
  }

  @override
  Widget build(BuildContext context) {
    final number = method == 'vodafone_cash'
        ? (settings?['vodafone_cash_number']?.toString() ?? '')
        : (settings?['instapay_address']?.toString() ?? '');
    return Scaffold(
      appBar: AppBar(title: const Text('شحن المحفظة'), backgroundColor: green, foregroundColor: Colors.white),
      body: loading ? const Center(child: CircularProgressIndicator()) : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('بيانات التحويل', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: method,
                decoration: const InputDecoration(labelText: 'وسيلة الدفع'),
                items: const [
                  DropdownMenuItem(value: 'vodafone_cash', child: Text('فودافون كاش')),
                  DropdownMenuItem(value: 'instapay', child: Text('إنستا باي')),
                ],
                onChanged: sending ? null : (v) => setState(() => method = v ?? 'vodafone_cash'),
              ),
              const SizedBox(height: 12),
              SelectableText(number.isEmpty ? 'لم يضف المدير بيانات هذه الوسيلة بعد.' : number,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: green)),
              if ((settings?['instructions']?.toString() ?? '').isNotEmpty)
                Padding(padding: const EdgeInsets.only(top: 10), child: Text(settings!['instructions'].toString())),
              const SizedBox(height: 8),
              const Text('حوّل المبلغ إلى البيانات أعلاه، ثم ارفع صورة الإيصال. لا يتم إضافة الرصيد تلقائيًا بمجرد رفع الصورة.'),
            ],
          ))),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'مبلغ الشحن بالجنيه')),
              const SizedBox(height: 10),
              TextField(controller: reference, decoration: const InputDecoration(labelText: 'الرقم المرجعي للتحويل')),
              const SizedBox(height: 12),
              OutlinedButton.icon(onPressed: sending ? null : chooseProof,
                icon: const Icon(Icons.image), label: Text(proof == null ? 'اختيار صورة التحويل' : 'تم اختيار: ${proof!.name}')),
              const SizedBox(height: 12),
              FilledButton(onPressed: sending ? null : submit,
                style: FilledButton.styleFrom(backgroundColor: green),
                child: sending ? const CircularProgressIndicator(color: Colors.white) : const Text('إرسال طلب الشحن')),
            ],
          ))),
          const SizedBox(height: 12),
          const Text('طلباتي السابقة', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: db.from('wallet_topup_requests').stream(primaryKey: ['id'])
              .eq('user_id', db.auth.currentUser!.id).order('created_at', ascending: false),
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Text('تعذر تحميل طلبات الشحن.');
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              if (snapshot.data!.isEmpty) return const Text('لا توجد طلبات سابقة.');
              return Column(children: snapshot.data!.map((r) {
                final status = r['status']?.toString() ?? 'pending';
                final label = status == 'approved' ? 'تمت الموافقة' : status == 'rejected' ? 'مرفوض' : 'قيد المراجعة';
                return Card(child: ListTile(
                  title: Text('${(r['amount'] as num).toStringAsFixed(2)} جنيه — $label'),
                  subtitle: Text('${r['payment_method'] == 'instapay' ? 'إنستا باي' : 'فودافون كاش'} · ${r['admin_note'] ?? ''}'),
                ));
              }).toList());
            },
          ),
        ],
      ),
    );
  }
}


class DriverVerificationPage extends StatefulWidget {
  const DriverVerificationPage({super.key});
  @override
  State<DriverVerificationPage> createState() => _DriverVerificationPageState();
}

class _DriverVerificationPageState extends State<DriverVerificationPage> {
  final picker = ImagePicker();
  XFile? front;
  XFile? back;
  XFile? photo;
  bool busy = false;

  Future<XFile?> chooseImage() async => picker.pickImage(
    source: ImageSource.gallery, imageQuality: 82, maxWidth: 1600);

  Future<void> pick(String kind) async {
    final file = await chooseImage();
    if (file == null || !mounted) return;
    setState(() {
      if (kind == 'front') front = file;
      if (kind == 'back') back = file;
      if (kind == 'photo') photo = file;
    });
  }

  String extensionOf(XFile file) {
    final ext = file.name.contains('.') ? file.name.split('.').last.toLowerCase() : 'jpg';
    return ['jpg','jpeg','png','webp'].contains(ext) ? ext : 'jpg';
  }

  Future<String> upload(XFile file, String bucket, String label, String userId) async {
    final path = '$userId/${DateTime.now().microsecondsSinceEpoch}_$label.${extensionOf(file)}';
    await db.storage.from(bucket).uploadBinary(
      path, await file.readAsBytes(),
      fileOptions: FileOptions(contentType: file.mimeType ?? 'image/jpeg', upsert: false),
    );
    return path;
  }

  Future<void> submit() async {
    if (front == null || back == null || photo == null) {
      msg(context, 'يجب اختيار صور البطاقة من الأمام والخلف والصورة الشخصية.');
      return;
    }
    setState(() => busy = true);
    final userId = db.auth.currentUser!.id;
    final uploaded = <MapEntry<String,String>>[];
    try {
      final frontPath = await upload(front!, 'driver-verification-documents', 'national_id_front', userId);
      uploaded.add(MapEntry('driver-verification-documents', frontPath));
      final backPath = await upload(back!, 'driver-verification-documents', 'national_id_back', userId);
      uploaded.add(MapEntry('driver-verification-documents', backPath));
      final photoPath = await upload(photo!, 'driver-avatars', 'profile_photo', userId);
      uploaded.add(MapEntry('driver-avatars', photoPath));
      await db.rpc('submit_driver_verification', params: {
        'p_national_id_front_path': frontPath,
        'p_national_id_back_path': backPath,
        'p_profile_photo_path': photoPath,
      });
      if (!mounted) return;
      msg(context, 'تم إرسال مستنداتك بنجاح. ستراجع الإدارة الطلب قبل تفعيل الحساب.');
      Navigator.pop(context, true);
    } catch (e) {
      for (final item in uploaded) {
        try { await db.storage.from(item.key).remove([item.value]); } catch (_) {}
      }
      if (mounted) msg(context, 'تعذر إرسال المستندات: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget imageChoice(String title, XFile? file, VoidCallback onTap) => Card(
    child: ListTile(
      leading: const Icon(Icons.image, color: green),
      title: Text(title),
      subtitle: Text(file?.name ?? 'لم يتم اختيار صورة'),
      trailing: OutlinedButton(onPressed: busy ? null : onTap, child: const Text('اختيار')),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('توثيق حساب السائق'), backgroundColor: green, foregroundColor: Colors.white),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('لإكمال تسجيل السائق، ارفع صورًا واضحة للبطاقة الشخصية من الوجهين وصورة شخصية حديثة.', style: TextStyle(fontSize: 16)),
        const SizedBox(height: 12),
        imageChoice('البطاقة الشخصية — الوجه الأمامي', front, () => pick('front')),
        imageChoice('البطاقة الشخصية — الوجه الخلفي', back, () => pick('back')),
        imageChoice('الصورة الشخصية للسائق', photo, () => pick('photo')),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: busy ? null : submit,
          style: FilledButton.styleFrom(backgroundColor: green, padding: const EdgeInsets.all(15)),
          child: busy ? const CircularProgressIndicator(color: Colors.white) : const Text('إرسال للمراجعة'),
        ),
        const SizedBox(height: 8),
        const Text('صور البطاقة محفوظة في مساحة خاصة ولا تظهر للعملاء.'),
      ],
    ),
  );
}
).hasMatch(raw)) return fallback;
  return Color(int.parse('FF$raw', radix: 16));
}

class App extends StatefulWidget {
  const App({super.key});
  @override State<App> createState() => _AppState();
}
class _AppState extends State<App> {
  StreamSubscription<List<Map<String, dynamic>>>? _brandingSubscription;

  @override void initState() {
    super.initState();
    _loadBranding();
    _brandingSubscription = db.from('app_settings').stream(primaryKey: ['id'])
      .eq('id', 1).listen((rows) {
        if (rows.isNotEmpty) _applyBranding(rows.first);
      });
  }

  Future<void> _loadBranding() async {
    try {
      final row = await db.from('app_settings')
        .select('app_name,brand_primary_color,brand_background_color,brand_logo_path,brand_banner_path,brand_splash_path')
        .eq('id', 1).maybeSingle();
      if (row != null) _applyBranding(row);
    } catch (_) {}
  }

  void _applyBranding(Map<String, dynamic> row) {
    final logo = row['brand_logo_path']?.toString();
    final banner = row['brand_banner_path']?.toString();
    final splash = row['brand_splash_path']?.toString();
    final storage = db.storage.from('app-branding');
    if (!mounted) return;
    setState(() {
      appDisplayName = row['app_name']?.toString().trim().isNotEmpty == true
        ? row['app_name'].toString() : 'وصلني';
      appBrandColor = _brandColor(row['brand_primary_color'], green);
      appBackgroundColor = _brandColor(row['brand_background_color'], const Color(0xFFF5F7F6));
      brandLogoUrl = logo == null || logo.isEmpty ? null : storage.getPublicUrl(logo);
      brandBannerUrl = banner == null || banner.isEmpty ? null : storage.getPublicUrl(banner);
      brandSplashUrl = splash == null || splash.isEmpty ? null : storage.getPublicUrl(splash);
    });
  }

  @override void dispose() {
    _brandingSubscription?.cancel();
    super.dispose();
  }

  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner:false, title:appDisplayName,
    theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:appBrandColor),fontFamily:'Arial',scaffoldBackgroundColor:appBackgroundColor),
    home:const Start());
}
void msg(BuildContext c,String s)=>ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(s)));
Future<T> retry<T>(Future<T> Function() f) async {
  for(var i=0;i<3;i++){try{return await f();}catch(e){final s=e.toString().toLowerCase();final dns=s.contains('failed host lookup')||s.contains('errno = 7')||s.contains('no address associated with hostname');if(!dns||i==2)rethrow;await Future.delayed(Duration(seconds:i+1));}}
  throw Exception('network');
}
class Start extends StatefulWidget {const Start({super.key}); @override State<Start> createState()=>_StartState();}
class _StartState extends State<Start>{
 bool loading=true;
 @override void initState(){super.initState();check();}
 Future<void> check()async{final u=db.auth.currentUser;if(u!=null){try{final p=await db.from('profiles').select('role,is_active').eq('id',u.id).single();if(!mounted)return;if(p['is_active']==true){go(p['role']);return;}}catch(_){}}
 if(mounted)setState(()=>loading=false);}
 void go(String role)=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>role=='driver'?const Driver():const Customer()));
 @override Widget build(BuildContext c)=>loading?const Scaffold(body:Center(child:CircularProgressIndicator())):const Login();
}
class Login extends StatefulWidget{const Login({super.key});@override State<Login> createState()=>_LoginState();}
class _LoginState extends State<Login>{
 final name=TextEditingController(),phone=TextEditingController(),email=TextEditingController(),pass=TextEditingController(),vehicle=TextEditingController(text:'توكتوك'),number=TextEditingController();
 bool register=false,busy=false,hide=true;String role='customer';
 @override void dispose(){for(final c in [name,phone,email,pass,vehicle,number]){c.dispose();}super.dispose();}
 Future<void> submit()async{
 if(email.text.trim().isEmpty||pass.text.length<6){msg(context,'أدخل البريد وكلمة مرور من 6 أحرف على الأقل');return;}
 if(register&&(name.text.trim().isEmpty||phone.text.trim().isEmpty)){msg(context,'أدخل الاسم ورقم الهاتف');return;}
 if(register&&role=='driver'&&(vehicle.text.trim().isEmpty||number.text.trim().isEmpty)){msg(context,'أدخل بيانات المركبة');return;}
 setState(()=>busy=true);
 try{
 if(register){final r=await retry(()=>db.auth.signUp(email:email.text.trim(),password:pass.text,data:{'full_name':name.text.trim(),'phone':phone.text.trim(),'role':role,'vehicle_type':vehicle.text.trim(),'vehicle_number':number.text.trim()}));
 if(!mounted)return;if(r.session==null){msg(context,'تم إنشاء الحساب. أكد بريدك الإلكتروني ثم سجل الدخول.');setState(()=>register=false);return;} await enter(r.user!.id);
 }else{await retry(()=>db.auth.signInWithPassword(email:email.text.trim(),password:pass.text));final u=db.auth.currentUser;if(u==null)throw Exception('تعذر تحديد الحساب');await enter(u.id);}
 }on AuthException catch(e){if(mounted){final m=e.message.toLowerCase();if(m.contains('already registered')||m.contains('already exists')){setState(()=>register=false);msg(context,'هذا البريد مسجل بالفعل. انتقل إلى تسجيل الدخول واستخدم كلمة المرور التي أنشأت بها الحساب.');}else if(m.contains('invalid login credentials')){msg(context,'بيانات الدخول غير صحيحة. تأكد من البريد وكلمة المرور، أو استخدم بريدًا جديدًا إذا كنت تنشئ حسابًا.');}else{msg(context,e.message);}}}catch(e){if(mounted)msg(context,'تعذر إتمام العملية: '+e.toString());}finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> enter(String id)async{final p=await db.from('profiles').select('role,is_active').eq('id',id).single();if(p['is_active']!=true){await db.auth.signOut();throw Exception('الحساب غير نشط');}if(!mounted)return;Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>p['role']=='driver'?const Driver():const Customer()));}
 Widget field(TextEditingController c,String label,{bool secret=false,TextInputType type=TextInputType.text})=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextField(controller:c,keyboardType:type,obscureText:secret&&hide,decoration:InputDecoration(labelText:label,suffixIcon:secret?IconButton(onPressed:()=>setState(()=>hide=!hide),icon:Icon(hide?Icons.visibility:Icons.visibility_off)):null)));
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('وصلني'),backgroundColor:appBrandColor,foregroundColor:Colors.white),body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(22),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:480),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 const Icon(Icons.electric_rickshaw,size:76,color:green),Text(register?'إنشاء حساب':'تسجيل الدخول',textAlign:TextAlign.center,style:const TextStyle(fontSize:25,fontWeight:FontWeight.bold)),const SizedBox(height:20),
 if(register)...[SegmentedButton<String>(segments:const [ButtonSegment(value:'customer',label:Text('عميل')),ButtonSegment(value:'driver',label:Text('سائق'))],selected:{role},onSelectionChanged:(v)=>setState(()=>role=v.first)),const SizedBox(height:14),field(name,'الاسم بالكامل'),field(phone,'رقم الهاتف',type:TextInputType.phone)],
 field(email,'البريد الإلكتروني',type:TextInputType.emailAddress),field(pass,'كلمة المرور',secret:true),
 if(register&&role=='driver')... [field(vehicle,'نوع المركبة'),field(number,'رقم المركبة')],
 FilledButton(onPressed:busy?null:submit,style:FilledButton.styleFrom(backgroundColor:appBrandColor,padding:const EdgeInsets.all(16)),child:busy?const CircularProgressIndicator(color:Colors.white):Text(register?'إنشاء الحساب':'دخول')),
 TextButton(onPressed:busy?null:()=>setState(()=>register=!register),child:Text(register?'لديك حساب؟ تسجيل الدخول':'إنشاء حساب جديد'))
 ])))));
}
Future<void> logout(BuildContext c)async{await db.auth.signOut();if(!c.mounted)return;Navigator.pushAndRemoveUntil(c,MaterialPageRoute(builder:(_)=>const Login()),(_)=>false);}
String statusText(String s)=>{'requested':'بانتظار سائق','accepted':'تم قبول الرحلة','arrived':'السائق وصل','in_progress':'الرحلة جارية','completed':'مكتملة','cancelled':'ملغاة'}[s]??s;
String price(dynamic v)=>v==null?'بانتظار عرض السعر':(v as num).toStringAsFixed(2)+' جنيه';

class Customer extends StatefulWidget{const Customer({super.key});@override State<Customer> createState()=>_CustomerState();}
class _CustomerState extends State<Customer>{
 final from=TextEditingController(),to=TextEditingController();bool busy=false,locating=false;double? pickupLat,pickupLng;Timer? searchTimer;
 Stream<List<Map<String,dynamic>>> get feed=>db.from('trips').stream(primaryKey:['id']).eq('customer_id',db.auth.currentUser!.id).order('created_at',ascending:false);
 @override void initState(){super.initState();searchTimer=Timer.periodic(const Duration(seconds:15),(_)=>advanceSearches());}
 Future<void> advanceSearches()async{
  try{
   final rows=await db.from('trips').select('id').eq('customer_id',db.auth.currentUser!.id).eq('status','requested').eq('trip_type','city');
   for(final row in rows){await db.rpc('advance_wasalny_trip_search',params:{'p_trip_id':row['id']});}
  }catch(_){}
 }
 @override void dispose(){searchTimer?.cancel();from.dispose();to.dispose();super.dispose();}
 Future<void> choosePickupGps()async{
 setState(()=>locating=true);
 try{
  if(!await Geolocator.isLocationServiceEnabled())throw Exception('فعّل خدمة الموقع GPS في الهاتف');
  var permission=await Geolocator.checkPermission();
  if(permission==LocationPermission.denied)permission=await Geolocator.requestPermission();
  if(permission==LocationPermission.denied||permission==LocationPermission.deniedForever)throw Exception('اسمح للتطبيق بالوصول إلى موقعك من إعدادات الهاتف');
  final pos=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high));
  if(!mounted)return;
  setState((){pickupLat=pos.latitude;pickupLng=pos.longitude;});
  from.text='موقعي الحالي';
  msg(context,'تم تحديد موقع الانطلاق من GPS');
 }catch(e){if(mounted)msg(context,'تعذر تحديد الموقع: '+e.toString());}
 finally{if(mounted)setState(()=>locating=false);}
 }
 Future<void> create(String type)async{
 if(from.text.trim().isEmpty||to.text.trim().isEmpty){msg(context,'أدخل مكان الانطلاق والوجهة');return;}
 setState(()=>busy=true);
 try{
  dynamic tripId;
  if(type=='city'){
   tripId=await db.rpc('create_wasalny_trip',params:{'p_pickup_address':from.text.trim(),'p_destination_address':to.text.trim(),'p_distance_km':null});
  }else{
   tripId=await db.rpc('create_outside_wasalny_trip',params:{'p_pickup_address':from.text.trim(),'p_destination_address':to.text.trim(),'p_distance_km':null});
  }
  String? locationWarning;
  if(pickupLat!=null&&pickupLng!=null){
   try{await db.rpc('set_wasalny_trip_pickup_location',params:{'p_trip_id':tripId.toString(),'p_latitude':pickupLat,'p_longitude':pickupLng});}
   catch(e){locationWarning='تم إنشاء الرحلة لكن تعذر حفظ إحداثيات GPS: $e';}
  }
  if(!mounted)return;
  from.clear();to.clear();pickupLat=null;pickupLng=null;
  Navigator.pop(context);
  msg(context,locationWarning??(type=='city'?'تم إرسال طلب الرحلة':'تم نشر الرحلة لاستقبال عروض السائقين'));
 }catch(e){if(mounted)msg(context,'تعذر إنشاء الرحلة: '+e.toString());}
 finally{if(mounted)setState(()=>busy=false);}
 }
 void newTrip()=>showModalBottomSheet(context:context,isScrollControlled:true,useSafeArea:true,builder:(ctx)=>Padding(padding:EdgeInsets.fromLTRB(18,20,18,MediaQuery.of(ctx).viewInsets.bottom+18),child:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 const Text('طلب رحلة',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),const SizedBox(height:14),
 Row(children:[
  Expanded(child:TextField(controller:from,onChanged:(v){if(pickupLat!=null)setState((){pickupLat=null;pickupLng=null;});},decoration:const InputDecoration(labelText:'مكان الانطلاق أو علامة مميزة'))),
  const SizedBox(width:8),
  IconButton(tooltip:'تحديد موقعي الحالي',onPressed:locating?null:choosePickupGps,icon:locating?const SizedBox(width:22,height:22,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.my_location,color:green,size:28))
 ]),
 if(pickupLat!=null&&pickupLng!=null)const Text('تم تحديد موقع الانطلاق عبر GPS',style:TextStyle(color:green,fontSize:12)),
 const SizedBox(height:10),
 TextField(controller:to,decoration:const InputDecoration(labelText:'الوجهة')),const SizedBox(height:10),
 FilledButton(onPressed:busy?null:()=>create('city'),style:FilledButton.styleFrom(backgroundColor:appBrandColor),child:const Text('رحلة داخل المدينة - 15 جنيه ثابت')),
 OutlinedButton(onPressed:busy?null:()=>create('outside'),child:const Text('رحلة خارج المدينة')),
 const Text('داخل المدينة: 15 جنيهًا للرحلة. خارج المدينة: السائق يحدد السعر وأنت تختار العرض المناسب.',textAlign:TextAlign.center)
 ]))));
 Future<void> acceptOffer(String id)async{try{await db.rpc('accept_wasalny_trip_offer',params:{'p_offer_id':id});if(mounted)msg(context,'تم قبول عرض السائق');}catch(e){if(mounted)msg(context,'تعذر قبول العرض: '+e.toString());}}
 Future<Map<String,dynamic>?> driverDetails(String tripId)async{
   final result=await db.rpc('get_trip_driver_public_details',params:{'p_trip_id':tripId});
   if(result is List && result.isNotEmpty)return Map<String,dynamic>.from(result.first as Map);
   return null;
 }
 Widget assignedDriver(String tripId)=>FutureBuilder<Map<String,dynamic>?>(
   future:driverDetails(tripId),
   builder:(c,s){
     if(s.connectionState==ConnectionState.waiting)return const Padding(padding:EdgeInsets.symmetric(vertical:8),child:LinearProgressIndicator());
     if(s.hasError||!s.hasData||s.data==null)return const Text('بيانات السائق غير متاحة حاليًا');
     final d=s.data!;
     final path=d['profile_photo_path']?.toString();
     final photoUrl=path==null||path.isEmpty?null:db.storage.from('driver-avatars').getPublicUrl(path);
     return Container(
       margin:const EdgeInsets.only(top:12),
       padding:const EdgeInsets.all(12),
       decoration:BoxDecoration(color:green.withOpacity(.08),borderRadius:BorderRadius.circular(12)),
       child:Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
         ClipOval(
           child:photoUrl==null
             ?Container(width:58,height:58,color:Colors.black12,child:const Icon(Icons.person,size:34))
             :Image.network(photoUrl,width:58,height:58,fit:BoxFit.cover,errorBuilder:(c,e,s)=>Container(width:58,height:58,color:Colors.black12,child:const Icon(Icons.person,size:34))),
         ),
         const SizedBox(width:12),
         Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
           Text(d['driver_name']?.toString().isNotEmpty==true?d['driver_name'].toString():'السائق',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16)),
           if((d['driver_phone']??'').toString().isNotEmpty)Text('الهاتف: ${d['driver_phone']}'),
           Text('المركبة: ${d['vehicle_type']??'—'}'),
           Text('رقم المركبة: ${d['vehicle_number']??'—'}',style:const TextStyle(fontWeight:FontWeight.w600)),
         ])),
       ]),
     );
   });
 Widget liveMap(Map<String,dynamic> t){
  final lat=(t['pickup_lat'] as num?)?.toDouble();
  final lng=(t['pickup_lng'] as num?)?.toDouble();
  if(lat==null||lng==null)return const Text('لم يتم حفظ إحداثيات نقطة الانطلاق لهذه الرحلة');
  return StreamBuilder<List<Map<String,dynamic>>>(
   stream:db.from('trip_driver_locations').stream(primaryKey:['trip_id']).eq('trip_id',t['id']),
   builder:(context,snapshot){
    final markers=<Marker>[
     Marker(point:LatLng(lat,lng),width:46,height:46,child:const Icon(Icons.person_pin_circle,color:Colors.green,size:42)),
     if(snapshot.hasData&&snapshot.data!.isNotEmpty)
      Marker(point:LatLng((snapshot.data!.first['latitude'] as num).toDouble(),(snapshot.data!.first['longitude'] as num).toDouble()),width:46,height:46,child:const Icon(Icons.electric_rickshaw,color:Colors.red,size:38)),
    ];
    return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     const SizedBox(height:10),
     const Text('موقع السائق المباشر',style:TextStyle(fontWeight:FontWeight.bold)),
     SizedBox(height:220,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:FlutterMap(
      options:MapOptions(initialCenter:snapshot.hasData&&snapshot.data!.isNotEmpty?LatLng((snapshot.data!.first['latitude'] as num).toDouble(),(snapshot.data!.first['longitude'] as num).toDouble()):LatLng(lat,lng),initialZoom:14),
      children:[
       TileLayer(urlTemplate:'https://tile.openstreetmap.org/{z}/{x}/{y}.png',userAgentPackageName:'com.wasalny.customer'),
       MarkerLayer(markers:markers),
      ],
     ))),
     const Align(alignment:Alignment.centerRight,child:Text('© OpenStreetMap contributors',style:TextStyle(fontSize:10,color:Colors.black54))),
     if(!snapshot.hasData||snapshot.data!.isEmpty)const Text('في انتظار أول تحديث لموقع السائق...')
    ]);
   });
 }
 Widget trip(Map<String,dynamic> t)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Row(children:[Expanded(child:Text(t['trip_type']=='outside'?'رحلة خارج المدينة':'رحلة داخل المدينة',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:17))),Chip(label:Text(statusText(t['status'])))]),
 Text('من: '+t['pickup_address']),Text('إلى: '+t['destination_address']),Text('السعر: '+price(t['fare']),style:const TextStyle(color:green,fontWeight:FontWeight.bold)),
 if(t['trip_type']=='city'&&t['status']=='requested'&&t['pickup_lat']!=null&&t['pickup_lng']!=null)Padding(padding:const EdgeInsets.only(top:6),child:Text('نبحث عن سائق في نطاق ${t['search_radius_m']??100} متر${(t['search_radius_m']??100)>=2000?' - وصلنا لأقصى نطاق بحث':''}',style:const TextStyle(color:green,fontWeight:FontWeight.w600))),
 if(t['trip_type']=='outside'&&t['status']=='requested')
   StreamBuilder<List<Map<String,dynamic>>>(
     stream:db.from('trip_offers').stream(primaryKey:['id']).eq('trip_id',t['id']).order('proposed_fare'),
     builder:(c,s){
       if(!s.hasData)return const LinearProgressIndicator();
       final offers=s.data!.where((o)=>o['status']=='pending').toList();
       if(offers.isEmpty)return const Text('لم تصل عروض بعد');
       return Column(children:offers.map<Widget>((o)=>ListTile(
         contentPadding:EdgeInsets.zero,
         title:Text(price(o['proposed_fare'])),
         subtitle:const Text('عرض من سائق معتمد'),
         trailing:TextButton(onPressed:()=>acceptOffer(o['id'].toString()),child:const Text('قبول')),
       )).toList());
     }),
 if(t['status']=='requested')TextButton(onPressed:()async{try{await db.rpc('cancel_wasalny_trip',params:{'p_trip_id':t['id']});}catch(e){if(mounted)msg(context,e.toString());}},child:const Text('إلغاء الرحلة')),
 if(t['driver_id']!=null)assignedDriver(t['id'].toString()),
 if(t['driver_id']!=null&&['accepted','arrived','in_progress'].contains(t['status']))liveMap(t)
 ])));
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('وصلني - العميل'),backgroundColor:appBrandColor,foregroundColor:Colors.white,actions:[IconButton(onPressed:()=>logout(c),icon:const Icon(Icons.logout))]),floatingActionButton:FloatingActionButton.extended(onPressed:newTrip,backgroundColor:appBrandColor,foregroundColor:Colors.white,icon:const Icon(Icons.add_road),label:const Text('اطلب رحلة')),body:StreamBuilder<List<Map<String,dynamic>>>(stream:feed,builder:(c,s){if(s.hasError)return const Center(child:Text('تعذر تحميل الرحلات. تحقق من الإنترنت.'));if(!s.hasData)return const Center(child:CircularProgressIndicator());if(s.data!.isEmpty)return const Center(child:Text('لا توجد رحلات بعد. اضغط اطلب رحلة.'));return ListView(padding:const EdgeInsets.fromLTRB(12,12,12,90),children:[const Text('رحلاتي',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),...s.data!.map(trip)]);}));
}

class Driver extends StatefulWidget{const Driver({super.key});@override State<Driver> createState()=>_DriverState();}
class _DriverState extends State<Driver>{
 String approval='pending';bool checking=true;StreamSubscription<Position>? locationSubscription;Timer? presenceHeartbeat;Timer? alertSettingsTimer;
 final AudioPlayer alertPlayer=AudioPlayer();
 bool alertSoundEnabled=true;String? alertSoundUrl;bool _initialAvailableLoaded=false;
 final Set<String> _knownAvailableTripIds=<String>{};
 Stream<List<Map<String,dynamic>>> get available=>db.from('trips').stream(primaryKey:['id']).eq('status','requested').order('created_at');
 @override void initState(){super.initState();loadAlertSettings();alertSettingsTimer=Timer.periodic(const Duration(minutes:1),(_)=>loadAlertSettings());refresh();}
 @override void dispose(){locationSubscription?.cancel();presenceHeartbeat?.cancel();alertSettingsTimer?.cancel();alertPlayer.dispose();super.dispose();}
 Future<void> loadAlertSettings()async{
  try{
   final row=await db.from('app_settings').select('trip_alert_sound_path,trip_alert_sound_enabled').eq('id',1).maybeSingle();
   if(row==null)return;
   final path=row['trip_alert_sound_path']?.toString();
   if(!mounted)return;
   setState((){alertSoundEnabled=row['trip_alert_sound_enabled']==true;alertSoundUrl=path==null||path.isEmpty?null:db.storage.from('trip-alert-sounds').getPublicUrl(path);});
  }catch(_){}
 }
 void _processAvailableTrips(List<Map<String,dynamic>> rows){
  final ids=rows.map((r)=>r['id'].toString()).toSet();
  if(!_initialAvailableLoaded){_knownAvailableTripIds.addAll(ids);_initialAvailableLoaded=true;return;}
  final hasNew=ids.any((id)=>!_knownAvailableTripIds.contains(id));
  _knownAvailableTripIds.addAll(ids);
  if(hasNew&&alertSoundEnabled&&alertSoundUrl!=null){_playTripAlert();}
 }
 Future<void> _playTripAlert()async{
  final url=alertSoundUrl;if(!alertSoundEnabled||url==null||url.isEmpty)return;
  try{await alertPlayer.stop();await alertPlayer.play(UrlSource(url),volume:1.0);}catch(_){}
 }
 Future<void> _publishLocation(Position position)async{
  final userId=db.auth.currentUser?.id;
  if(userId==null)return;
  try{
   await db.from('driver_presence').upsert({
    'driver_id':userId,
    'latitude':position.latitude,
    'longitude':position.longitude,
    'accuracy_m':position.accuracy,
    'updated_at':DateTime.now().toUtc().toIso8601String()
   },onConflict:'driver_id');
   final active=await db.from('trips').select('id').eq('driver_id',userId).inFilter('status',['accepted','arrived','in_progress']).limit(1);
   if(active is List&&active.isNotEmpty){
    await db.from('trip_driver_locations').upsert({
     'trip_id':active.first['id'],
     'driver_id':userId,
     'latitude':position.latitude,
     'longitude':position.longitude,
     'accuracy_m':position.accuracy,
     'heading':position.heading,
     'updated_at':DateTime.now().toUtc().toIso8601String()
    },onConflict:'trip_id');
   }
  }catch(_){}
 }
 Future<void> refresh()async{
  try{
   final d=await db.from('drivers').select('approval_status,national_id_front_path,national_id_back_path,profile_photo_path').eq('id',db.auth.currentUser!.id).maybeSingle();
   if(!mounted)return;
   final hasDocs=d?['national_id_front_path']!=null&&d?['national_id_back_path']!=null&&d?['profile_photo_path']!=null;
   final status=d?['approval_status']??'pending';
   final next=status=='approved'&&!hasDocs?'pending':status;
   setState((){approval=next;checking=false;});
   if(next=='approved')_startLocationTracking();
   else{await locationSubscription?.cancel();locationSubscription=null;presenceHeartbeat?.cancel();presenceHeartbeat=null;}
  }catch(_){if(mounted)setState(()=>checking=false);}
 }
 Future<void> _startLocationTracking()async{
  if(locationSubscription!=null)return;
  try{
   final userId=db.auth.currentUser?.id;
   if(userId==null)return;
   if(!await Geolocator.isLocationServiceEnabled()){if(mounted)msg(context,'فعّل GPS حتى تظهر لك الرحلات القريبة ويتمكن العميل من تتبعك أثناء الرحلة');return;}
   var permission=await Geolocator.checkPermission();
   if(permission==LocationPermission.denied)permission=await Geolocator.requestPermission();
   if(permission==LocationPermission.denied||permission==LocationPermission.deniedForever){if(mounted)msg(context,'اسمح للتطبيق بالوصول إلى الموقع لتفعيل تتبع الرحلات');return;}
   locationSubscription=Geolocator.getPositionStream(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high,distanceFilter:10)).listen(_publishLocation);
   presenceHeartbeat??=Timer.periodic(const Duration(seconds:45),(_)async{
    try{
     final position=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high));
     await _publishLocation(position);
    }catch(_){}
   });
   final initial=await Geolocator.getCurrentPosition(locationSettings:const LocationSettings(accuracy:LocationAccuracy.high));
   await _publishLocation(initial);
  }catch(e){if(mounted)msg(context,'تعذر تشغيل تتبع الموقع: $e');}
 }
 Future<void> accept(String id)async{try{await db.rpc('accept_wasalny_trip',params:{'p_trip_id':id});_startLocationTracking();if(mounted)msg(context,'تم قبول الرحلة');}catch(e){if(mounted)msg(context,'تعذر قبول الرحلة: '+e.toString());}}
 Future<void> offer(String id)async{final ctl=TextEditingController();final v=await showDialog<double>(context:context,builder:(c)=>AlertDialog(title:const Text('حدد سعرك'),content:TextField(controller:ctl,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'السعر بالجنيه (الحد الأدنى 15)')),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(c,double.tryParse(ctl.text.replaceAll(',','.'))),child:const Text('إرسال'))]));ctl.dispose();if(v==null)return;try{await db.rpc('create_wasalny_trip_offer',params:{'p_trip_id':id,'p_proposed_fare':v});if(mounted)msg(context,'تم إرسال العرض للعميل');}catch(e){if(mounted)msg(context,'تعذر إرسال العرض: '+e.toString());}}
 Future<void> change(String id,String next)async{try{await db.rpc('update_wasalny_trip_status',params:{'p_trip_id':id,'p_new_status':next});_startLocationTracking();if(mounted)msg(context,'تم تحديث حالة الرحلة');}catch(e){if(mounted)msg(context,e.toString());}}
 Widget card(Map<String,dynamic> t)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t['trip_type']=='outside'?'رحلة خارج المدينة':'رحلة داخل المدينة',style:const TextStyle(fontSize:17,fontWeight:FontWeight.bold)),Text('من: '+t['pickup_address']),Text('إلى: '+t['destination_address']),if(t['trip_type']=='outside')OutlinedButton(onPressed:()=>offer(t['id'].toString()),child:const Text('تقديم عرض سعر'))else FilledButton(onPressed:()=>accept(t['id'].toString()),style:FilledButton.styleFrom(backgroundColor:appBrandColor),child:const Text('قبول الرحلة'))])));
 Widget pickupMap(Map<String,dynamic> t){
  final lat=(t['pickup_lat'] as num?)?.toDouble();
  final lng=(t['pickup_lng'] as num?)?.toDouble();
  if(lat==null||lng==null)return const Text('لم يحدد العميل موقعه عبر GPS؛ استخدم عنوان الانطلاق المكتوب.');
  return Padding(padding:const EdgeInsets.only(top:10),child:SizedBox(height:190,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:FlutterMap(
   options:MapOptions(initialCenter:LatLng(lat,lng),initialZoom:15),
   children:[
    TileLayer(urlTemplate:'https://tile.openstreetmap.org/{z}/{x}/{y}.png',userAgentPackageName:'com.wasalny.customer'),
    MarkerLayer(markers:[Marker(point:LatLng(lat,lng),width:48,height:48,child:const Icon(Icons.location_on,color:Colors.red,size:42))]),
   ],
  ))));
 }
 Widget mine()=>StreamBuilder<List<Map<String,dynamic>>>(
   stream:db.from('trips').stream(primaryKey:['id']).eq('driver_id',db.auth.currentUser!.id).order('created_at',ascending:false),
   builder:(c,s){
     if(!s.hasData)return const Center(child:CircularProgressIndicator());
     if(s.data!.isEmpty)return const Center(child:Text('لم تقبل أي رحلة بعد'));
     return ListView(padding:const EdgeInsets.all(12),children:s.data!.map<Widget>((t){
       final st=t['status'] as String;
       final String? next=st=='accepted'?'arrived':st=='arrived'?'in_progress':st=='in_progress'?'completed':null;
       final label=next=='arrived'?'وصلت للعميل':next=='in_progress'?'بدء الرحلة':next=='completed'?'إنهاء الرحلة':null;
       return Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(
         crossAxisAlignment:CrossAxisAlignment.start,
         children:[
           Text('${t['pickup_address']} ← ${t['destination_address']}',style:const TextStyle(fontWeight:FontWeight.bold)),
           Text('الحالة: '+statusText(st)),
           if(st=='accepted'||st=='arrived'||st=='in_progress')pickupMap(t),
           Text('السعر: '+price(t['fare'])),
           if(label!=null)FilledButton(onPressed:()=>change(t['id'].toString(),next!),child:Text(label)),
         ],
       )));
     }).toList());
   });
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('وصلني - السائق'),backgroundColor:appBrandColor,foregroundColor:Colors.white,actions:[IconButton(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const DriverWalletPage())),icon:const Icon(Icons.account_balance_wallet)),IconButton(onPressed:refresh,icon:const Icon(Icons.refresh)),IconButton(onPressed:()=>logout(c),icon:const Icon(Icons.logout))]),body:checking?const Center(child:CircularProgressIndicator()):approval!='approved'?Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
 const Icon(Icons.pending_actions,size:70,color:green),
 Text(approval=='rejected'?'تم رفض الحساب. يمكنك إعادة إرسال مستندات التوثيق للمراجعة.':'أكمل توثيق حسابك برفع صورة البطاقة من الوجهين وصورتك الشخصية. لن تظهر الرحلات قبل مراجعة الإدارة.',textAlign:TextAlign.center),
 const SizedBox(height:14),
 FilledButton.icon(onPressed:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>const DriverVerificationPage())).then((_)=>refresh()),icon:const Icon(Icons.verified_user),label:const Text('استكمال توثيق الحساب')),
 OutlinedButton(onPressed:refresh,child:const Text('تحديث الحالة'))
]))):DefaultTabController(length:2,child:Column(children:[const TabBar(labelColor:green,tabs:[Tab(text:'الطلبات المتاحة'),Tab(text:'رحلاتي')]),Expanded(child:TabBarView(children:[StreamBuilder<List<Map<String,dynamic>>>(stream:available,builder:(c,s){if(s.hasData)_processAvailableTrips(s.data!);if(s.hasError)return const Center(child:Text('تعذر تحميل الطلبات'));if(!s.hasData)return const Center(child:CircularProgressIndicator());if(s.data!.isEmpty)return const Center(child:Text('لا توجد طلبات متاحة'));return ListView(padding:const EdgeInsets.all(12),children:s.data!.map(card).toList());}),mine()]))])));
}


class DriverWalletPage extends StatelessWidget {
  const DriverWalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = db.auth.currentUser!.id;
    return Scaffold(
      appBar: AppBar(title: const Text('محفظتي'), backgroundColor: green, foregroundColor: Colors.white),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: db.from('wallets').stream(primaryKey: ['user_id']).eq('user_id', userId),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('تعذر تحميل المحفظة.'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final rows = snapshot.data!;
          final wallet = rows.isEmpty ? null : rows.first;
          final balance = (wallet?['balance'] as num?)?.toDouble() ?? 0;
          final reserved = (wallet?['reserved_balance'] as num?)?.toDouble() ?? 0;
          final availableBalance = balance - reserved;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('الرصيد الإجمالي'),
                  const SizedBox(height: 8),
                  Text(balance.toStringAsFixed(2) + ' جنيه',
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: green)),
                  const Divider(height: 28),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('المتاح للاستخدام'),
                    Text(availableBalance.toStringAsFixed(2) + ' جنيه'),
                  ]),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('محجوز لرحلات مقبولة'),
                    Text(reserved.toStringAsFixed(2) + ' جنيه'),
                  ]),
                ]),
              )),
              Card(child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const Text('تُحجز عمولة الرحلة عند قبولها وتُخصم بعد اكتمالها. إذا لم يكفِ الرصيد المتاح فلن تتمكن من قبول رحلة جديدة.'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletTopupPage())),
                    icon: const Icon(Icons.add_card),
                    label: const Text('شحن المحفظة'),
                    style: FilledButton.styleFrom(backgroundColor: green),
                  ),
                ]),
              )),
              const SizedBox(height: 18),
              const Text('سجل العمليات', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: db.from('wallet_transactions').stream(primaryKey: ['id'])
                  .eq('user_id', userId).order('created_at', ascending: false),
                builder: (context, txSnapshot) {
                  if (txSnapshot.hasError) return const Text('تعذر تحميل سجل العمليات.');
                  if (!txSnapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final txs = txSnapshot.data!;
                  if (txs.isEmpty) return const Card(child: Padding(
                    padding: EdgeInsets.all(16), child: Text('لا توجد عمليات مالية حتى الآن.')));
                  return Column(children: txs.map((tx) {
                    final credit = tx['transaction_type'] == 'credit';
                    final amount = (tx['amount'] as num).toDouble();
                    return Card(child: ListTile(
                      leading: Icon(credit ? Icons.add_circle : Icons.remove_circle,
                        color: credit ? Colors.green : Colors.red),
                      title: Text(credit ? 'شحن المحفظة' : 'عمولة رحلة'),
                      subtitle: Text(tx['description']?.toString() ?? ''),
                      trailing: Text((credit ? '+' : '-') + amount.toStringAsFixed(2) + ' ج',
                        style: TextStyle(fontWeight: FontWeight.bold,
                          color: credit ? Colors.green : Colors.red)),
                    ));
                  }).toList());
                },
              ),
            ],
          );
        },
      ),
    );
  }
}


class WalletTopupPage extends StatefulWidget {
  const WalletTopupPage({super.key});
  @override
  State<WalletTopupPage> createState() => _WalletTopupPageState();
}

class _WalletTopupPageState extends State<WalletTopupPage> {
  final amount = TextEditingController();
  final reference = TextEditingController();
  final picker = ImagePicker();
  String method = 'vodafone_cash';
  XFile? proof;
  Map<String, dynamic>? settings;
  bool loading = true;
  bool sending = false;

  @override
  void initState() { super.initState(); loadSettings(); }
  @override
  void dispose() { amount.dispose(); reference.dispose(); super.dispose(); }

  Future<void> loadSettings() async {
    try {
      final row = await db.from('wallet_topup_settings')
          .select('vodafone_cash_number,instapay_address,instructions')
          .eq('id', true).single();
      if (mounted) setState(() { settings = row; loading = false; });
    } catch (e) {
      if (mounted) setState(() { loading = false; });
    }
  }

  Future<void> chooseProof() async {
    final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 82, maxWidth: 1600);
    if (file != null && mounted) setState(() => proof = file);
  }

  Future<void> submit() async {
    final value = double.tryParse(amount.text.trim().replaceAll(',', '.'));
    if (value == null || value <= 0 || value > 100000) { msg(context, 'أدخل مبلغًا صحيحًا.'); return; }
    if (reference.text.trim().length < 3) { msg(context, 'أدخل الرقم المرجعي للتحويل.'); return; }
    if (proof == null) { msg(context, 'ارفق صورة إثبات التحويل أولًا.'); return; }
    setState(() => sending = true);
    final userId = db.auth.currentUser!.id;
    final ext = proof!.name.contains('.') ? proof!.name.split('.').last.toLowerCase() : 'jpg';
    final path = '$userId/${DateTime.now().microsecondsSinceEpoch}.$ext';
    try {
      final bytes = await proof!.readAsBytes();
      await db.storage.from('wallet-topup-proofs').uploadBinary(
        path, bytes,
        fileOptions: FileOptions(contentType: proof!.mimeType ?? 'image/jpeg', upsert: false),
      );
      try {
        await db.from('wallet_topup_requests').insert({
          'user_id': userId,
          'amount': value,
          'payment_method': method,
          'sender_reference': reference.text.trim(),
          'proof_path': path,
        });
      } catch (e) {
        await db.storage.from('wallet-topup-proofs').remove([path]);
        rethrow;
      }
      if (!mounted) return;
      amount.clear(); reference.clear();
      setState(() { proof = null; sending = false; });
      msg(context, 'تم إرسال طلب الشحن. سيُضاف الرصيد بعد مراجعة الإدارة.');
    } catch (e) {
      if (mounted) { setState(() => sending = false); msg(context, 'تعذر إرسال الطلب: $e'); }
    }
  }

  @override
  Widget build(BuildContext context) {
    final number = method == 'vodafone_cash'
        ? (settings?['vodafone_cash_number']?.toString() ?? '')
        : (settings?['instapay_address']?.toString() ?? '');
    return Scaffold(
      appBar: AppBar(title: const Text('شحن المحفظة'), backgroundColor: green, foregroundColor: Colors.white),
      body: loading ? const Center(child: CircularProgressIndicator()) : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('بيانات التحويل', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: method,
                decoration: const InputDecoration(labelText: 'وسيلة الدفع'),
                items: const [
                  DropdownMenuItem(value: 'vodafone_cash', child: Text('فودافون كاش')),
                  DropdownMenuItem(value: 'instapay', child: Text('إنستا باي')),
                ],
                onChanged: sending ? null : (v) => setState(() => method = v ?? 'vodafone_cash'),
              ),
              const SizedBox(height: 12),
              SelectableText(number.isEmpty ? 'لم يضف المدير بيانات هذه الوسيلة بعد.' : number,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: green)),
              if ((settings?['instructions']?.toString() ?? '').isNotEmpty)
                Padding(padding: const EdgeInsets.only(top: 10), child: Text(settings!['instructions'].toString())),
              const SizedBox(height: 8),
              const Text('حوّل المبلغ إلى البيانات أعلاه، ثم ارفع صورة الإيصال. لا يتم إضافة الرصيد تلقائيًا بمجرد رفع الصورة.'),
            ],
          ))),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'مبلغ الشحن بالجنيه')),
              const SizedBox(height: 10),
              TextField(controller: reference, decoration: const InputDecoration(labelText: 'الرقم المرجعي للتحويل')),
              const SizedBox(height: 12),
              OutlinedButton.icon(onPressed: sending ? null : chooseProof,
                icon: const Icon(Icons.image), label: Text(proof == null ? 'اختيار صورة التحويل' : 'تم اختيار: ${proof!.name}')),
              const SizedBox(height: 12),
              FilledButton(onPressed: sending ? null : submit,
                style: FilledButton.styleFrom(backgroundColor: green),
                child: sending ? const CircularProgressIndicator(color: Colors.white) : const Text('إرسال طلب الشحن')),
            ],
          ))),
          const SizedBox(height: 12),
          const Text('طلباتي السابقة', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: db.from('wallet_topup_requests').stream(primaryKey: ['id'])
              .eq('user_id', db.auth.currentUser!.id).order('created_at', ascending: false),
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Text('تعذر تحميل طلبات الشحن.');
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              if (snapshot.data!.isEmpty) return const Text('لا توجد طلبات سابقة.');
              return Column(children: snapshot.data!.map((r) {
                final status = r['status']?.toString() ?? 'pending';
                final label = status == 'approved' ? 'تمت الموافقة' : status == 'rejected' ? 'مرفوض' : 'قيد المراجعة';
                return Card(child: ListTile(
                  title: Text('${(r['amount'] as num).toStringAsFixed(2)} جنيه — $label'),
                  subtitle: Text('${r['payment_method'] == 'instapay' ? 'إنستا باي' : 'فودافون كاش'} · ${r['admin_note'] ?? ''}'),
                ));
              }).toList());
            },
          ),
        ],
      ),
    );
  }
}


class DriverVerificationPage extends StatefulWidget {
  const DriverVerificationPage({super.key});
  @override
  State<DriverVerificationPage> createState() => _DriverVerificationPageState();
}

class _DriverVerificationPageState extends State<DriverVerificationPage> {
  final picker = ImagePicker();
  XFile? front;
  XFile? back;
  XFile? photo;
  bool busy = false;

  Future<XFile?> chooseImage() async => picker.pickImage(
    source: ImageSource.gallery, imageQuality: 82, maxWidth: 1600);

  Future<void> pick(String kind) async {
    final file = await chooseImage();
    if (file == null || !mounted) return;
    setState(() {
      if (kind == 'front') front = file;
      if (kind == 'back') back = file;
      if (kind == 'photo') photo = file;
    });
  }

  String extensionOf(XFile file) {
    final ext = file.name.contains('.') ? file.name.split('.').last.toLowerCase() : 'jpg';
    return ['jpg','jpeg','png','webp'].contains(ext) ? ext : 'jpg';
  }

  Future<String> upload(XFile file, String bucket, String label, String userId) async {
    final path = '$userId/${DateTime.now().microsecondsSinceEpoch}_$label.${extensionOf(file)}';
    await db.storage.from(bucket).uploadBinary(
      path, await file.readAsBytes(),
      fileOptions: FileOptions(contentType: file.mimeType ?? 'image/jpeg', upsert: false),
    );
    return path;
  }

  Future<void> submit() async {
    if (front == null || back == null || photo == null) {
      msg(context, 'يجب اختيار صور البطاقة من الأمام والخلف والصورة الشخصية.');
      return;
    }
    setState(() => busy = true);
    final userId = db.auth.currentUser!.id;
    final uploaded = <MapEntry<String,String>>[];
    try {
      final frontPath = await upload(front!, 'driver-verification-documents', 'national_id_front', userId);
      uploaded.add(MapEntry('driver-verification-documents', frontPath));
      final backPath = await upload(back!, 'driver-verification-documents', 'national_id_back', userId);
      uploaded.add(MapEntry('driver-verification-documents', backPath));
      final photoPath = await upload(photo!, 'driver-avatars', 'profile_photo', userId);
      uploaded.add(MapEntry('driver-avatars', photoPath));
      await db.rpc('submit_driver_verification', params: {
        'p_national_id_front_path': frontPath,
        'p_national_id_back_path': backPath,
        'p_profile_photo_path': photoPath,
      });
      if (!mounted) return;
      msg(context, 'تم إرسال مستنداتك بنجاح. ستراجع الإدارة الطلب قبل تفعيل الحساب.');
      Navigator.pop(context, true);
    } catch (e) {
      for (final item in uploaded) {
        try { await db.storage.from(item.key).remove([item.value]); } catch (_) {}
      }
      if (mounted) msg(context, 'تعذر إرسال المستندات: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget imageChoice(String title, XFile? file, VoidCallback onTap) => Card(
    child: ListTile(
      leading: const Icon(Icons.image, color: green),
      title: Text(title),
      subtitle: Text(file?.name ?? 'لم يتم اختيار صورة'),
      trailing: OutlinedButton(onPressed: busy ? null : onTap, child: const Text('اختيار')),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('توثيق حساب السائق'), backgroundColor: green, foregroundColor: Colors.white),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('لإكمال تسجيل السائق، ارفع صورًا واضحة للبطاقة الشخصية من الوجهين وصورة شخصية حديثة.', style: TextStyle(fontSize: 16)),
        const SizedBox(height: 12),
        imageChoice('البطاقة الشخصية — الوجه الأمامي', front, () => pick('front')),
        imageChoice('البطاقة الشخصية — الوجه الخلفي', back, () => pick('back')),
        imageChoice('الصورة الشخصية للسائق', photo, () => pick('photo')),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: busy ? null : submit,
          style: FilledButton.styleFrom(backgroundColor: green, padding: const EdgeInsets.all(15)),
          child: busy ? const CircularProgressIndicator(color: Colors.white) : const Text('إرسال للمراجعة'),
        ),
        const SizedBox(height: 8),
        const Text('صور البطاقة محفوظة في مساحة خاصة ولا تظهر للعملاء.'),
      ],
    ),
  );
}
