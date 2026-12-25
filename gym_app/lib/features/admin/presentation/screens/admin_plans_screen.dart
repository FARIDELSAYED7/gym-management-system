import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/admin_repository.dart';
import '../../../membership/data/membership_repository.dart';

class AdminPlansScreen extends StatefulWidget { const AdminPlansScreen({super.key}); @override State<AdminPlansScreen> createState()=>_AdminPlansScreenState(); }
class _AdminPlansScreenState extends State<AdminPlansScreen> {
  late Future<List<Plan>> _future;
  @override void initState(){ super.initState(); _future=context.read<AdminRepository>().getPlans(); }
  void _reload()=>setState(()=>_future=context.read<AdminRepository>().getPlans());
  Future<void> _edit([Plan? plan]) async {
    final name=TextEditingController(text:plan?.name??''); final desc=TextEditingController(text:plan?.description??''); final dur=TextEditingController(text:plan?.durationDays.toString()??'30'); final price=TextEditingController(text:plan?.price.toStringAsFixed(0)??''); final facilities=TextEditingController(text:plan?.facilities.join(', ')??'');
    bool active=plan?.isActive ?? true; final form=GlobalKey<FormState>();
    final ok = await showDialog<bool>(context: context, builder:(c)=>StatefulBuilder(builder:(c,setS)=>AlertDialog(title: Text(plan==null?'Add plan':'Edit plan'), content: SingleChildScrollView(child: Form(key:form, child: Column(mainAxisSize: MainAxisSize.min, children:[
      AppTextField(label:'Name', controller:name, validator:(v)=>Validators.requiredField(v,'Name')), const SizedBox(height:10),
      AppTextField(label:'Description', controller:desc), const SizedBox(height:10),
      AppTextField(label:'Duration (days)', controller:dur, keyboardType: TextInputType.number, validator:(v)=>Validators.positiveInt(v,'Duration')), const SizedBox(height:10),
      AppTextField(label:'Price (EGP)', controller:price, keyboardType: TextInputType.number, validator:(v)=>Validators.nonNegativeMoney(v,'Price')), const SizedBox(height:10),
      AppTextField(label:'Facilities (comma separated)', controller:facilities), const SizedBox(height:10),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Active'), value: active, onChanged:(v)=>setS(()=>active=v)),
    ]))), actions:[TextButton(onPressed: ()=>Navigator.pop(c,false), child: const Text('Cancel')), ElevatedButton(onPressed: (){ if(form.currentState!.validate()) Navigator.pop(c,true); }, child: const Text('Save'))])));
    if (ok!=true) return;
    if (!mounted) return;
    await context.read<AdminRepository>().upsertPlan(id: plan?.id, name:name.text.trim(), description:desc.text.trim(), durationDays:int.parse(dur.text.trim()), price:double.parse(price.text.trim()), currency:'EGP', facilities: facilities.text.split(',').map((e)=>e.trim()).where((e)=>e.isNotEmpty).toList(), isActive:active);
    _reload();
  }
  @override Widget build(BuildContext context){
    return RoleShell(title:'Plans', currentRoute:'/admin/plans',
      items: const [NavItem('Dashboard',Icons.dashboard_outlined,'/admin/home'), NavItem('Members',Icons.people_outline,'/admin/members'), NavItem('Trainers',Icons.fitness_center_outlined,'/admin/trainers'), NavItem('More',Icons.menu,'/admin/more')],
      floatingActionButton: FloatingActionButton(onPressed: ()=>_edit(), child: const Icon(Icons.add)),
      body: FutureBuilder<List<Plan>>(future:_future, builder:(c,s){
        if (s.connectionState!=ConnectionState.done) return const LoadingView();
        if (s.hasError) return FeedbackStateView(icon:Icons.error_outline,title:'Could not load plans',message:s.error.toString(),actionLabel:'Retry',onAction:_reload);
        final items=s.data??[]; if (items.isEmpty) return FeedbackStateView(icon:Icons.card_membership_outlined,title:'No plans',message:'Create the first membership plan.',actionLabel:'Add plan',onAction:()=>_edit());
        return ListView.separated(padding: const EdgeInsets.all(16), itemCount: items.length, separatorBuilder: (_, __)=>const SizedBox(height:12), itemBuilder:(c,i){ final p=items[i]; return AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
          Row(children:[Expanded(child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700,fontSize:16))), StatusBadge(p.isActive?'active':'inactive')]),
          const SizedBox(height:6), Text('${Formatters.money(p.price,p.currency)} • ${p.durationDays} days'),
          const SizedBox(height:8), Row(children:[TextButton(onPressed: ()=>_edit(p), child: const Text('Edit')), TextButton(onPressed: () async { await context.read<AdminRepository>().deactivatePlan(p.id); _reload(); }, child: const Text('Deactivate'))])
        ])); });
      }));
  }
}
