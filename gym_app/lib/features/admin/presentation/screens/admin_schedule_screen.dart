import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/feedback_state_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/role_shell.dart';
import '../../data/admin_repository.dart';
import '../../../schedule/data/schedule_repository.dart';

class AdminScheduleScreen extends StatefulWidget { const AdminScheduleScreen({super.key}); @override State<AdminScheduleScreen> createState()=>_AdminScheduleScreenState(); }
class _AdminScheduleScreenState extends State<AdminScheduleScreen> {
  late Future<List<GymScheduleRow>> _future; static const _days=['Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'];
  @override void initState(){ super.initState(); _future=context.read<ScheduleRepository>().getSchedule(); }
  void _reload()=>setState(()=>_future=context.read<ScheduleRepository>().getSchedule());
  Future<void> _edit([GymScheduleRow? row, int? day]) async {
    final d = row?.dayOfWeek ?? day ?? 1;
    final opens=TextEditingController(text: row?.opensAt?.substring(0,5) ?? '06:00');
    final closes=TextEditingController(text: row?.closesAt?.substring(0,5) ?? '22:00');
    bool closed=row?.isClosed ?? false; final form=GlobalKey<FormState>();
    final ok = await showDialog<bool>(context: context, builder:(c)=>StatefulBuilder(builder:(c,setS)=>AlertDialog(title: Text('Edit ${_days[d]}'), content: Form(key:form, child: Column(mainAxisSize: MainAxisSize.min, children:[
      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Closed'), value: closed, onChanged:(v)=>setS(()=>closed=v)),
      if (!closed) ...[AppTextField(label:'Opens (HH:MM)', controller:opens, validator:(v)=>Validators.requiredField(v,'Opens')), const SizedBox(height:10), AppTextField(label:'Closes (HH:MM)', controller:closes, validator:(v)=>Validators.requiredField(v,'Closes'))],
    ])), actions:[TextButton(onPressed: ()=>Navigator.pop(c,false), child: const Text('Cancel')), ElevatedButton(onPressed: (){ if(form.currentState!.validate()) Navigator.pop(c,true); }, child: const Text('Save'))])));
    if (ok!=true) return;
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<AdminRepository>().upsertSchedule(id: row?.id, dayOfWeek:d, opensAt: closed?null:'${opens.text}:00', closesAt: closed?null:'${closes.text}:00', isClosed: closed);
      _reload();
    } catch(e){ if(mounted) messenger.showSnackBar(SnackBar(content: Text(e.toString()))); }
  }
  @override Widget build(BuildContext context){
    return RoleShell(title:'Gym Schedule', currentRoute:'/admin/schedule',
      items: const [NavItem('Dashboard',Icons.dashboard_outlined,'/admin/home'), NavItem('Members',Icons.people_outline,'/admin/members'), NavItem('Trainers',Icons.fitness_center_outlined,'/admin/trainers'), NavItem('More',Icons.menu,'/admin/more')],
      body: FutureBuilder<List<GymScheduleRow>>(future:_future, builder:(c,s){
        if (s.connectionState!=ConnectionState.done) return const LoadingView();
        if (s.hasError) return FeedbackStateView(icon:Icons.error_outline,title:'Could not load schedule',message:s.error.toString(),actionLabel:'Retry',onAction:_reload);
        final rows=s.data??[]; final byDay=<int,GymScheduleRow>{}; for(final r in rows){ byDay[r.dayOfWeek]=r; }
        return ListView(padding: const EdgeInsets.all(16), children:[
          for(int d=0; d<7; d++) Padding(padding: const EdgeInsets.only(bottom:10), child: AppCard(onTap: ()=>_edit(byDay[d], d), child: Row(children:[Expanded(child: Text(_days[d], style: const TextStyle(fontWeight: FontWeight.w600))), Text(byDay[d]==null?'Not set':(byDay[d]!.isClosed?'Closed':'${byDay[d]!.opensAt?.substring(0,5)} - ${byDay[d]!.closesAt?.substring(0,5)}')), const SizedBox(width:8), const Icon(Icons.edit_outlined, size:18)]))),
        ]);
      }));
  }
}
